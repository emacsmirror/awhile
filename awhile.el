;;; awhile.el --- Time difference from now in different formats -*- lexical-binding: t -*-

;; SPDX-FileCopyrightText: © flandrew <https://flandrew.srht.site/listful>

;;---------------------------------------------------------------------------
;; Author:    flandrew
;; Created:   2025-12-07
;; Updated:   2025-12-17
;; Keywords:  extensions, lisp
;; Homepage:  <https://flandrew.srht.site/listful/software.html>
;;---------------------------------------------------------------------------
;; Package-Version:  0.3.0
;; Package-Requires: ((emacs "27.1") (dash "2.15"))
;;---------------------------------------------------------------------------

;; SPDX-License-Identifier: GPL-3.0-or-later

;; This file is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published
;; by the Free Software Foundation, either version 3 of the License,
;; or (at your option) any later version.
;;
;; This file is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this file. If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; Awhile calculates the difference between two moments in time and then
;; displays it in one of a few available formats. When a second moment is not
;; given, it's assumed to be "now".
;;
;; You can customize how you want to display a time difference: long or short,
;; exact or fuzzy, which units to use, etc.
;;
;; You can also directly convert seconds to one of these formats.
;;
;; And you can convert these formatted outputs back to seconds, or to one of
;; the other formats.
;;
;;;; See the README for more information
;;
;; Open it easily with:
;;   (find-file-read-only "README.org")   <--- C-x C-e here¹
;;
;; or from any buffer:
;;   M-x awhile-see-readme
;;
;; or read it online:
;;   <https://flandrew.srht.site/listful/sw-emacs-awhile.html>
;;
;; ¹ or the key that ‘eval-last-sexp’ is bound to, if not C-x C-e.
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;; Code:
;;;; Libraries

