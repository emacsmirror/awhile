;;; examples.el --- Examples/tests for Awhile  -*- lexical-binding: t -*-

;; SPDX-FileCopyrightText: © flandrew <https://flandrew.srht.site/listful>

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
;; Examples-slash-regression-tests for Awhile functions.

;;;; Running the tests
;;
;;;;; From here
;;
;; 1. (eval-buffer)               ;<--C-x C-e
;;
;; 2. then either:
;;       M-x awhile-dev-run-all-tests
;;
;;    or:
;;       M-x ert                  ; then add:  "^awhile-.*"
;;
;;    or:
;;      (ert "^awhile-.*")        ;<--C-x C-e
;;
;;    (See variable ‘ert-select-tests’ for other selectors, such as :new,
;;    :failed, etc.)
;;
;;;;; From the command line
;;
;; At the root folder of Awhile, execute:
;;
;;   ./run-tests.sh
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;; Code:
;;;; Libraries

(require 'exemplify-ert)
(require 'dash)
(require 'ert)
(require 'f)
(require 'awhile
         (->> (f-this-file)  f-parent  f-parent
              (f-expand "awhile")))


;;;; Commands

(defun awhile-dev-run-all-tests ()
  "Run interactively all available ERT tests for awhile."
  (interactive)
  (ert-run-tests-interactively "^awhile-.*"))


;;;; Examples
;;;;; Overview

(exemplify-ert awhile--overview-examples
  ;;; Public functions
  ;;;; From times to their difference in seconds

  ;;;;; Since the epoch
  (awhile-secs "1970-01-01T00:00:01+00")     => 1
  (awhile-secs "1970-01-01T00:01:00+00")     => 60
  (awhile-secs "1970-01-01T00:01:01+00")     => 61
  (awhile-secs "1970-01-01T01:00:00+00")     => 3600
  (awhile-secs "2042-12-12T12:12:12+00")     => 2301999132
  ;;
  ;;;;; Between two dates
  ;; (if the second date is omitted, use current time)
  (awhile-diff "2042-12-12" "2042-12-12")    => 0
  (awhile-diff "2042-12-12" "2042-12-11")    => 86400
  (awhile-diff "2042-12-12T01" "2042-12-12") => 3600
  (awhile-diff "2042-12-12" "2042-12-12T01") => -3600


  ;;;; From times to their difference in time units — many formats
  ;;;;; Since the epoch
  ;;;;;; All units or restricted
  (awhile-abs "1970-01-09T17:42+00") => "1 week, 1 day, 17 hours, 42 minutes"
  (awhile-abs "1970-01-09T17:42+00" :c 3)   => "1 week, 1 day, 18 hours"
  (awhile-abs "1970-01-09T17:42+00" :u"Wh") => "1 week, 42 hours"
  (awhile-abs "1970-01-09T17:42+00" :u"Dh") => "8 days, 18 hours"
  (awhile-abs "1970-01-09T17:42+00" :u"s")  => "754920 seconds"

  ;;;;;; Four different output formats
  (awhile-abs "1970-01-09T17:42+00" :d 'sl)
  => "1 week, 1 day, 17 hours, 42 minutes"

  (awhile-abs "1970-01-09T17:42+00" :d 'ss)
  => "1W1D17h42m"

  (awhile-abs "1970-01-09T17:42+00" :d 'lv)
  => '(nil 0 0 1 1 17 42 0)

  (awhile-abs "1970-01-09T17:42+00" :d 'lp)
  => '(S nil Y 0 M 0 W 1 D 1 h 17 m 42 s 0)

  ;;;;;; Different input formats
  (awhile-abs "Mon Nov 4 11:24 2041 GMT"    :d 'ss) => "71Y10M3D8h24m"
  (awhile-abs "2041-11-04 11:24 GMT"        :d 'ss) => "71Y10M3D8h24m"
  (awhile-abs "2041-11-04T11:24+00"         :d 'ss) => "71Y10M3D8h24m"
  (awhile-abs "2041-W45-1T11:24+00"         :d 'ss) => "71Y10M3D8h24m"
  (awhile-abs "2041-308T11:24+00"           :d 'ss) => "71Y10M3D8h24m"
  ;;
  (awhile-abs "1970-01-31T10:17:42+00"      :d 'ss) => "4W2D10h17m42s"
  (awhile-abs "1970-01-31T10:17:42Z"        :d 'ss) => "4W2D10h17m42s"
  (awhile-abs 2629062                       :d 'ss) => "4W2D10h17m42s"
  (awhile-abs 2629062.4242424               :d 'ss) => "4W2D10h17m42s"
  (awhile-abs '(40 7622 424242 400098)      :d 'ss) => "4W2D10h17m42s"
  (awhile-abs '(26290624242424 . 10000000)  :d 'ss) => "4W2D10h17m42s"
  (awhile-abs '(42 17 10 31 1 1970 6 nil 0) :d 'ss) => "4W2D10h17m42s"

  ;;;;;; Use it to convert seconds: pass seconds instead of dates
  (awhile-abs 754920)        => "1 week, 1 day, 17 hours, 42 minutes"
  (awhile-abs 754920 :c 3)   => "1 week, 1 day, 18 hours"
  (awhile-abs 754920 :u"Wh") => "1 week, 42 hours"
  (awhile-abs 754920 :u"Dh") => "8 days, 18 hours"
  (awhile-abs 754920 :u"s")  => "754920 seconds"

  (awhile-abs 754920 :d 'sl) => "1 week, 1 day, 17 hours, 42 minutes"
  (awhile-abs 754920 :d 'ss) => "1W1D17h42m"
  (awhile-abs 754920 :d 'lv) => '(nil 0 0 1 1 17 42 0)
  (awhile-abs 754920 :d 'lp) => '(S nil Y 0 M 0 W 1 D 1 h 17 m 42 s 0)


  ;;;;; Between two dates
  ;; (if the second date is omitted, use current time)
  ;;;;;; All units or restricted
  (awhile-now "2042-12-07" :n "2042-12-15T11:42:42")
  => "1 week, 1 day, 11 hours, 42 minutes, 42 seconds ago"

  (awhile-now "2042-12-07" :n "2042-12-15T11:42:42" :c 3)
  => "1 week, 1 day, 12 hours ago"

  (awhile-now "2042-12-07" :n "2042-12-15T11:42:42" :u "Wh")
  => "1 week, 36 hours ago"

  (awhile-now "2042-12-07" :n "2042-12-15T11:42:42" :u "Dh")
  => "8 days, 12 hours ago"

  ;;;;;; With or without sign
  (awhile-now "2042-12-07" :n "2042-12-04")      => "3 days from now"
  (awhile-now "2042-12-07" :n "2042-12-10")      => "3 days ago"
  (awhile-now "2042-12-07" :n "2042-12-04" :S 0) => "3 days"
  (awhile-now "2042-12-07" :n "2042-12-10" :S 0) => "3 days"

  ;;;;;; Four different output formats
  (awhile-now "2042-12-07" :n "2042-12-15T11:42" :d 'sl)
  => "1 week, 1 day, 11 hours, 42 minutes ago"

  (awhile-now "2042-12-07" :n "2042-12-15T11:42" :d 'ss)
  => "-1W1D11h42m"

  (awhile-now "2042-12-07" :n "2042-12-15T11:42" :d 'lv)
  => '(- 0 0 1 1 11 42 0)

  (awhile-now "2042-12-07" :n "2042-12-15T11:42" :d 'lp)
  => '(S - Y 0 M 0 W 1 D 1 h 11 m 42 s 0)

  ;;;;;; Different input formats
  (awhile-now "Mon Nov 4 11:24 2041"   :d 'ss :n "2042-12-07") => "-1Y1M1D20h6m"
  (awhile-now "2041-11-04 11:24"       :d 'ss :n "2042-12-07") => "-1Y1M1D20h6m"
  (awhile-now "<2041-11-04 Mon 11:24>" :d 'ss :n "2042-12-07") => "-1Y1M1D20h6m"
  (awhile-now "[2041-11-04 Mon 11:24]" :d 'ss :n "2042-12-07") => "-1Y1M1D20h6m"
  (awhile-now "2041-11-04T11:24"       :d 'ss :n "2042-12-07") => "-1Y1M1D20h6m"
  (awhile-now "2041-W45-1T11:24"       :d 'ss :n "2042-12-07") => "-1Y1M1D20h6m"
  (awhile-now "2041-308T11:24"         :d 'ss :n "2042-12-07") => "-1Y1M1D20h6m"
  (awhile-now 2267177040               :d 'ss :n  2301523200)  => "-1Y1M1D20h6m"
  (awhile-now '(34594 24656)         :d 'ss :n '(35118 29952)) => "-1Y1M1D20h6m"
  (awhile-now "1970-01-31T10:17:42Z"        :d 'ss :n 0)     => "+4W2D10h17m42s"
  (awhile-now 2629062                       :d 'ss :n 0)     => "+4W2D10h17m42s"
  (awhile-now 2629062.4242424               :d 'ss :n 0)     => "+4W2D10h17m42s"
  (awhile-now '(40 7622 424242 400098)      :d 'ss :n 0)     => "+4W2D10h17m42s"
  (awhile-now '(26290624242424 . 10000000)  :d 'ss :n 0)     => "+4W2D10h17m42s"
  (awhile-now '(42 17 10 31 1 1970 6 nil 0) :d 'ss :n 0)     => "+4W2D10h17m42s"


  ;;;; From units to either other formats or back to seconds
  ;;;;; Back to seconds
  ;;;;;; from 'sl format
  (awhile-rev "2 hours, 46 minutes, 40 seconds")          => '(nil . 10000)
  (awhile-rev "2 hours, 46 minutes, 40 seconds ago")      => '(- . 10000)
  (awhile-rev "2 hours, 46 minutes, 40 seconds from now") => '(+ . 10000)

  ;;;;;; from 'ss format
  (awhile-rev "2h46m40s")                                 => '(nil . 10000)
  (awhile-rev "-2h46m40s")                                => '(- . 10000)
  (awhile-rev "+2h46m40s")                                => '(+ . 10000)

  ;;;;;; from 'lv format
  (awhile-rev '(nil 0 0 0 0 2 46 40))                     => '(nil . 10000)
  (awhile-rev '(-   0 0 0 0 2 46 40))                     => '(- . 10000)
  (awhile-rev '(+   0 0 0 0 2 46 40))                     => '(+ . 10000)

  ;;;;;; from 'lp format
  (awhile-rev '(S nil Y 0 M 0 W 0 D 0 h 2 m 46 s 40))     => '(nil . 10000)
  (awhile-rev '(S -   Y 0 M 0 W 0 D 0 h 2 m 46 s 40))     => '(- . 10000)
  (awhile-rev '(S +   Y 0 M 0 W 0 D 0 h 2 m 46 s 40))     => '(+ . 10000)

  ;;;;; To other formats
  ;;;;;; to 'ss format
  (awhile-rev "+2h42m" :d 'ss)       => "+2h42m"
  (awhile-rev "2h42m"  :d 'ss :c 1)  => "3h"
  (awhile-rev "2h42m"  :d 'ss :u"h") => "3h"
  (awhile-rev "-2h42m" :d 'ss :u"h") => "-3h"
  (awhile-rev "+2h42m" :d 'ss :u"h") => "+3h"
  (awhile-rev "+2h42m" :d 'ss :u"m") => "+162m"

  ;;;;;; to 'sl format
  (awhile-rev "+2h42m" :d 'sl)       => "2 hours, 42 minutes from now"
  (awhile-rev "2h42m"  :d 'sl :c 1)  => "3 hours"
  (awhile-rev "2h42m"  :d 'sl :u"h") => "3 hours"
  (awhile-rev "-2h42m" :d 'sl :u"h") => "3 hours ago"
  (awhile-rev "+2h42m" :d 'sl :u"h") => "3 hours from now"
  (awhile-rev "+2h42m" :d 'sl :u"m") => "162 minutes from now"

  ;;;;;; to 'lv format
  (awhile-rev "+2h42m" :d 'lv)       => '(+ 0 0 0 0 2 42 0)
  (awhile-rev "2h42m"  :d 'lv :c 1)  => '(nil 0 0 0 0 3 0 0)
  (awhile-rev "2h42m"  :d 'lv :u"h") => '(nil 0 0 0 0 3 0 0)
  (awhile-rev "-2h42m" :d 'lv :u"h") => '(- 0 0 0 0 3 0 0)
  (awhile-rev "+2h42m" :d 'lv :u"h") => '(+ 0 0 0 0 3 0 0)
  (awhile-rev "+2h42m" :d 'lv :u"m") => '(+ 0 0 0 0 0 162 0)

  ;;;;;; to 'lp format
  (awhile-rev "+2h42m" :d 'lp)       => '(S + Y 0 M 0 W 0 D 0 h 2 m 42 s 0)
  (awhile-rev "2h42m"  :d 'lp :c 1)  => '(S nil Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "2h42m"  :d 'lp :u"h") => '(S nil Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "-2h42m" :d 'lp :u"h") => '(S - Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "+2h42m" :d 'lp :u"h") => '(S + Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "+2h42m" :d 'lp :u"m") => '(S + Y 0 M 0 W 0 D 0 h 0 m 162 s 0)


  ;;;; From ISO 8601 durations and intervals
  ;;;;; From duration after or before the Epoch to seconds
  ;; (month length may change going back vs. forward)
  (awhile-secs-durn "PT1H1M1S")    => 3661
  (awhile-secs-durn "PT1H1M1S" t) => -3661

  ;;;;; From duration after or before now to seconds
  ;; (will not necessarily match function above: month lengths differ)
  ;; (month length may change going back vs. forward)
  (awhile-diff-durn "PT1H1M1S")   =>  3661
  (awhile-diff-durn "PT1H1M1S" t) => -3661

  ;;;;; From interval after or before now to seconds
  (awhile-diff-ival "2042-10-10/P1D")        =>  86400
  (awhile-diff-ival "P1D/2042-10-10")        => -86400
  (awhile-diff-ival "2042-10-10/2042-10-11") =>  86400
  (awhile-diff-ival "2042-10-11/2042-10-10") => -86400

  ;;;;; From duration after or before the Epoch to display formats
  ;; (month length may change going back vs. forward)
  (awhile-abs-durn "PT1H1M1S")            => "1 hour, 1 minute, 1 second"
  (awhile-abs-durn "PT1H1M1S" t)          => "1 hour, 1 minute, 1 second"
  (awhile-abs-durn "PT1H1M1S" nil :d 'ss) => "1h1m1s"
  (awhile-abs-durn "PT1H1M1S" t   :d 'ss) => "1h1m1s"

  ;;;;; From duration after or before now to display formats
  ;; (month length may change going back vs. forward)
  (awhile-now-durn "PT1H42M")               => "1 hour, 42 minutes from now"
  (awhile-now-durn "PT1H42M" t)             => "1 hour, 42 minutes ago"
  (awhile-now-durn "PT1H42M" t :S 0)        => "1 hour, 42 minutes"
  (awhile-now-durn "PT1H42M" nil :d 'ss)    => "+1h42m"
  (awhile-now-durn "PT1H42M" t   :d 'ss)    => "-1h42m"
  (awhile-now-durn "PT1H42M" t :S 0 :d 'ss) => "1h42m"

  ;;;;; From interval after or before now to display formats
  ;; (month length may change going back vs. forward)
  (awhile-now-ival "2042-10-10/2042-10-12")        => "2 days from now"
  (awhile-now-ival "2042-10-10/P2D")               => "2 days from now"
  (awhile-now-ival "P2D/2042-10-10")               => "2 days ago"
  (awhile-now-ival "2042-10-12/2042-10-10")        => "2 days ago"
  (awhile-now-ival "2042-10-12/P2D" :S 0)          => "2 days"
  (awhile-now-ival "2042-10-10/2042-10-12" :d 'ss) => "+2D"
  (awhile-now-ival "2042-10-10/P2D"        :d 'ss) => "+2D"
  (awhile-now-ival "P2D/2042-10-10"        :d 'ss) => "-2D"
  (awhile-now-ival "2042-10-12/2042-10-10" :d 'ss) => "-2D"
  (awhile-now-ival "2042-10-10/P2D" :S 0   :d 'ss) => "2D")


;;;;; Conversions
;;;;;; From times to their difference in seconds

(exemplify-ert awhile-secs
  ;;;; Local time is used if no timezones are mentioned
  ;; (so specify timezone for predictable result)
  (awhile-secs "2042-12-12TZ")                    => 2301955200
  (awhile-secs "2042-12-12T+00")                  => 2301955200
  (awhile-secs "2042-12-12T00Z")                  => 2301955200
  (awhile-secs "2042-12-12T00+00")                => 2301955200
  (awhile-secs "2042-12-12T01:00Z")               => 2301958800
  (awhile-secs "2042-12-12T01:00+00")             => 2301958800
  (awhile-secs "2041-11-04T11:24+00")             => 2267177040
  (awhile-secs "2041-11-04T11:24:42Z")            => 2267177082
  (awhile-secs "2041-11-04T11:24:42+00")          => 2267177082
  (awhile-secs "2041-11-04T11:24:42 UTC")         => 2267177082
  (awhile-secs "2041-11-04T11:24:42+00:00")       => 2267177082
  (awhile-secs "Mon, 04 Nov 2041 11:24:42 +0000") => 2267177082

  ;;;;; An 8-hour difference is expected here
  (/ (- (awhile-secs "2042-12-12T11:24 PST")
        (awhile-secs "2042-12-12T11:24 UTC"))
     3600)
  => 8
  (/ (- (awhile-secs "2042-12-12T11:24-08")
        (awhile-secs "2042-12-12T11:24+00"))
     3600)
  => 8

  ;;;;; Same as (awhile-now :d 'is TIME1 :n 0) examples — but faster
  (awhile-secs "1969-12-31T23+00")       => -3600
  (awhile-secs "1970-01-01T+00")         => 0
  (awhile-secs "1970-01-01T+00:00")      => 0
  (awhile-secs "1970-01-01T00:00:01+00") => 1
  (awhile-secs "1970-01-01T00:01:00+00") => 60
  (awhile-secs "1970-01-01T00:01:01+00") => 61
  (awhile-secs "1970-01-01T01:00:00+00") => 3600
  (awhile-secs "1970-01-02T+00")         => 86400

  ;;;;; Different formats are accepted
  ;; (if no time is passed, the current time is used)
  ;;;;;; Timestamp string
  (awhile-secs "2042-12-12T00Z")                    => 2301955200
  (awhile-secs "2042-12-12T00+00")                  => 2301955200
  ;;;;;; Integer seconds since the Epoch
  (awhile-secs 2301955200)                          => 2301955200
  ;;;;;; Float seconds since the Epoch
  (awhile-secs 2301955200.780340717)                => 2301955201
  ;;;;;; Encoded time (HIGH LOW MICRO PICO)
  (awhile-secs '(35125 3200))                       => 2301955200
  (awhile-secs '(35125 3200 780340))                => 2301955201
  (awhile-secs '(35125 3200 780340 717000))         => 2301955201
  ;;;;;; Encoded time (TICKS . HZ)
  (awhile-secs '(2301955200780340717 . 1000000000)) => 2301955201
  ;;;;;; Decoded time (SEC MINUTE HOUR DAY MONTH YEAR DOW DST UTCOFF)
  (awhile-secs '(0 0 0 12 12 2042 5  nil   0))      => 2301955200
  (awhile-secs '(0 0 0 12 12 2042 nil -1 nil))      => 2301955200)

(exemplify-ert awhile-diff
  ;;;; Local time is used if no timezones are mentioned
  ;; (it doesn't matter when both times are in the same TZ, of course)
  (awhile-diff "2042-12-12" "2042-12-12")             => 0
  (awhile-diff "2042-12-12" "2042-12-11")             => 86400
  (awhile-diff "2042-12-12" "1970-01-01")             => 2301955200
  (awhile-diff "2042-12-12" "2042-12-12T01:00")       => -3600
  (awhile-diff "2042-12-12T01:00" "2042-12-12")       => 3600
  (awhile-diff "2042-12-12T03-08" "2042-12-12T03+00") => 28800

  ;;;;; Same as (awhile-now :d 'is TIME1 :n TIME2) examples — but faster
  (awhile-diff "2042-12-07" "2042-12-07")             => 0
  (awhile-diff "2042-12-07" "2042-12-06 23:59:59")    => 1
  (awhile-diff "2042-12-07" "2042-12-06 23:59")       => 60
  (awhile-diff "2042-12-07" "2042-12-06 23:00")       => 3600
  (awhile-diff "2042-12-07" "2042-12-06")             => 86400
  (awhile-diff "2042-12-07" "2042-11-30")             => 604800
  (awhile-diff "2042-12-07" "2042-12-07 01:00")       => -3600
  (awhile-diff "2042-12-07" "2042-12-07 01:00:42")    => -3642
  (awhile-diff "2042-12-07" "2042-12-02")             => 432000
  (awhile-diff "2042-12-07" "2042-12-02T08")          => 403200
  (awhile-diff "2042-12-07" "2042-12-12")             => -432000
  (awhile-diff "2042-12-07" "2042-12-12T08")          => -460800
  (awhile-diff "2042-12-07" "2041-11-04T11:24:42")    => 34346118

  ;;;;; You can also pass Epoch seconds directly
  (awhile-diff 2301523200 "2041-11-04T11:24:42+00")   => 34346118
  (awhile-diff "2042-12-07T00+00" 2267177082)         => 34346118
  (awhile-diff 2301523200         2267177082)         => 34346118
  ;; but in this last case you could just:
  (-           2301523200         2267177082)         => 34346118)


;;;;;; From times to their difference in time units — many formats

(exemplify-ert awhile-abs
  ;;; Display options
  ;;;; Display long string
  (awhile-abs "1970-01-07T00+00") => "6 days"
  (awhile-abs "1970-01-07T01+00") => "6 days, 1 hour"
  (awhile-abs "1970-01-07T01-08") => "6 days, 9 hours"

  (awhile-abs "1970-01-12T03-08")     => "1 week, 4 days, 11 hours"
  (awhile-abs "1970-01-12T03:00 PST") => "1 week, 4 days, 11 hours"

  ;;;;; Note that our "year" and "month" units are averaged over 4 years:
  (awhile-abs 31557600)           => "1 year"  ; exactly 12 months
  (awhile-abs  2629800)           => "1 month"
  (awhile-abs 31557600 :u "Dhms") => "365 days, 6 hours"
  (awhile-abs  2629800 :u "Dhms") => "30 days, 10 hours, 30 minutes"

  (awhile-abs "1970-01-01T00:00:01+00") => "1 second"
  (awhile-abs "1970-01-01T00:01+00")    => "1 minute"
  (awhile-abs "1970-01-01T01+00")       => "1 hour"
  (awhile-abs "1970-01-02T00+00")       => "1 day"
  (awhile-abs "1970-01-08T00+00")       => "1 week"
  (awhile-abs "1970-01-31T10:30+00")    => "1 month"
  (awhile-abs "1971-01-01T06+00")       => "1 year"

  (awhile-abs "1971-01-02T06:01:01+00") => "1 year, 1 day, 1 minute, 1 second"
  (awhile-abs "1971-01-02T06:01:01+00" :c 3)     => "1 year, 1 day, 1 minute"
  (awhile-abs "1971-01-02T06:01:01+00" :u "YMD") => "1 year, 1 day"
  (awhile-abs "1971-01-02T06:01:01+00" :u "Yhm") => "1 year, 24 hours, 1 minute"
  (awhile-abs "1971-01-02T06:01:01+00" :c 2 :u "Yhm") => "1 year, 24 hours"

  ;;;;; Just convert some amount of seconds
  (awhile-abs   3661) => "1 hour, 1 minute, 1 second"
  (awhile-abs   7322) => "2 hours, 2 minutes, 2 seconds"
  (awhile-abs  73220) => "20 hours, 20 minutes, 20 seconds"
  (awhile-abs 100000) => "1 day, 3 hours, 46 minutes, 40 seconds"


  ;;;; Display short string
  (awhile-abs "1970-01-07T00+00" :d 'ss) => "6D"
  (awhile-abs "1970-01-07T01+00" :d 'ss) => "6D1h"
  (awhile-abs "1970-01-07T01-08" :d 'ss) => "6D9h"

  (awhile-abs "1970-01-12T03-08"     :d 'ss) => "1W4D11h"
  (awhile-abs "1970-01-12T03:00 PST" :d 'ss) => "1W4D11h"

  ;;;;; Note that our "year" and "month" units are averaged over 4 years:
  (awhile-abs 31557600 :d 'ss)           => "1Y"   ; exactly 12 months
  (awhile-abs  2629800 :d 'ss)           => "1M"
  (awhile-abs 31557600 :d 'ss :u "Dhms") => "365D6h"
  (awhile-abs  2629800 :d 'ss :u "Dhms") => "30D10h30m"

  (awhile-abs "1970-01-01T00:00:01+00" :d 'ss) => "1s"
  (awhile-abs "1970-01-01T00:01+00"    :d 'ss) => "1m"
  (awhile-abs "1970-01-01T01+00"       :d 'ss) => "1h"
  (awhile-abs "1970-01-02T00+00"       :d 'ss) => "1D"
  (awhile-abs "1970-01-08T00+00"       :d 'ss) => "1W"
  (awhile-abs "1970-01-31T10:30+00"    :d 'ss) => "1M"
  (awhile-abs "1971-01-01T06+00"       :d 'ss) => "1Y"

  (awhile-abs "1971-01-02T06:01:01+00" :d 'ss)               => "1Y1D1m1s"
  (awhile-abs "1971-01-02T06:01:01+00" :d 'ss :c 3)          => "1Y1D1m"
  (awhile-abs "1971-01-02T06:01:01+00" :d 'ss :u "YMD")      => "1Y1D"
  (awhile-abs "1971-01-02T06:01:01+00" :d 'ss :u "Yhm")      => "1Y24h1m"
  (awhile-abs "1971-01-02T06:01:01+00" :d 'ss :c 2 :u "Yhm") => "1Y24h"

  ;;;;; Just convert some amount of seconds
  (awhile-abs   3661 :d 'ss) => "1h1m1s"
  (awhile-abs   7322 :d 'ss) => "2h2m2s"
  (awhile-abs  73220 :d 'ss) => "20h20m20s"
  (awhile-abs 100000 :d 'ss) => "1D3h46m40s"

  ;;;;; Test timezones
  ;; UTC
  (awhile-abs "1970-01-01T10:17:42Z"    :d 'ss) => "10h17m42s"
  (awhile-abs "1970-01-01T10:17:42+00"  :d 'ss) => "10h17m42s"
  (awhile-abs "1970-01-01T10:17:42 UTC" :d 'ss) => "10h17m42s"
  (awhile-abs "1970-01-01 10:17:42 GMT" :d 'ss) => "10h17m42s"
  ;; PST
  (awhile-abs "1970-01-01T10:17:42-08"  :d 'ss) => "18h17m42s"
  (awhile-abs "1970-01-01T10:17:42 PST" :d 'ss) => "18h17m42s"
  (awhile-abs "1970-01-01 10:17:42 PST" :d 'ss) => "18h17m42s"

  ;;;;; Adding :n or :S have no effect
  (awhile-abs "1970-01-08T00+00" :d 'ss)                            => "1W"
  (awhile-abs "1970-01-08T00+00" :d 'ss :S t)                       => "1W"
  (awhile-abs "1970-01-08T00+00" :d 'ss :n 86400)                   => "1W"
  (awhile-abs "1970-01-08T00+00" :d 'ss :n 86400 :S t)              => "1W"
  (awhile-abs "1970-01-08T00+00" :d 'ss :n "1970-01-02T00+00")      => "1W"
  (awhile-abs "1970-01-08T00+00" :d 'ss :n "1970-01-02T00+00" :S t) => "1W"

  ;;;;; Input times can be in different formats
  ;;;;;; Timestamp string
  (awhile-abs "1970-01-31T10:17:42Z"   :d 'ss)      => "4W2D10h17m42s"
  (awhile-abs "1970-01-31T10:17:42+00" :d 'ss)      => "4W2D10h17m42s"
  ;;;;;; Integer seconds since the Epoch
  (awhile-abs 2629062                  :d 'ss)      => "4W2D10h17m42s"
  ;;;;;; Float seconds since the Epoch
  (awhile-abs 2629062.4242424          :d 'ss)      => "4W2D10h17m42s"
  ;;;;;; Encoded time (HIGH LOW MICRO PICO)
  (awhile-abs '(40 7622)               :d 'ss)      => "4W2D10h17m42s"
  (awhile-abs '(40 7622 424242)        :d 'ss)      => "4W2D10h17m42s"
  (awhile-abs '(40 7622 424242 400098) :d 'ss)      => "4W2D10h17m42s"
  ;;;;;; Encoded time (TICKS . HZ)
  (awhile-abs '(26290624242424 . 10000000)  :d 'ss) => "4W2D10h17m42s"
  ;;;;;; Decoded time (SEC MINUTE HOUR DAY MONTH YEAR DOW DST UTCOFF)
  (awhile-abs '(42 17 10 31 1 1970 6 nil 0) :d 'ss) => "4W2D10h17m42s"


  ;;;; Display list of values
  (awhile-abs "1970-01-07T00+00" :d 'lv) => '(nil 0 0 0 6 0 0 0)
  (awhile-abs "1970-01-07T01+00" :d 'lv) => '(nil 0 0 0 6 1 0 0)
  (awhile-abs "1970-01-07T01-08" :d 'lv) => '(nil 0 0 0 6 9 0 0)

  (awhile-abs "1970-01-12T03-08"     :d 'lv) => '(nil 0 0 1 4 11 0 0)
  (awhile-abs "1970-01-12T03:00 PST" :d 'lv) => '(nil 0 0 1 4 11 0 0)

  ;;;;; Note that our "year" and "month" units are averaged over 4 years:
  (awhile-abs 31557600 :d 'lv)           => '(nil 1 0 0 0 0 0 0)
  (awhile-abs  2629800 :d 'lv)           => '(nil 0 1 0 0 0 0 0)
  (awhile-abs 31557600 :d 'lv :u "Dhms") => '(nil 0 0 0 365 6 0 0)
  (awhile-abs  2629800 :d 'lv :u "Dhms") => '(nil 0 0 0 30 10 30 0)

  (awhile-abs "1970-01-01T00:00:01+00" :d 'lv) => '(nil 0 0 0 0 0 0 1)
  (awhile-abs "1970-01-01T00:01+00"    :d 'lv) => '(nil 0 0 0 0 0 1 0)
  (awhile-abs "1970-01-01T01+00"       :d 'lv) => '(nil 0 0 0 0 1 0 0)
  (awhile-abs "1970-01-02T00+00"       :d 'lv) => '(nil 0 0 0 1 0 0 0)
  (awhile-abs "1970-01-08T00+00"       :d 'lv) => '(nil 0 0 1 0 0 0 0)
  (awhile-abs "1970-01-31T10:30+00"    :d 'lv) => '(nil 0 1 0 0 0 0 0)
  (awhile-abs "1971-01-01T06+00"       :d 'lv) => '(nil 1 0 0 0 0 0 0)

  (awhile-abs "1971-01-02T06:01:01+00" :d 'lv)
  => '(nil 1 0 0 1 0 1 1)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lv :c 3)
  => '(nil 1 0 0 1 0 1 0)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lv :u "YMD")
  => '(nil 1 0 0 1 0 0 0)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lv :u "Yhm")
  => '(nil 1 0 0 0 24 1 0)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lv :c 2 :u "Yhm")
  => '(nil 1 0 0 0 24 0 0)

  ;;;;; Just convert some amount of seconds
  (awhile-abs   3661 :d 'lv) => '(nil 0 0 0 0 1 1 1)
  (awhile-abs   7322 :d 'lv) => '(nil 0 0 0 0 2 2 2)
  (awhile-abs  73220 :d 'lv) => '(nil 0 0 0 0 20 20 20)
  (awhile-abs 100000 :d 'lv) => '(nil 0 0 0 1 3 46 40)


  ;;;; Display list of keys and values
  (awhile-abs "1970-01-07T00+00" :d 'lp) => '(S nil Y 0 M 0 W 0 D 6 h 0 m 0 s 0)
  (awhile-abs "1970-01-07T01+00" :d 'lp) => '(S nil Y 0 M 0 W 0 D 6 h 1 m 0 s 0)
  (awhile-abs "1970-01-07T01-08" :d 'lp) => '(S nil Y 0 M 0 W 0 D 6 h 9 m 0 s 0)

  (awhile-abs "1970-01-12T03-08"     :d 'lp)
  => '(S nil Y 0 M 0 W 1 D 4 h 11 m 0 s 0)
  (awhile-abs "1970-01-12T03:00 PST" :d 'lp)
  => '(S nil Y 0 M 0 W 1 D 4 h 11 m 0 s 0)

  ;;;;; Note that our "year" and "month" units are averaged over 4 years:
  (awhile-abs 31557600 :d 'lp) => '(S nil Y 1 M 0 W 0 D 0 h 0 m 0 s 0)
  (awhile-abs  2629800 :d 'lp) => '(S nil Y 0 M 1 W 0 D 0 h 0 m 0 s 0)
  (awhile-abs 31557600 :d 'lp :u "Dhms")
  => '(S nil Y 0 M 0 W 0 D 365 h 6 m 0 s 0)
  (awhile-abs  2629800 :d 'lp :u "Dhms")
  => '(S nil Y 0 M 0 W 0 D 30 h 10 m 30 s 0)

  (awhile-abs "1970-01-01T00:00:01+00" :d 'lp)
  => '(S nil Y 0 M 0 W 0 D 0 h 0 m 0 s 1)
  (awhile-abs "1970-01-01T00:01+00"    :d 'lp)
  => '(S nil Y 0 M 0 W 0 D 0 h 0 m 1 s 0)
  (awhile-abs "1970-01-01T01+00"       :d 'lp)
  => '(S nil Y 0 M 0 W 0 D 0 h 1 m 0 s 0)
  (awhile-abs "1970-01-02T00+00"       :d 'lp)
  => '(S nil Y 0 M 0 W 0 D 1 h 0 m 0 s 0)
  (awhile-abs "1970-01-08T00+00"       :d 'lp)
  => '(S nil Y 0 M 0 W 1 D 0 h 0 m 0 s 0)
  (awhile-abs "1970-01-31T10:30+00"    :d 'lp)
  => '(S nil Y 0 M 1 W 0 D 0 h 0 m 0 s 0)
  (awhile-abs "1971-01-01T06+00"       :d 'lp)
  => '(S nil Y 1 M 0 W 0 D 0 h 0 m 0 s 0)

  (awhile-abs "1971-01-02T06:01:01+00" :d 'lp)
  => '(S nil Y 1 M 0 W 0 D 1 h 0 m 1 s 1)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lp :c 3)
  => '(S nil Y 1 M 0 W 0 D 1 h 0 m 1 s 0)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lp :u "YMD")
  => '(S nil Y 1 M 0 W 0 D 1 h 0 m 0 s 0)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lp :u "Yhm")
  => '(S nil Y 1 M 0 W 0 D 0 h 24 m 1 s 0)
  (awhile-abs "1971-01-02T06:01:01+00" :d 'lp :c 2 :u "Yhm")
  => '(S nil Y 1 M 0 W 0 D 0 h 24 m 0 s 0)

  ;;;;; Just convert some amount of seconds
  (awhile-abs   3661 :d 'lp) => '(S nil Y 0 M 0 W 0 D 0 h 1 m 1 s 1)
  (awhile-abs   7322 :d 'lp) => '(S nil Y 0 M 0 W 0 D 0 h 2 m 2 s 2)
  (awhile-abs  73220 :d 'lp) => '(S nil Y 0 M 0 W 0 D 0 h 20 m 20 s 20)
  (awhile-abs 100000 :d 'lp) => '(S nil Y 0 M 0 W 0 D 1 h 3 m 46 s 40))

(exemplify-ert awhile-now
  ;;; Display options
  ;;   Note: current time is used when you omit :n TIME2
  ;;;; Display long string
  (awhile-now "2042-12-07" :n "2042-12-02")      => "5 days from now"
  (awhile-now "2042-12-07" :n "2042-12-02T08")   => "4 days, 16 hours from now"
  (awhile-now "2042-12-07" :n "2042-12-12")      => "5 days ago"
  (awhile-now "2042-12-07" :n "2042-12-12T08")   => "5 days, 8 hours ago"

  (awhile-now "2042-12-12T03-08"  :n "2042-12-12T03+00")  => "8 hours from now"
  (awhile-now "2042-12-12T03 PST" :n "2042-12-12T03 UTC") => "8 hours from now"

  ;;;;; Note that our "year" and "month" units are averaged over 4 years:
  (awhile-now 31557600 :n 0 :S 0)           => "1 year"  ; exactly 12 months
  (awhile-now  2629800 :n 0 :S 0)           => "1 month"
  (awhile-now 31557600 :n 0 :S 0 :u "Dhms") => "365 days, 6 hours"
  (awhile-now  2629800 :n 0 :S 0 :u "Dhms") => "30 days, 10 hours, 30 minutes"

  (awhile-now "2042-12-07" :n "2041-11-04T11:24:42")
  => "1 year, 1 month, 1 day, 20 hours, 5 minutes, 18 seconds from now"

  (awhile-now "2042-12-07" :n "2041-11-04T11:24:42" :c 4)
  => "1 year, 1 month, 1 day, 20 hours from now"

  (awhile-now "2042-12-07" :n "2041-11-04T11:24:42" :u "YMD")
  => "1 year, 1 month, 2 days from now"

  (awhile-now "2042-12-07" :n "2041-11-04T11:24:42" :u "YWD")
  => "1 year, 4 weeks, 4 days from now"

  (awhile-now "2042-12-07" :n "2041-11-04T11:24:42" :u "YD")
  => "1 year, 32 days from now"

  (awhile-now "2042-12-07" :n "2041-11-04T11:24" :c 2 :u "YMD")
  => "1 year, 1 month from now"

  ;;;;; With and without sign information
  (awhile-now "2042-12-07" :n "2042-12-04")      => "3 days from now"
  (awhile-now "2042-12-07" :n "2042-12-07")      => "now"
  (awhile-now "2042-12-07" :n "2042-12-10")      => "3 days ago"
  (awhile-now "2042-12-07" :n "2042-12-04" :S 0) => "3 days"
  (awhile-now "2042-12-07" :n "2042-12-07" :S 0) => "0 seconds"
  (awhile-now "2042-12-07" :n "2042-12-10" :S 0) => "3 days"


  ;;;; Display short string
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-07")    => "+0s"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-02")    => "+5D"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-02T08") => "+4D16h"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-12")    => "-5D"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-12T08") => "-5D8h"

  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04T11:24:42") => "+1Y1M1D20h5m18s"
  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04T11:24:42" :c 4) => "+1Y1M1D20h"
  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04T11:24:42" :u"YMD") => "+1Y1M2D"
  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04T11:24:42" :u"YWD") => "+1Y4W4D"
  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04T11:24:42" :u"YD")   => "+1Y32D"
  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04T11:24" :c 2 :u"YMD") => "+1Y1M"

  ;;;;; Input times can be in different formats
  ;;;;;; Timestamp string
  ;; (changing the "now time" here, but could have changed the other instead)
  (awhile-now "2042-12-07" :d 'ss :n "Mon Nov 4 11:24 2041")   => "+1Y1M1D20h6m"
  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04 11:24")       => "+1Y1M1D20h6m"
  (awhile-now "2042-12-07" :d 'ss :n "<2041-11-04 Mon 11:24>") => "+1Y1M1D20h6m"
  (awhile-now "2042-12-07" :d 'ss :n "[2041-11-04 Mon 11:24]") => "+1Y1M1D20h6m"
  (awhile-now "2042-12-07" :d 'ss :n "2041-11-04T11:24")       => "+1Y1M1D20h6m"
  (awhile-now "2042-12-07" :d 'ss :n "2041-W45-1T11:24")       => "+1Y1M1D20h6m"
  (awhile-now "2042-12-07" :d 'ss :n "2041-308T11:24")         => "+1Y1M1D20h6m"
  ;;
  (awhile-now "1970-01-31T10:17:42Z"   :d 'ss :n 0)          => "+4W2D10h17m42s"
  (awhile-now "1970-01-31T10:17:42+00" :d 'ss :n 0)          => "+4W2D10h17m42s"
  ;;;;;; Integer seconds since the Epoch
  (awhile-now 2301523200      :d 'ss :n 2267177040)          => "+1Y1M1D20h6m"
  (awhile-now 2629062                  :d 'ss :n 0)          => "+4W2D10h17m42s"
  ;;;;;; Float seconds since the Epoch
  (awhile-now 2629062.4242424          :d 'ss :n 0)          => "+4W2D10h17m42s"
  ;;;;;; Encoded time (HIGH LOW MICRO PICO)
  (awhile-now '(40 7622)               :d 'ss :n 0)          => "+4W2D10h17m42s"
  (awhile-now '(40 7622 424242)        :d 'ss :n 0)          => "+4W2D10h17m42s"
  (awhile-now '(40 7622 424242 400098) :d 'ss :n 0)          => "+4W2D10h17m42s"
  ;;;;;; Encoded time (TICKS . HZ)
  (awhile-now '(26290624242424 . 10000000)  :d 'ss :n 0)     => "+4W2D10h17m42s"
  ;;;;;; Decoded time (SEC MINUTE HOUR DAY MONTH YEAR DOW DST UTCOFF)
  (awhile-now '(42 17 10 31 1 1970 6 nil 0) :d 'ss :n 0)     => "+4W2D10h17m42s"

  ;;;;; With and without sign information
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-04")      => "+3D"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-07")      => "+0s"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-10")      => "-3D"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-04" :S 0) => "3D"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-07" :S 0) => "0s"
  (awhile-now "2042-12-07" :d 'ss :n "2042-12-10" :S 0) => "3D"

  ;;;;; Test timezones
  ;; UTC
  (awhile-now "1970-01-01T10:17:42Z"    :d 'ss :n 0) => "+10h17m42s"
  (awhile-now "1970-01-01T10:17:42+00"  :d 'ss :n 0) => "+10h17m42s"
  (awhile-now "1970-01-01T10:17:42 UTC" :d 'ss :n 0) => "+10h17m42s"
  (awhile-now "1970-01-01 10:17:42 GMT" :d 'ss :n 0) => "+10h17m42s"
  ;; PST
  (awhile-now "1970-01-01T10:17:42-08"  :d 'ss :n 0) => "+18h17m42s"
  (awhile-now "1970-01-01T10:17:42 PST" :d 'ss :n 0) => "+18h17m42s"
  (awhile-now "1970-01-01 10:17:42 PST" :d 'ss :n 0) => "+18h17m42s"


  ;;;; Display list of values
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-07")    => '(+ 0 0 0 0 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-02")    => '(+ 0 0 0 5 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-02T08") => '(+ 0 0 0 4 16 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-12")    => '(- 0 0 0 5 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-12T08") => '(- 0 0 0 5 8 0 0)

  (awhile-now "2042-12-07" :d 'lv :n "2041-11-04T11:24:42")
  => '(+ 1 1 0 1 20 5 18)
  (awhile-now "2042-12-07" :d 'lv :n "2041-11-04T11:24:42" :c 4)
  => '(+ 1 1 0 1 20 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2041-11-04T11:24:42" :u "YMD")
  => '(+ 1 1 0 2 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2041-11-04T11:24:42" :u "YWD")
  => '(+ 1 0 4 4 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2041-11-04T11:24:42" :u "YD")
  => '(+ 1 0 0 32 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2041-11-04T11:24" :c 2 :u "YMD")
  => '(+ 1 1 0 0 0 0 0)

  ;;;;; With and without sign information
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-04")      => '(+ 0 0 0 3 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-07")      => '(+ 0 0 0 0 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-10")      => '(- 0 0 0 3 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-04" :S 0) => '(nil 0 0 0 3 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-07" :S 0) => '(nil 0 0 0 0 0 0 0)
  (awhile-now "2042-12-07" :d 'lv :n "2042-12-10" :S 0) => '(nil 0 0 0 3 0 0 0)


  ;;;; Display list of keys and values
  (awhile-now "2042-12-07" :d 'lp :n "2042-12-07")
  => '(S + Y 0 M 0 W 0 D 0 h 0 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2042-12-02")
  => '(S + Y 0 M 0 W 0 D 5 h 0 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2042-12-02T08")
  => '(S + Y 0 M 0 W 0 D 4 h 16 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2042-12-12")
  => '(S - Y 0 M 0 W 0 D 5 h 0 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2042-12-12T08")
  => '(S - Y 0 M 0 W 0 D 5 h 8 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2041-11-04T11:24:42")
  => '(S + Y 1 M 1 W 0 D 1 h 20 m 5 s 18)

  (awhile-now "2042-12-07" :d 'lp :n "2041-11-04T11:24:42" :c 4)
  => '(S + Y 1 M 1 W 0 D 1 h 20 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2041-11-04T11:24:42" :u "YMD")
  => '(S + Y 1 M 1 W 0 D 2 h 0 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2041-11-04T11:24:42" :u "YWD")
  => '(S + Y 1 M 0 W 4 D 4 h 0 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2041-11-04T11:24:42" :u "YD")
  => '(S + Y 1 M 0 W 0 D 32 h 0 m 0 s 0)

  (awhile-now "2042-12-07" :d 'lp :n "2041-11-04T11:24" :c 2 :u "YMD")
  => '(S + Y 1 M 1 W 0 D 0 h 0 m 0 s 0)

  ;;;;; With and without sign information
  (awhile-now "2042-12-07" :d 'lp :n "2042-12-04")
  => '(S + Y 0 M 0 W 0 D 3 h 0 m 0 s 0)
  (awhile-now "2042-12-07" :d 'lp :n "2042-12-07")
  => '(S + Y 0 M 0 W 0 D 0 h 0 m 0 s 0)
  (awhile-now "2042-12-07" :d 'lp :n "2042-12-10")
  => '(S - Y 0 M 0 W 0 D 3 h 0 m 0 s 0)
  (awhile-now "2042-12-07" :d 'lp :n "2042-12-04" :S 0)
  => '(S nil Y 0 M 0 W 0 D 3 h 0 m 0 s 0)
  (awhile-now "2042-12-07" :d 'lp :n "2042-12-07" :S 0)
  => '(S nil Y 0 M 0 W 0 D 0 h 0 m 0 s 0)
  (awhile-now "2042-12-07" :d 'lp :n "2042-12-10" :S 0)
  => '(S nil Y 0 M 0 W 0 D 3 h 0 m 0 s 0))


;;;;;; From units to either other formats or back to seconds

(exemplify-ert awhile-rev
  ;;;; Back to seconds
  ;;;;; from 'sl format
  (awhile-rev "now")                                      => '(+ . 0)
  (awhile-rev "0 seconds")                                => '(nil . 0)
  (awhile-rev "2 hours")                                  => '(nil . 7200)
  (awhile-rev "2 hours ago")                              => '(- . 7200)
  (awhile-rev "2 hours from now")                         => '(+ . 7200)
  (awhile-rev "2 hours, 46 minutes, 40 seconds")          => '(nil . 10000)
  (awhile-rev "2 hours, 46 minutes, 40 seconds ago")      => '(- . 10000)
  (awhile-rev "2 hours, 46 minutes, 40 seconds from now") => '(+ . 10000)

  ;;;;; from 'ss format
  (awhile-rev "+0s")                                      => '(+ . 0)
  (awhile-rev "0s")                                       => '(nil . 0)
  (awhile-rev "2h")                                       => '(nil . 7200)
  (awhile-rev "-2h")                                      => '(- . 7200)
  (awhile-rev "+2h")                                      => '(+ . 7200)
  (awhile-rev "2h46m40s")                                 => '(nil . 10000)
  (awhile-rev "-2h46m40s")                                => '(- . 10000)
  (awhile-rev "+2h46m40s")                                => '(+ . 10000)

  ;;;;; from 'lv format
  (awhile-rev '(+   0 0 0 0 0  0  0))                     => '(+ . 0)
  (awhile-rev '(nil 0 0 0 0 0  0  0))                     => '(nil . 0)
  (awhile-rev '(nil 0 0 0 0 2  0  0))                     => '(nil . 7200)
  (awhile-rev '(-   0 0 0 0 2  0  0))                     => '(- . 7200)
  (awhile-rev '(+   0 0 0 0 2  0  0))                     => '(+ . 7200)
  (awhile-rev '(nil 0 0 0 0 2 46 40))                     => '(nil . 10000)
  (awhile-rev '(-   0 0 0 0 2 46 40))                     => '(- . 10000)
  (awhile-rev '(+   0 0 0 0 2 46 40))                     => '(+ . 10000)
  ;;;;; from 'lp format

  (awhile-rev '(S +   Y 0 M 0 W 0 D 0 h 0 m  0 s  0))     => '(+ . 0)
  (awhile-rev '(S nil Y 0 M 0 W 0 D 0 h 0 m  0 s  0))     => '(nil . 0)
  (awhile-rev '(S nil Y 0 M 0 W 0 D 0 h 2 m  0 s 0 ))     => '(nil . 7200)
  (awhile-rev '(S -   Y 0 M 0 W 0 D 0 h 2 m  0 s 0 ))     => '(- . 7200)
  (awhile-rev '(S +   Y 0 M 0 W 0 D 0 h 2 m  0 s 0 ))     => '(+ . 7200)
  (awhile-rev '(S nil Y 0 M 0 W 0 D 0 h 2 m 46 s 40))     => '(nil . 10000)
  (awhile-rev '(S -   Y 0 M 0 W 0 D 0 h 2 m 46 s 40))     => '(- . 10000)
  (awhile-rev '(S +   Y 0 M 0 W 0 D 0 h 2 m 46 s 40))     => '(+ . 10000)

  ;;;; To other formats
  ;;;;; to 'ss format
  (awhile-rev "+0s"    :d 'ss)       => "+0s"
  (awhile-rev "0s"     :d 'ss)       => "0s"
  (awhile-rev "2h"     :d 'ss)       => "2h"
  (awhile-rev "-2h"    :d 'ss)       => "-2h"
  (awhile-rev "+2h"    :d 'ss)       => "+2h"
  (awhile-rev "2h42m"  :d 'ss)       => "2h42m"
  (awhile-rev "-2h42m" :d 'ss)       => "-2h42m"
  (awhile-rev "+2h42m" :d 'ss)       => "+2h42m"
  (awhile-rev "2h42m"  :d 'ss :c 1)  => "3h"
  (awhile-rev "2h42m"  :d 'ss :u"h") => "3h"
  (awhile-rev "-2h42m" :d 'ss :u"h") => "-3h"
  (awhile-rev "+2h42m" :d 'ss :u"h") => "+3h"
  (awhile-rev "+2h42m" :d 'ss :u"m") => "+162m"

  ;;;;; to 'sl format
  (awhile-rev "+0s"    :d 'sl)       => "now"
  (awhile-rev "0s"     :d 'sl)       => "0 seconds"
  (awhile-rev "2h"     :d 'sl)       => "2 hours"
  (awhile-rev "-2h"    :d 'sl)       => "2 hours ago"
  (awhile-rev "+2h"    :d 'sl)       => "2 hours from now"
  (awhile-rev "2h42m"  :d 'sl)       => "2 hours, 42 minutes"
  (awhile-rev "-2h42m" :d 'sl)       => "2 hours, 42 minutes ago"
  (awhile-rev "+2h42m" :d 'sl)       => "2 hours, 42 minutes from now"
  (awhile-rev "2h42m"  :d 'sl :c 1)  => "3 hours"
  (awhile-rev "2h42m"  :d 'sl :u"h") => "3 hours"
  (awhile-rev "-2h42m" :d 'sl :u"h") => "3 hours ago"
  (awhile-rev "+2h42m" :d 'sl :u"h") => "3 hours from now"
  (awhile-rev "+2h42m" :d 'sl :u"m") => "162 minutes from now"

  ;;;;; to 'lv format
  (awhile-rev "+0s"    :d 'lv)       => '(+ 0 0 0 0 0 0 0)
  (awhile-rev "0s"     :d 'lv)       => '(nil 0 0 0 0 0 0 0)
  (awhile-rev "2h"     :d 'lv)       => '(nil 0 0 0 0 2 0 0)
  (awhile-rev "-2h"    :d 'lv)       => '(- 0 0 0 0 2 0 0)
  (awhile-rev "+2h"    :d 'lv)       => '(+ 0 0 0 0 2 0 0)
  (awhile-rev "2h42m"  :d 'lv)       => '(nil 0 0 0 0 2 42 0)
  (awhile-rev "-2h42m" :d 'lv)       => '(- 0 0 0 0 2 42 0)
  (awhile-rev "+2h42m" :d 'lv)       => '(+ 0 0 0 0 2 42 0)
  (awhile-rev "2h42m"  :d 'lv :c 1)  => '(nil 0 0 0 0 3 0 0)
  (awhile-rev "2h42m"  :d 'lv :u"h") => '(nil 0 0 0 0 3 0 0)
  (awhile-rev "-2h42m" :d 'lv :u"h") => '(- 0 0 0 0 3 0 0)
  (awhile-rev "+2h42m" :d 'lv :u"h") => '(+ 0 0 0 0 3 0 0)
  (awhile-rev "+2h42m" :d 'lv :u"m") => '(+ 0 0 0 0 0 162 0)

  ;;;;; to 'lp format
  (awhile-rev "+0s"    :d 'lp)       => '(S + Y 0 M 0 W 0 D 0 h 0 m 0 s 0)
  (awhile-rev "0s"     :d 'lp)       => '(S nil Y 0 M 0 W 0 D 0 h 0 m 0 s 0)
  (awhile-rev "2h"     :d 'lp)       => '(S nil Y 0 M 0 W 0 D 0 h 2 m 0 s 0)
  (awhile-rev "-2h"    :d 'lp)       => '(S - Y 0 M 0 W 0 D 0 h 2 m 0 s 0)
  (awhile-rev "+2h"    :d 'lp)       => '(S + Y 0 M 0 W 0 D 0 h 2 m 0 s 0)
  (awhile-rev "2h42m"  :d 'lp)       => '(S nil Y 0 M 0 W 0 D 0 h 2 m 42 s 0)
  (awhile-rev "-2h42m" :d 'lp)       => '(S - Y 0 M 0 W 0 D 0 h 2 m 42 s 0)
  (awhile-rev "+2h42m" :d 'lp)       => '(S + Y 0 M 0 W 0 D 0 h 2 m 42 s 0)
  (awhile-rev "2h42m"  :d 'lp :c 1)  => '(S nil Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "2h42m"  :d 'lp :u"h") => '(S nil Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "-2h42m" :d 'lp :u"h") => '(S - Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "+2h42m" :d 'lp :u"h") => '(S + Y 0 M 0 W 0 D 0 h 3 m 0 s 0)
  (awhile-rev "+2h42m" :d 'lp :u"m") => '(S + Y 0 M 0 W 0 D 0 h 0 m 162 s 0))


;;;;;; From ISO 8601 durations and intervals

(exemplify-ert awhile-secs-durn
  (awhile-secs-durn "P1M")        => 2678400  ; 31 days
  ;; 1 hour, 1 minute, 1 second
  (awhile-secs-durn "PT1H1M1S")   =>   3661
  (awhile-secs-durn "PT1H1M1S" t) =>  -3661
  (awhile-secs-durn "P1D")        =>  86400
  (awhile-secs-durn "P1D" t)      => -86400
  ;; That's right! The difference in absolute values below is 86400s, one day.
  ;; - To get to 1972-01-01, you add      730 days.
  ;; - To get to 1968-01-01, you subtract 731 days: it includes 1968-02-29.
  ;;
  ;; Remember: "Y" here refers to a change in the date's year number, whose
  ;; number of days depend on the reference year; whereas "Y" in awhile's
  ;; output format is fixed as 365.25 days. Same goes for month.
  (awhile-secs-durn "P2Y")     =>  63072000
  (awhile-secs-durn "P2Y" t)   => -63158400)

(exemplify-ert awhile-diff-durn
  ;; These tests might fail when run close to changes in DST.
  ;; Incrementing the date's day would then add 23h or 25h...
  (awhile-diff-durn "P1D") => 86400
  (awhile-diff-durn "PT1h") => 3600
  (awhile-diff-durn "PT1m")   => 60
  (awhile-diff-durn "PT1s")    => 1)

(exemplify-ert awhile-diff-ival
  ;;;; The three interval formats are accepted
  (awhile-diff-ival "2042-01-01T00Z/2042-01-02T00Z") =>  86400
  (awhile-diff-ival "2042-01-02T00Z/2042-01-01T00Z") => -86400
  (awhile-diff-ival "2042-01-01T00Z/P1D")            =>  86400
  (awhile-diff-ival "P1D/2042-01-01T00Z")            => -86400
  (awhile-diff-ival "2042-01-01T23Z/P1M")      => 2678400   ; 31 days
  ;; 1 hour, 1 minute, 1 second
  (awhile-diff-ival "2042-01-01T23Z/PT1H1M1S") =>  3661
  (awhile-diff-ival "PT1H1M1S/2042-01-01T23Z") => -3661

  ;; That's right! The difference in absolute values below is 86400s, one day.
  ;; - To get to 2044-01-01, you add      730 days.
  ;; - To get to 2040-01-01, you subtract 731 days: it includes 2040-02-29.
  ;;
  ;; Remember: "Y" here refers to a change in the date's year number, whose
  ;; number of days depend on the reference year; whereas "Y" in awhile's
  ;; output format is fixed as 365.25 days. Same goes for month.
  (awhile-diff-ival "2042-01-01T00Z/P2Y")   =>  63072000
  (awhile-diff-ival "P2Y/2042-01-01T00Z")   => -63158400)

(exemplify-ert awhile-abs-durn
  (awhile-abs-durn "P1M" nil :u"D" :d 'ss) => "31D"
  (awhile-abs-durn "P1M" nil :u"D") => "31 days"
  ;; 1 hour, 1 minute, 1 second
  (awhile-abs-durn "PT1H1M1S")      => "1 hour, 1 minute, 1 second"
  (awhile-abs-durn "PT1H1M1S" t)    => "1 hour, 1 minute, 1 second"
  (awhile-abs-durn "P1D")           => "1 day"
  (awhile-abs-durn "P1D" t)         => "1 day"

  ;; That's right!
  ;; - To get to 1972-01-01, you add      730 days.
  ;; - To get to 1968-01-01, you subtract 731 days: it includes 1968-02-29.
  ;;
  ;; Remember: "Y" here refers to a change in the date's year number, whose
  ;; number of days depend on the reference year; whereas "Y" in awhile's
  ;; output format is fixed as 365.25 days. Same goes for month.
  (awhile-abs-durn "P2Y" nil :u"D") => "730 days"
  (awhile-abs-durn "P2Y" t   :u"D") => "731 days")

(exemplify-ert awhile-now-durn
  ;; These tests might fail when run close to changes in DST.
  ;; Incrementing the date's day would then add 23h or 25h...
  ;;; Different output formats
  ;;;; Display long string
  (awhile-now-durn "P1D")           => "1 day from now"
  (awhile-now-durn "PT1h")          => "1 hour from now"
  (awhile-now-durn "PT1m")          => "1 minute from now"
  (awhile-now-durn "PT1s")          => "1 second from now"
  ;;
  (awhile-now-durn "P1D"  t)        => "1 day ago"
  (awhile-now-durn "PT1h" t)        => "1 hour ago"
  (awhile-now-durn "PT1m" t)        => "1 minute ago"
  (awhile-now-durn "PT1s" t)        => "1 second ago"
  ;;
  (awhile-now-durn "P1D"  nil :S 0) => "1 day"
  (awhile-now-durn "PT1h" nil :S 0) => "1 hour"
  (awhile-now-durn "PT1m" nil :S 0) => "1 minute"
  (awhile-now-durn "PT1s" nil :S 0) => "1 second"

  ;;;; Display short string
  (awhile-now-durn "P1D"  nil :d 'ss)       => "+1D"
  (awhile-now-durn "PT1h" nil :d 'ss)       => "+1h"
  (awhile-now-durn "PT1m" nil :d 'ss)       => "+1m"
  (awhile-now-durn "PT1s" nil :d 'ss)       => "+1s"
  ;;
  (awhile-now-durn "P1D"  t :d 'ss)         => "-1D"
  (awhile-now-durn "PT1h" t :d 'ss)         => "-1h"
  (awhile-now-durn "PT1m" t :d 'ss)         => "-1m"
  (awhile-now-durn "PT1s" t :d 'ss)         => "-1s"
  ;;
  (awhile-now-durn "P1D"  nil  :d 'ss :S 0) => "1D"
  (awhile-now-durn "PT1h" nil  :d 'ss :S 0) => "1h"
  (awhile-now-durn "PT1m" nil  :d 'ss :S 0) => "1m"
  (awhile-now-durn "PT1s" nil  :d 'ss :S 0) => "1s"

  ;;;; Display list of values
  (awhile-now-durn "P1D"  nil :d 'lv)       => '(+ 0 0 0 1 0 0 0)
  (awhile-now-durn "PT1h" nil :d 'lv)       => '(+ 0 0 0 0 1 0 0)
  (awhile-now-durn "PT1m" nil :d 'lv)       => '(+ 0 0 0 0 0 1 0)
  (awhile-now-durn "PT1s" nil :d 'lv)       => '(+ 0 0 0 0 0 0 1)
  ;;
  (awhile-now-durn "P1D"  t :d 'lv)         => '(- 0 0 0 1 0 0 0)
  (awhile-now-durn "PT1h" t :d 'lv)         => '(- 0 0 0 0 1 0 0)
  (awhile-now-durn "PT1m" t :d 'lv)         => '(- 0 0 0 0 0 1 0)
  (awhile-now-durn "PT1s" t :d 'lv)         => '(- 0 0 0 0 0 0 1)
  ;;
  (awhile-now-durn "P1D"  nil  :d 'lv :S 0) => '(nil 0 0 0 1 0 0 0)
  (awhile-now-durn "PT1h" nil  :d 'lv :S 0) => '(nil 0 0 0 0 1 0 0)
  (awhile-now-durn "PT1m" nil  :d 'lv :S 0) => '(nil 0 0 0 0 0 1 0)
  (awhile-now-durn "PT1s" nil  :d 'lv :S 0) => '(nil 0 0 0 0 0 0 1)

  ;;;; Display list of keys and values
  (awhile-now-durn "P1D"  nil :d 'lp) => '(S + Y 0 M 0 W 0 D 1 h 0 m 0 s 0)
  (awhile-now-durn "PT1h" nil :d 'lp) => '(S + Y 0 M 0 W 0 D 0 h 1 m 0 s 0)
  (awhile-now-durn "PT1m" nil :d 'lp) => '(S + Y 0 M 0 W 0 D 0 h 0 m 1 s 0)
  (awhile-now-durn "PT1s" nil :d 'lp) => '(S + Y 0 M 0 W 0 D 0 h 0 m 0 s 1)
  ;;
  (awhile-now-durn "P1D"  t :d 'lp)   => '(S - Y 0 M 0 W 0 D 1 h 0 m 0 s 0)
  (awhile-now-durn "PT1h" t :d 'lp)   => '(S - Y 0 M 0 W 0 D 0 h 1 m 0 s 0)
  (awhile-now-durn "PT1m" t :d 'lp)   => '(S - Y 0 M 0 W 0 D 0 h 0 m 1 s 0)
  (awhile-now-durn "PT1s" t :d 'lp)   => '(S - Y 0 M 0 W 0 D 0 h 0 m 0 s 1)
  ;;
  (awhile-now-durn "P1D" nil :d 'lp :S 0) => '(S nil Y 0 M 0 W 0 D 1 h 0 m 0 s 0)
  (awhile-now-durn"PT1h" nil :d 'lp :S 0) => '(S nil Y 0 M 0 W 0 D 0 h 1 m 0 s 0)
  (awhile-now-durn"PT1m" nil :d 'lp :S 0) => '(S nil Y 0 M 0 W 0 D 0 h 0 m 1 s 0)
  (awhile-now-durn"PT1s" nil :d 'lp :S 0) => '(S nil Y 0 M 0 W 0 D 0 h 0 m 0 s 1))

(exemplify-ert awhile-now-ival
  ;;;; The three interval formats are accepted
  (awhile-now-ival "2042-01-01T00Z/2042-01-02T00Z")      => "1 day from now"
  (awhile-now-ival "2042-01-02T00Z/2042-01-01T00Z")      => "1 day ago"
  (awhile-now-ival "2042-01-01T00Z/2042-01-02T00Z" :S 0) => "1 day"
  (awhile-now-ival "2042-01-02T00Z/2042-01-01T00Z" :S 0) => "1 day"

  (awhile-now-ival "2042-01-01T00Z/P1D")                 => "1 day from now"
  (awhile-now-ival "P1D/2042-01-01T00Z")                 => "1 day ago"
  (awhile-now-ival "2042-01-01T00Z/P1D" :S 0)            => "1 day"
  (awhile-now-ival "P1D/2042-01-01T00Z" :S 0)            => "1 day"

  (awhile-now-ival "2042-01-01T23Z/P1M" :u"D")           => "31 days from now"
  (awhile-now-ival "2042-01-01T23Z/P1M" :u"D" :S 0)      => "31 days"

  (awhile-now-ival "2042-01-01/PT1H1M1S") => "1 hour, 1 minute, 1 second from now"
  (awhile-now-ival "PT1H1M1S/2042-01-01") => "1 hour, 1 minute, 1 second ago"
  (awhile-now-ival "2042-01-01/PT1H1M1S" :S 0) => "1 hour, 1 minute, 1 second"
  (awhile-now-ival "PT1H1M1S/2042-01-01" :S 0) => "1 hour, 1 minute, 1 second"

  ;; That's right!
  ;; - To get to 2044-01-01, you add      730 days.
  ;; - To get to 2040-01-01, you subtract 731 days: it includes 2040-02-29.
  ;;
  ;; Remember: "Y" here refers to a change in the date's year number, whose
  ;; number of days depend on the reference year; whereas "Y" in awhile's
  ;; output format is fixed as 365.25 days. Same goes for month.
  (awhile-now-ival "2042-01-01T00Z/P2Y" :u"Dhms")      => "730 days from now"
  (awhile-now-ival "P2Y/2042-01-01T00Z" :u"Dhms")      => "731 days ago"
  (awhile-now-ival "2042-01-01T00Z/P2Y" :u"Dhms" :S 0) => "730 days"
  (awhile-now-ival "P2Y/2042-01-01T00Z" :u"Dhms" :S 0) => "731 days"

  (awhile-now-ival "2042-01-01T00Z/P1D")               => "1 day from now"
  (awhile-now-ival "P1D/2042-01-01T00Z")               => "1 day ago"
  (awhile-now-ival "2042-01-01T00Z/P1D" :S 0)          => "1 day"

  ;;; Different output formats
  ;;;; Display long string
  (awhile-now-ival "2042-01-01T00Z/P3D")             => "3 days from now"
  (awhile-now-ival "P3D/2042-01-01T00Z")             => "3 days ago"
  (awhile-now-ival "2042-01-01T00Z/P3D" :S 0)        => "3 days"
  (awhile-now-ival "2042-01-01T00Z/P3D" :u"hm")      => "72 hours from now"
  (awhile-now-ival "P3D/2042-01-01T00Z" :u"hm")      => "72 hours ago"
  (awhile-now-ival "2042-01-01T00Z/P3D" :u"hm" :S 0) => "72 hours"

  ;;;; Display short string
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'ss)             => "+3D"
  (awhile-now-ival "P3D/2042-01-01T00Z" :d 'ss)             => "-3D"
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'ss :S 0)        => "3D"
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'ss :u"hm")      => "+72h"
  (awhile-now-ival "P3D/2042-01-01T00Z" :d 'ss :u"hm")      => "-72h"
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'ss :u"hm" :S 0) => "72h"

  ;;;; Display list of values
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lv)        => '(+ 0 0 0 3 0 0 0)
  (awhile-now-ival "P3D/2042-01-01T00Z" :d 'lv)        => '(- 0 0 0 3 0 0 0)
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lv :S 0)   => '(nil 0 0 0 3 0 0 0)
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lv :u"hm") => '(+ 0 0 0 0 72 0 0)
  (awhile-now-ival "P3D/2042-01-01T00Z" :d 'lv :u"hm") => '(- 0 0 0 0 72 0 0)
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lv :u"hm" :S 0)
  => '(nil 0 0 0 0 72 0 0)

  ;;;; Display list of keys and values
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lp)
  => '(S + Y 0 M 0 W 0 D 3 h 0 m 0 s 0)
  (awhile-now-ival "P3D/2042-01-01T00Z" :d 'lp)
  => '(S - Y 0 M 0 W 0 D 3 h 0 m 0 s 0)
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lp :S 0)
  => '(S nil Y 0 M 0 W 0 D 3 h 0 m 0 s 0)
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lp :u"hm")
  => '(S + Y 0 M 0 W 0 D 0 h 72 m 0 s 0)
  (awhile-now-ival "P3D/2042-01-01T00Z" :d 'lp :u"hm")
  => '(S - Y 0 M 0 W 0 D 0 h 72 m 0 s 0)
  (awhile-now-ival "2042-01-01T00Z/P3D" :d 'lp :u"hm" :S 0)
  => '(S nil Y 0 M 0 W 0 D 0 h 72 m 0 s 0))


;;;;; Internal
;;;;;; From times to their difference in seconds

(exemplify-ert awhile--secs-float
  ;;;; Local time is used if no timezones are mentioned
  (awhile--secs-float "2042-12-12TZ")                    => 2301955200.0
  (awhile--secs-float "2042-12-12T+00")                  => 2301955200.0
  (awhile--secs-float "2042-12-12T01:00+00")             => 2301958800.0
  (awhile--secs-float "2041-11-04T11:24+00")             => 2267177040.0
  (awhile--secs-float "2041-11-04T11:24:42Z")            => 2267177082.0
  (awhile--secs-float "2041-11-04T11:24:42+00")          => 2267177082.0
  (awhile--secs-float "2041-11-04T11:24:42 UTC")         => 2267177082.0
  (awhile--secs-float "2041-11-04T11:24:42+00:00")       => 2267177082.0
  (awhile--secs-float "Mon, 04 Nov 2041 11:24:42 +0000") => 2267177082.0

  ;;;;; An 8-hour difference is expected here
  (/ (- (awhile--secs-float "2042-12-12T11:24 PST")
        (awhile--secs-float "2042-12-12T11:24 UTC"))
     3600)
  => 8.0
  (/ (- (awhile--secs-float "2042-12-12T11:24-08")
        (awhile--secs-float "2042-12-12T11:24+00"))
     3600)
  => 8.0)

(exemplify-ert awhile--diff-float
  (awhile--diff-float "2042-12-12" "2042-12-12")             => 0.0
  (awhile--diff-float "2042-12-12" "2042-12-11")             => 86400.0
  (awhile--diff-float "2042-12-12" "1970-01-01")             => 2301955200.0
  (awhile--diff-float "2042-12-12" "2042-12-12T01:00")       => -3600.0
  (awhile--diff-float "2042-12-12T01:00" "2042-12-12")       => 3600.0
  (awhile--diff-float "2042-12-12T03-08" "2042-12-12T03+00") => 28800.0)

(exemplify-ert awhile--dist
  (awhile--dist 31687242)           => '(S + Y 1 M 0 W 0 D 1 h 12 m 0 s 42)
  (awhile--dist 31687242 "YMD")     => '(S + Y 1 M 0 W 0 D 2 h 0 m 0 s 0)
  (awhile--dist 31687242 "YMD" 2)   => '(S + Y 1 M 0 W 0 D 2 h 0 m 0 s 0)
  (awhile--dist 31687242 "YMDx" 2)  => '(S + Y 1 M 0 W 0 D 2 h 0 m 0 s 0)
  (awhile--dist 31687242 "MhYDYhY") => '(S + Y 1 M 0 W 0 D 1 h 12 m 0 s 0)
  (awhile--dist -31687242)          => '(S - Y 1 M 0 W 0 D 1 h 12 m 0 s 42)
  (awhile--dist +3600)              => '(S + Y 0 M 0 W 0 D 0 h 1 m 0 s 0)
  (awhile--dist -3600 "m")          => '(S - Y 0 M 0 W 0 D 0 h 0 m 60 s 0)
  (awhile--dist -3600 "s")          => '(S - Y 0 M 0 W 0 D 0 h 0 m 0 s 3600)
  (awhile--dist 0)                  => '(S + Y 0 M 0 W 0 D 0 h 0 m 0 s 0)

  ;;;; (Sanity check)
  (let* ((lp (awhile-now "2041-11-04T11:24:42" :d 'lp :c 4 :n "2042-12-07"))
         (rv (awhile-rev lp))
         (di (-replace-at 1 (car rv) (awhile--dist (cdr rv)))))
    (equal lp di))
  => t

  (let* ((lp (awhile-now "2042-12-07" :d 'lp :c 4 :n "2041-11-04T11:24:42"))
         (rv (awhile-rev lp))
         (di (-replace-at 1 (car rv) (awhile--dist (cdr rv)))))
    (equal lp di))
  => t)

(exemplify-ert awhile--normalize-us
  (awhile--normalize-us "YMD")        => '(Y M D)
  (awhile--normalize-us "DYM")        => '(Y M D)
  (awhile--normalize-us "MhYDYhYMDY") => '(Y M D h)
  (awhile--normalize-us "Foo")        => nil
  (awhile--normalize-us "")           => nil)


;;;;;; From times to their difference in time units — many formats

(exemplify-ert awhile--display-sl
  (awhile--display-sl '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40))
  => "2 hours, 46 minutes, 40 seconds"
  (awhile--display-sl '(S - Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t)
  => "2 hours, 46 minutes, 40 seconds ago"
  (awhile--display-sl '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t)
  => "2 hours, 46 minutes, 40 seconds from now")

(exemplify-ert awhile--display-ss
  (awhile--display-ss '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40))   => "2h46m40s"
  (awhile--display-ss '(S - Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t) => "-2h46m40s"
  (awhile--display-ss '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t) => "+2h46m40s")

(exemplify-ert awhile--display-lv
  (awhile--display-lv '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40))
  => '(nil 0 0 0 0 2 46 40)
  (awhile--display-lv '(S - Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t)
  => '(- 0 0 0 0 2 46 40)
  (awhile--display-lv '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t)
  => '(+ 0 0 0 0 2 46 40))

(exemplify-ert awhile--display-lp
  (awhile--display-lp '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40))
  => '(S nil Y 0 M 0 W 0 D 0 h 2 m 46 s 40)
  (awhile--display-lp '(S - Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t)
  => '(S - Y 0 M 0 W 0 D 0 h 2 m 46 s 40)
  (awhile--display-lp '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40) t)
  => '(S + Y 0 M 0 W 0 D 0 h 2 m 46 s 40))


;;;;;; From units to either other formats or back to seconds
;;;;;;; From units to seconds

(exemplify-ert awhile--sl-to-secs
  (awhile--sl-to-secs "2 hours, 46 minutes, 40 seconds")        => '(nil . 10000)
  (awhile--sl-to-secs "2 hours, 46 minutes, 40 seconds ago")      => '(- . 10000)
  (awhile--sl-to-secs "2 hours, 46 minutes, 40 seconds from now") => '(+ . 10000))

(exemplify-ert awhile--ss-to-secs
  (awhile--ss-to-secs "2h46m40s")  => '(nil . 10000)
  (awhile--ss-to-secs "-2h46m40s")   => '(- . 10000)
  (awhile--ss-to-secs "+2h46m40s")   => '(+ . 10000))

(exemplify-ert awhile--lv-to-secs
  (awhile--lv-to-secs '(nil 0 0 0 0 2 46 40)) => '(nil . 10000)
  (awhile--lv-to-secs '(-   0 0 0 0 2 46 40)) =>   '(- . 10000)
  (awhile--lv-to-secs '(+   0 0 0 0 2 46 40)) =>   '(+ . 10000))

(exemplify-ert awhile--lp-to-secs
  (awhile--lp-to-secs '(S nil Y 0 M 0 W 0 D 0 h 2 m 46 s 40)) => '(nil . 10000)
  (awhile--lp-to-secs '(S -   Y 0 M 0 W 0 D 0 h 2 m 46 s 40)) =>   '(- . 10000)
  (awhile--lp-to-secs '(S +   Y 0 M 0 W 0 D 0 h 2 m 46 s 40)) =>   '(+ . 10000))


;;;;;;; From string units to list of values

(exemplify-ert awhile--sl-to-lv
  (awhile--sl-to-lv "now")                          => '(+ 0 0 0 0 0 0 0)
  (awhile--sl-to-lv "0 seconds")                    => '(nil 0 0 0 0 0 0 0)
  (awhile--sl-to-lv "2 hours, 42 minutes")          => '(nil 0 0 0 0 2 42 0)
  (awhile--sl-to-lv "2 hours, 42 minutes ago")      => '(- 0 0 0 0 2 42 0)
  (awhile--sl-to-lv "2 hours, 42 minutes from now") => '(+ 0 0 0 0 2 42 0))

(exemplify-ert awhile--ss-to-lv
  (awhile--ss-to-lv "+0s")    => '(+ 0 0 0 0 0 0 0)
  (awhile--ss-to-lv "0")      => '(nil 0 0 0 0 0 0 0)
  (awhile--ss-to-lv "2h42m")  => '(nil 0 0 0 0 2 42 0)
  (awhile--ss-to-lv "-2h42m") => '(- 0 0 0 0 2 42 0)
  (awhile--ss-to-lv "+2h42m") => '(+ 0 0 0 0 2 42 0))


;;;;;;; Predicates

(exemplify-ert awhile--sl?
  (awhile--sl? "now")                                    => 0
  (awhile--sl? "1 second")                               => 0
  (awhile--sl? "1 second ago")                           => 0
  (awhile--sl? "1 second from now")                      => 0
  (awhile--sl? "42 hours")                               => 0
  (awhile--sl? "42 hours ago")                           => 0
  (awhile--sl? "42 hours from now")                      => 0
  (awhile--sl? "42 years, 42 days, 42 seconds")          => 0
  (awhile--sl? "42 years, 42 days, 42 seconds ago")      => 0
  (awhile--sl? "42 years, 42 days, 42 seconds from now") => 0
  ;; Should fail:
  (awhile--sl? "nowz")                                   => nil
  (awhile--sl? "42 foos")                                => nil
  (awhile--sl? "42 foos, 42 bars, 42 quuxes")            => nil)

(exemplify-ert awhile--ss?
  (awhile--ss? "0s")         => 0
  (awhile--ss? "+0s")        => 0
  (awhile--ss? "1s")         => 0
  (awhile--ss? "-1s")        => 0
  (awhile--ss? "+1s")        => 0
  (awhile--ss? "42h")        => 0
  (awhile--ss? "-42h")       => 0
  (awhile--ss? "+42h")       => 0
  (awhile--ss? "42h42d42s")  => 0
  (awhile--ss? "-42h42d42s") => 0
  (awhile--ss? "+42h42d42s") => 0
  ;; Should fail:
  (awhile--ss? "42f42b42q")  => nil
  (awhile--ss? "+42f42b42q") => nil)

(exemplify-ert awhile--lv?
  (awhile--lv? '(nil 0 0 0 0  0 0 0)) => t
  (awhile--lv? '(+   0 0 0 0  0 0 0)) => t
  (awhile--lv? '(nil 0 0 0 0  0 0 1)) => t
  (awhile--lv? '(-   0 0 0 0  0 0 1)) => t
  (awhile--lv? '(+   0 0 0 0  0 0 1)) => t
  (awhile--lv? '(nil 0 0 0 0 42 0 0)) => t
  (awhile--lv? '(-   0 0 0 0 42 0 0)) => t
  (awhile--lv? '(+   0 0 0 0 42 0 0)) => t
  (awhile--lv? '(nil 0 0 0 0 42 0 0)) => t
  (awhile--lv? '(-   0 0 0 0 42 0 0)) => t
  (awhile--lv? '(+   0 0 0 0 42 0 0)) => t
  ;; Should fail:
  (awhile--lv? '(+ 0 0 0 0 0 42 0 0)) => nil
  (awhile--lv? '(0   0 0 0 0 42 0 0)) => nil
  (awhile--lv? '(foo 0 0 0 0 42 0 0)) => nil
  (awhile--lv? '(+   0 0 0 0 xy 0 0)) => nil)

(exemplify-ert awhile--lp?
  (awhile--lp? '(S nil Y 0 M 0 W 0 D 0 h  0 m 0 s 0)) => t
  (awhile--lp? '(S +   Y 0 M 0 W 0 D 0 h  0 m 0 s 0)) => t
  (awhile--lp? '(S nil Y 0 M 0 W 0 D 0 h  0 m 0 s 1)) => t
  (awhile--lp? '(S -   Y 0 M 0 W 0 D 0 h  0 m 0 s 1)) => t
  (awhile--lp? '(S +   Y 0 M 0 W 0 D 0 h  0 m 0 s 1)) => t
  (awhile--lp? '(S nil Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => t
  (awhile--lp? '(S -   Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => t
  (awhile--lp? '(S +   Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => t
  (awhile--lp? '(S nil Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => t
  (awhile--lp? '(S -   Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => t
  (awhile--lp? '(S +   Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => t
  ;; Should fail:
  (awhile--lp? '(Z +   Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => nil
  (awhile--lp? '(S +   a 0 M 0 W 0 D 0 h 42 m 0 s 0)) => nil
  (awhile--lp? '(S 0   Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => nil
  (awhile--lp? '(S foo Y 0 M 0 W 0 D 0 h 42 m 0 s 0)) => nil
  (awhile--lp? '(S +   Y 0 M 0 W 0 D 0 h xy m 0 s 0)) => nil)


;;;;;; From ISO 8601 durations and intervals

(exemplify-ert awhile--duration-to-interval
  (awhile--duration-to-interval 0 "PT1H1M1S")
  => "1970-01-01T00:00:00+0000/PT1H1M1S"

  (awhile--duration-to-interval 0 "PT1H1M1S" 'before)
  => "PT1H1M1S/1970-01-01T00:00:00+0000"

  (awhile--duration-to-interval 86400 "PT1H1M1S")
  => "1970-01-02T00:00:00+0000/PT1H1M1S"

  (awhile--duration-to-interval 86400 "PT1H1M1S" 'before)
  => "PT1H1M1S/1970-01-02T00:00:00+0000")


;;;; Wrapping up

;; Local Variables:
;; coding:                        utf-8
;; mode:                          emacs-lisp
;; indent-tabs-mode:              nil
;; sentence-end-double-space:     nil
;; outline-regexp:                ";;;;* "
;; End:

;;; examples.el ends here