(require 'rx)
(require 'dash)
(require 'iso8601)
(require 'lisp-mnt)  ; ‘lm-summary’, ‘lm-homepage’, ‘lm-version’, ‘lm-header’
(require 'time-date) ; ‘date-to-time’


;;;; Package metadata

(defvar awhile--name "Awhile")

(defvar awhile--dot-el
  (format "%s.el" (file-name-sans-extension (eval-and-compile
                                              (or load-file-name
                                                  buffer-file-name)))))
(defvar awhile--readme-org
  (expand-file-name "README.org" (file-name-directory awhile--dot-el)))

(defvar awhile--summary  (lm-summary   awhile--dot-el))
(defvar awhile--homepage (lm-homepage  awhile--dot-el))
(defvar awhile--version  (lm-with-file awhile--dot-el
                           (or (lm-header "package-version")
                               (lm-version))))


;;;; Customizable variables

(defgroup awhile nil
  (format "%s." awhile--summary)
  :group 'extensions
  :group 'lisp
  :link  '(emacs-library-link :tag "Lisp file" "awhile.el")
  :link  `(file-link :tag "README.org" ,awhile--readme-org)
  :link  `(url-link  :tag "Homepage"   ,awhile--homepage))


;;;; Other variables
;;;;; Epoch

(defconst awhile-epoch "1970-01-01T00:00:00+00:00"
  "Unix Epoch as ISO 8601 string.")


;;;;; Keys

(defvar awhile--units-lst '(Y M W D h m s)
  "All time units available, as list.")

(defvar awhile--units-str (mapconcat #'symbol-name awhile--units-lst "")
  "All time units available, as string.")

(defvar awhile--units-len (length awhile--units-lst)
  "Length of list of all time units available.")


;;;;; Values

(defvar awhile--units-sec-lst
  (list (/ (* 60 60 24 (1+ (* 365 4)))  4)  ; average over 4 years
        (/ (* 60 60 24 (1+ (* 365 4))) 48)  ; average over 4 years
        (   * 60 60 24 7)
        (   * 60 60 24)
        (   * 60 60)
        (   * 60)
        (   *  1))
  "Number of seconds in each time unit. A list.")

(defvar awhile--units-names-en-lst
  '(year month week day hour minute second)
  "Names of each time unit, in English. A list.")


;;;;; Plists

(defvar awhile--units-ini-pl
  (-interleave (cons 'S awhile--units-lst)
               (cons '+ (make-list awhile--units-len 0)))
  "Initialization amounts of 0 for each time unit. A plist.
The key \\='S (sign) is also added, with initial value \\='+.")

(defvar awhile--units-sec-pl
  (-interleave awhile--units-lst
               awhile--units-sec-lst)
  "Number of seconds in each time unit. A plist.")

(defvar awhile--units-names-en-pl
  (-interleave awhile--units-lst
               awhile--units-names-en-lst)
  "Names of each time unit, in English. A plist.")


;;;;; Regular expressions

(defvar awhile--sl-rx-1
  (--> (regexp-opt (mapcar #'symbol-name awhile--units-names-en-lst))
       (format "[0-9]+ [%s]s*" it)
       (format "\\(%s, \\)*%s%s?" it it (regexp-opt '(" ago" " from now")))
       (format "^now$\\|%s" it))
  "Regular expression to match \\='sl format. Quick, for triage.")

(defvar awhile--ss-rx-1
  (format "^[+-]*\\([0-9]+[%s]\\)+$" awhile--units-str)
  "Regular expression to match \\='ss format. Quick, for triage.")

(defvar awhile--sl-rx-2
  (rx (? (: (group (+ num)) " year"   (? "s") (? ", ")))
      (? (: (group (+ num)) " month"  (? "s") (? ", ")))
      (? (: (group (+ num)) " week"   (? "s") (? ", ")))
      (? (: (group (+ num)) " day"    (? "s") (? ", ")))
      (? (: (group (+ num)) " hour"   (? "s") (? ", ")))
      (? (: (group (+ num)) " minute" (? "s") (? ", ")))
      (? (: (group (+ num)) " second" (? "s")))
      (group (? (or " ago" " from now" "now"))))
  "Regular expression to match \\='sl format. For extraction of values.")

(defvar awhile--ss-rx-2
  (rx (group (? (or "+" "-")))
      (? (: (group (+ num)) "Y"))
      (? (: (group (+ num)) "M"))
      (? (: (group (+ num)) "W"))
      (? (: (group (+ num)) "D"))
      (? (: (group (+ num)) "h"))
      (? (: (group (+ num)) "m"))
      (? (: (group (+ num)) "s")))
  "Regular expression to match \\='ss format. For extraction of values.")


;;;; Functions
;;;;; Description macro

(defmacro awhile--describe (str)
  "Describe with string STR the contents under this heading.
Think of it as a docstring for the headings of your elisp files.
For the full docstring, look for ‘orgreadme-fy-describe’ in the
package ‘orgreadme-fy’."
  (declare (indent 0))
  (unless (stringp str)
    (user-error "‘awhile--describe’ must receive a string")))


;;;;; Overview

(awhile--describe
  "Here's an overview of this library's functions through examples.")

(defun awhile--overview-examples ()
  "(This function does nothing, except facilitate the display of examples.)"
  (ignore))


;;;;; Conversions

(awhile--describe
  "Conversion from time T1 can be summarized based on the other time used (T2)
and the format of the output:

| T2           | Seconds (integer) | Units (string or list) |
|--------------+-------------------+------------------------|
| epoch        | ‘awhile-secs’     | ‘awhile-abs’           |
| now or other | ‘awhile-diff’     | ‘awhile-now’           |

The ‘awhile-rev’ function converts from a units output to either seconds
or other variation of units output.

The ISO 8601 duration and intervals functions follow a similar logic:

| T2           | Seconds (integer)  | Units (string or list) |
|--------------+--------------------+------------------------|
| epoch        | ‘awhile-secs-durn’ | ‘awhile-abs-durn’      |
| now or other | ‘awhile-diff-durn’ | ‘awhile-now-durn’      |
|              | ‘awhile-diff-ival’ | ‘awhile-now-ival’      |")

;;;;;; From times to their difference in seconds

(awhile--describe
  "These functions calculate time differences in seconds.
The Unix epoch referenced by functions is 1970-01-01T00:00:00 UTC.")

(defun awhile-secs (&optional time)
  "Convert TIME to seconds since the Epoch, rounded to integer.
If TIME is:
- a string, convert it assuming common timestamp format.
- nil, convert current time.
- a list, convert it after ensuring it's in Lisp timestamp
  format; this may involve encoding TIME.
- a number, assume it's already Epoch seconds."
  (round (awhile--secs-float time)))

(defun awhile-diff (time1 &optional time2)
  "Subtract TIME2 from TIME1. Return Epoch seconds, rounded to integer.
If TIME2 is nil, use current time."
  (round (awhile--diff-float time1 time2)))


;;;;;; From times to their difference in time units — many formats

(awhile--describe
  "The main functions are:
- ‘awhile-now’: difference between a date and either now or other date
- ‘awhile-abs’: difference between a date and the beginning of the Epoch

Both offer the same variety of output formats.
The latter can also be used for conversion of seconds to these formats.

Let's talk about time units.

Minutes, hours, days, and weeks are precise units. We can agree that:
- 1 minute = 60 seconds
- 1 hour   = 60 minutes
- 1 day    = 24 hours
- 1 week   =  7 days

Months and years are trickier.
- Months vary from 28 to 31 days.
- Years usually have 365 days. Except when they have 366.

How to deal with these?

One way is to follow the date. From 2042-05-07 to 2042-06-07 is one
month, and from 2042-06-07 to 2042-07-07 is one month again, and to
2043-07-07 is one year.

The advantage of this approach is that it matches our intuition about
dates. The disadvantage is that we end up with time units that are not
constant, as they depend on context: “2 months ago” when in March of a
non-leap year would mean 59 days ago, whereas “2 months ago” when in
September would mean 62 days. This is unsatisfactory.

Awhile averages the units over a four-year period:
- 1 year  = (365×4 + 1) ÷  4 = 365.25   days = 365 days,  6 hours
- 1 month = (365×4 + 1) ÷ 48 =  30.4375 days =  30 days, 10 hours, 30 minutes

Twelve months exactly fit into one year.

With this, fuzzy relative times will be more precise over longer
periods. And whenever you see “year” or “month”, the elapsed time that
they represent will be predictably the above. Think “average year” and
“average month”.

If you dislike this, avoid these units. Use :u \"WDhms\" or :u \"Dhms\".

The Unix epoch referenced by functions is 1970-01-01T00:00:00 UTC.")

(defun awhile-abs (&optional time &rest rest)
  "Display TIME in any of various output formats.
Similar to ‘awhile-now’, but instead of considering TIME relative to now
or to some selected reference date, it uses the beginning of the Epoch
as reference. Furthermore, the result has no sign information.

So this is ‘awhile-now’ with :n 0 :S 0.
Passing :n or :S to it has no effect; any of the other keys can be used.

If TIME is nil, use current time.

And since TIME can be passed as seconds since the Epoch, this function
offers a convenient way to simply convert an amount of seconds to one of
the display formats offered by ‘awhile-now’."
  (apply #'awhile-now (or time (current-time)) :n 0 :S 0 rest))

(defun awhile-now (time &rest rest)
  "Display the difference between TIME and either now or other date.
REST may contain any or all of these keys:

  | Key | Description                    | Default               |
  |-----+--------------------------------+-----------------------|
  | :d  | format to display the results  | String, long, English |
  | :n  | result will be relative to it  | now                   |
  | :u  | a string of valid units to use | YMWDhms               |
  | :c  | maximum number of units to use | 7 (all)               |
  | :S  | whether to include the sign    | t                     |

To exclude references to sign, use :S 0.

The valid options for key :d are:
- \\='sl = String, long format, English
- \\='ss = String, short format, one-letter units
- \\='lv = List with only the values
- \\='lp = Plist of units and their values

These output options change in form, but represent the same data.

The units “month” and “year” are averaged over a 4-year period:
- 1 year  = 365 days,  6 hours
- 1 month =  30 days, 10 hours, 30 minutes

Twelve months exactly fit into one year.

TIME may be given in different formats.

- Strings can be variously passed as, for example:
    <2042-12-12 Fri 11:24>
    [2042-12-12 Fri 11:24]
    Fri Dec 12 11:24 2042
    2042-12-12T11:24:42
    2042-12-12 11:24:42
    2042-12-12 11:24
    2042-W50-5T11:24
    2042-346T11:24

  In all the above, local time is assumed. Otherwise, add timezone:
    2042-12-12T11:24Z
    2042-12-12T11:24+00
    2042-12-12T11:24 UTC
    2042-12-12 11:24 GMT
    2042-12-12T11:24:42-08
    2042-12-12T11:24:42 PST
    2042-12-12 11:24:42 PST

- Cons cells are assumed to be in a valid Lisp timestamp format, such as:
    (35126 7546)
    (35126 7546 543433)
    (35126 7546 543433 703000)
    (2302025082543433 . 1000000)

  They can also be passed decoded:
    (42 24 11 12 12 2042 5 nil -28800)

- Numbers are assumed to be seconds since the Epoch:
    2302025082

  Floats are fine, too:
    2302025082.5434337

This list is not exhaustive: a few other formats may be accepted."
  (-let* (((&plist :d :u :c :n :S) rest)
          (secs (awhile-diff time n))
          lp)
    (unless d (setq d 'sl))
    (unless u (setq u awhile--units-str))
    (unless c (setq c (length u)))
    (setq lp (awhile--dist secs u c))
    (setq S  (not (equal S 0)))
    (awhile--display d lp S)))


;;;;;; From units to either other formats or back to seconds

(awhile--describe
  "The reverse operation.")

(defun awhile-rev (diff &rest rest)
  "Convert time difference DIFF to either seconds or an output format.

If REST is nil, return a cons cell whose car is the sign and the cdr is
the amount of seconds. If REST is non-nil, convert that cons cell to one
of the output formats accepted by ‘awhile-now’ and ‘awhile-abs’.

Passing :n or :S to it has no effect; any of the other keys can be used.

DIFF must be in one of the four options of output formats offered by
‘awhile-now’. So ‘awhile-rev’ is a partial reverse of ‘awhile-now’:

- ‘awhile-now’: time1 time2 → seconds → diff
- ‘awhile-rev’: diff → seconds → (optional) diff

where any diff is in \\='sl, \\='ss, \\='lv, or \\='lp format."
  (--> (cond ((awhile--sl? diff) (awhile--sl-to-secs diff))
             ((awhile--ss? diff) (awhile--ss-to-secs diff))
             ((awhile--lv? diff) (awhile--lv-to-secs diff))
             ((awhile--lp? diff) (awhile--lp-to-secs diff))
             (:otherwise  (error "Invalid input: %s" diff)))
       (if (not rest) it
         (-let* (((&plist :d :u :c) rest)
                 ((S . secs) it)
                 lp)
           (unless d (setq d 'sl))
           (unless u (setq u awhile--units-str))
           (unless c (setq c (length u)))
           (setq lp (awhile--dist secs u c))
           (setf (cadr lp) S)
           (awhile--display d lp S)))))


;;;;;; From ISO 8601 durations and intervals

(awhile--describe
  "These separate functions deal with ISO 8601 durations and intervals.")

(defun awhile-secs-durn (durn &optional before)
  "Convert ISO 8601 duration DURN to signed seconds relative to Epoch.
If BEFORE is nil, convert DURN to seconds since the Epoch.
If BEFORE is non-nil, convert DURN to seconds before the Epoch.

This is like ‘awhile-diff-durn’, but taking the duration from the Epoch
instead of from now. These results may differ: one month (P1M) from the
Epoch is 31 days, or 2678400 seconds; one month from now may be 28, 29,
30, or 31 days, depending on the date."
  (let ((ival (awhile--duration-to-interval awhile-epoch durn before)))
    (awhile-diff-ival ival)))

(defun awhile-diff-durn (durn &optional before)
  "Convert ISO 8601 duration DURN to signed seconds relative to now.
If BEFORE is nil, convert DURN to seconds from now.
If BEFORE is non-nil, convert DURN to seconds ago.
See also: ‘awhile-secs-durn’."
  (let ((ival (awhile--duration-to-interval nil durn before)))
    (awhile-diff-ival ival)))

(defun awhile-diff-ival (ival)
  "Convert ISO 8601 interval IVAL to signed seconds."
  (-let [(t1 t2 _) (iso8601-parse-interval ival)]
    (if (string-match-p "\\`P" ival)
        (awhile-diff t1 t2)
      (awhile-diff t2 t1))))

(defun awhile-abs-durn (durn &optional before &rest rest)
  "Convert ISO 8601 duration DURN to ‘awhile-abs’ format.
If BEFORE is nil, convert DURN to seconds since the Epoch.
If BEFORE is non-nil, convert DURN to seconds before the Epoch.
For the meaning of REST, see ‘awhile-now’."
  (let ((ival (awhile--duration-to-interval awhile-epoch durn before)))
    (apply #'awhile-now-ival ival :S 0 rest)))

(defun awhile-now-durn (durn &optional before &rest rest)
  "Convert ISO 8601 duration DURN to ‘awhile-now’ format.
If BEFORE is nil, convert DURN to seconds from now.
If BEFORE is non-nil, convert DURN to seconds ago.
For the meaning of REST, see ‘awhile-now’."
  (let ((ival (awhile--duration-to-interval nil durn before)))
    (apply #'awhile-now-ival ival rest)))

(defun awhile-now-ival (ival &rest rest)
  "Convert ISO 8601 interval IVAL to ‘awhile-now’ format.
For the meaning of REST, see ‘awhile-now’."
  (-let [(t1 t2 _) (iso8601-parse-interval ival)]
    (if (string-match-p "\\`P" ival)
        (apply #'awhile-now t1 :n t2 rest)
      (apply #'awhile-now t2 :n t1 rest))))


;;;;; Internal
;;;;;; From times to their difference in seconds

(defun awhile--secs-float (&optional time)
  "Convert TIME to seconds since the Epoch, as float.
If TIME is:
- a string, convert it assuming common timestamp format.
- nil, convert current time.
- a list, convert it after ensuring it's in Lisp timestamp
  format; this may involve encoding TIME.
- a number, assume it's already Epoch seconds."
  (time-to-seconds (awhile--ensure-encoded time)))

(defun awhile--ensure-encoded (&optional time)
  "Ensure TIME is encoded. Encode if not. Use a quick, cheap test.
The goal is to decide whether TIME looks like an encoded object in one
of the formats accepted by ‘format-time-string’; or if it looks like
decoded time, in which case it must be encoded."
  (cond ((stringp time) (date-to-time time))
        ((null    time) (current-time))
        ((listp   time) (awhile--ensure-encoded-list time))
        ((numberp time) time)
        (:otherwise (error "Invalid time: %s" time))))

(defun awhile--ensure-encoded-list (list)
  "Ensure non-empty LIST is time in encoded format. Encode if not."
  (let ((len (proper-list-p list)))
    (cond
     ;; Assume valid (TICKS . HZ) — already encoded
     ((null len) list)
     ;; Assume valid (HI LO US PS), (HI LO US), (HI LO) — already encoded
     ((<= 2 len 4) list)
     ;; Assume valid (SEC MINUTE HOUR DAY MONTH YEAR DOW DST UTCOFF)
     ;;   or simpler (SEC MINUTE HOUR DAY MONTH YEAR) — must encode
     ((or (= 9 len) (= 6 len))
      (apply #'encode-time (-replace 'nil 0 list)))
     (:otherwise (error "Invalid time: %s" list)))))

(defun awhile--diff-float (time1 &optional time2)
  "Subtract TIME2 from TIME1. Return Epoch seconds, as float.
If TIME2 is nil, use current time."
  (- (awhile--secs-float time1)
     (awhile--secs-float time2)))

(defun awhile--dist (n &optional us cnt)
  "Distribute N seconds into the units given by time string US.
Use no more than CNT units, starting at the highest one.
If CNT is nil, use as many units as needed.
If US is nil, use ‘awhile--units-str’.
In the resulting list, \\='S is the sign: positive or negative."
  (let* ((se awhile--units-sec-pl)
         (pl (copy-sequence awhile--units-ini-pl))
         (ul (awhile--normalize-us us))
         (le (length ul))
         (mx (if cnt (min cnt le) le))
         (cn 0) (u) (v))
    (when (< n 0)
      (plist-put pl 'S '-)
      (setq n (abs n)))
    (while (and ul (< cn mx))
      (setq u (pop ul)
            v (plist-get se u))
      (--> (prog1 (/ n v) (setq n (% n v)))
           (when (> it 0)
             (setq cn (1+ cn))
             ;; Round the value of the last non-zero unit
             (and (or (null ul) (= cn mx))
                  (>= (* 2 n) v)
                  (setq it (1+ it)))
             (plist-put pl u it))))
    pl))

(defun awhile--normalize-us (&optional us)
  "Convert units strings US into a sorted list of valid units symbols.
The list is uniq-ified, and then sorted from highest to lowest unit.
Only units that are also present in ‘awhile--units-str’ will remain.
Is US is nil, use ‘awhile--units-str’."
  (let ((aus (string-to-list awhile--units-str)))
    (--map (read (string it))
           (if us (-intersection aus (string-to-list us)) aus))))


;;;;;; From times to their difference in time units — many formats

(defun awhile--display (d lp &optional S)
  "Convert plist LP into D display format.
Unless S is nil, include sign information."
  (pcase-exhaustive d
    ('sl (awhile--display-sl lp S))
    ('ss (awhile--display-ss lp S))
    ('lv (awhile--display-lv lp S))
    ('lp (awhile--display-lp lp S))))

(defun awhile--display-sl (lp &optional S)
  "Convert plist LP into SL display format.
Unless S is nil, include sign information."
  (!cdr lp)
  (--> (pop lp) (when S (setq S it)))
  (let (k v)
    (--> (with-output-to-string
           (while lp
             (-setq (k v . lp) lp)
             (when (> v 0)
               (setq k (plist-get awhile--units-names-en-pl k))
               (princ (format "%s %s%s, " v k (if (> v 1) "s" ""))))))
         (if (string-empty-p it)
             (if S "now" "0 seconds")
           (replace-regexp-in-string
            ", $" (pcase-exhaustive S
                    ('+    " from now")
                    ('-    " ago")
                    ('nil  ""))
            it)))))

(defun awhile--display-ss (lp &optional S)
  "Convert plist LP into SS display format.
Unless S is nil, include sign information."
  (!cdr lp)
  (setq S (--> (pop lp) (if S it "")))
  (let (k v)
    (--> (with-output-to-string
           (while lp
             (-setq (k v . lp) lp)
             (when (> v 0)
               (princ v) (princ k))))
         (if (string-empty-p it) "0s" it)
         (format "%s%s" S it))))

(defun awhile--display-lv (lp &optional S)
  "Convert plist LP into LV display format.
Unless S is nil, include sign information."
  (unless S (setf (cadr lp) nil))
  (let (vs)
    (while lp (!cdr lp) (push (pop lp) vs))
    (nreverse vs)))

(defun awhile--display-lp (lp &optional S)
  "Convert plist LP into LP display format.
Unless S is nil, include sign information."
  (unless S (setf (cadr lp) nil))
  lp)


;;;;;; From units to either other formats or back to seconds
;;;;;;; From units to seconds

(defun awhile--sl-to-secs (sl)
  "Convert long string SL into seconds.
Return a cons whose car is the sign and cdr the amount of seconds."
  (-> sl  awhile--sl-to-lv  awhile--lv-to-secs))

(defun awhile--ss-to-secs (ss)
  "Convert short string SS into seconds.
Return a cons whose car is the sign and cdr the amount of seconds."
  (-> ss  awhile--ss-to-lv  awhile--lv-to-secs))

(defun awhile--lv-to-secs (lv)
  "Convert list of values LV into seconds.
Return a cons whose car is the sign and cdr the amount of seconds."
  (cons (car lv) (-sum (-zip-with #'* (cdr lv) awhile--units-sec-lst))))

(defun awhile--lp-to-secs (lp)
  "Convert plist LP into seconds.
Return a cons whose car is the sign and cdr the amount of seconds."
  (cons (cadr lp) (-sum (--zip-with (if (numberp it) (* it other) 0)
                                    (cddr lp) awhile--units-sec-pl))))


;;;;;;; From string units to list of values

(defun awhile--sl-to-lv (sl)
  "Convert long string SL into LV."
  (--> (when (string-match awhile--sl-rx-2 sl)
         (--map (read (or (match-string it sl) "0"))
                (number-sequence 1 7)))
       (let ((S (pcase-exhaustive (match-string 8 sl)
                  (" from now" '+)
                  (" ago"      '-)
                  ("now"       '+)
                  (""          'nil))))
         (cons S it))))

(defun awhile--ss-to-lv (ss)
  "Convert short string SS into LV."
  (--> (when (string-match awhile--ss-rx-2 ss)
         (--map (read (or (match-string it ss) "0"))
                (number-sequence 2 8)))
       (let ((S (match-string 1 ss)))
         (cons (if (string-empty-p S) 'nil (read S))
               it))))


;;;;;;; Predicates

(defun awhile--sl? (diff)
  "Does DIFF match \\='sl format?"
  (and (stringp diff) (string-match-p awhile--sl-rx-1 diff nil)))

(defun awhile--ss? (diff)
  "Does DIFF match \\='ss format?"
  (and (stringp diff) (string-match-p awhile--ss-rx-1 diff nil)))

(defun awhile--lv? (diff)
  "Does DIFF match \\='lv format?"
  (and (consp diff)
       (= (length diff) (1+ awhile--units-len))
       (memq (car diff) '(nil + -))
       (-all? #'natnump (cdr diff))))

(defun awhile--lp? (diff)
  "Does DIFF match \\='lp format?"
  (and (consp diff)
       (= (length diff) (* 2 (1+ awhile--units-len)))
       (let (ks vs)
         (while diff
           (push (pop diff) ks)
           (push (pop diff) vs))
         (and (equal (nreverse ks) (cons 'S awhile--units-lst))
              (awhile--lv? (nreverse vs))))))


;;;;;; From ISO 8601 durations and intervals

(defun awhile--duration-to-interval (time durn &optional before)
  "Convert ISO 8601 duration DURN to an interval.
TIME can be in any format accepted by ‘awhile-now’.
As in there, if nil, current time is used.
The time will be converted to UTC.

If BEFORE is non-nil, DURN comes before TIME in the string: subtracted.
If BEFORE is nil, DURN comes after TIME in the string: added.

The resulting interval is not validated."
  (let ((time (format-time-string "%FT%T%z" (awhile-secs time) 0)))
    (if before
        (concat durn "/" time)
      (concat time "/" durn))))


;;;; Commands
;;;;; See README

(awhile--describe
  "Commands to open awhile's README.org. Optionally, find things in it.")

;;;###autoload
(defun awhile-see-readme (&optional heading narrow)
  "Open awhile's README.org file.
Search for the file in awhile.el's directory.

If found, open it read-only.

If optional argument HEADING is passed, try to navigate to the
heading after opening it. HEADING should be a string.

If optional argument NARROW is non-nil, narrow to that heading.
This argument has no effect if HEADING is nil or not found."
  (interactive)
  (let ((readme awhile--readme-org))
    (if (file-exists-p readme)
        (let ((pr (make-progress-reporter
                   (format "Opening %s ... "
                           (abbreviate-file-name readme)))))
          (find-file-read-only readme)
          (when heading
            (awhile--goto-org-heading heading narrow))
          (progress-reporter-done pr))
      (message "Couldn't find %s's README.org" awhile--name))))

;;;###autoload
(defun awhile-see-news ()
  "See the News in awhile's README.org file."
  (interactive)
  (awhile-see-readme "News" 'narrow)
  (awhile--display-org-subtree))

(defun awhile--display-org-subtree ()
  "Selectively display org subtree."
  (let ((cmds '( outline-hide-subtree outline-show-children
                 outline-next-heading outline-show-branches)))
    (and (equal (mapcar #'fboundp cmds) '(t t t t))
         (mapc #'funcall cmds))))

(defun awhile--goto-org-heading (heading &optional narrow)
  "Navigate to org HEADING and optionally NARROW to it."
  (let* ((hrx (format "^[*]+ %s" heading))
         (pos (save-match-data
                (save-excursion
                  (save-restriction
                    (widen)  (goto-char (point-max))
                    (re-search-backward hrx nil t 1))))))
    (when pos
      (widen)  (goto-char pos)  (recenter-top-bottom 1)
      (and (fboundp 'org-narrow-to-subtree) narrow (org-narrow-to-subtree))
      (and (fboundp 'outline-show-subtree)         (outline-show-subtree))
      (and (fboundp 'org-flag-drawer) (save-excursion (forward-line 1)
                                                      (org-flag-drawer t))))))


;;;; Wrapping up

(provide 'awhile)

;; Local Variables:
;; coding:                     utf-8
;; indent-tabs-mode:           nil
;; sentence-end-double-space:  nil
;; outline-regexp:             ";;;;* "
;; End:

;;; awhile.el ends here
