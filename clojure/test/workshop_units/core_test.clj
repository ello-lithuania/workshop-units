(ns workshop-units.core-test
  (:require [clojure.test :refer [deftest is]]
            [workshop-units.core :as u]))

(defn- near? [a b] (< (abs (- a b)) 1e-8))

(deftest known-values
  (doseq [[v a b want] [[1 "lbf.ft" "Nm" 1.3558179483] [1 "kgf.m" "Nm" 9.80665] [1 "lbf.in" "Nm" 0.112984829]
                        [1 "bar" "psi" 14.503773773] [1 "atm" "kPa" 101.325] [1 "MPa" "bar" 10]
                        [1 "cfm" "l/min" 28.316846592] [1 "m3/h" "l/min" 16.6666666667]
                        [1 "PS" "W" 735.49875] [1 "hp" "W" 745.69987158] [1 "lb" "kg" 0.45359237]
                        [1 "in" "mm" 25.4] [3 "t" "short-ton" 3.3069339328]]]
    (is (near? 1 (/ (u/convert v a b) want)) (str a " " b))))

(deftest round-trip
  (doseq [[_ table] u/units, a (keys table), b (keys table)]
    (is (near? 7 (u/convert (u/convert 7 a b) b a)))))

(deftest names
  (is (= ["torque" "lbf.ft"] (u/find-unit "ft-lb")))
  (is (= ["torque" "Nm"] (u/find-unit "NM")))
  (is (= ["pressure" "MPa"] (u/find-unit "mpa")))
  (is (= #{"Pa" "kPa" "MPa" "psi" "atm" "at"} (set (keys (u/convert-all 8 "bar")))))
  (is (thrown? clojure.lang.ExceptionInfo (u/find-unit "parsec")))
  (is (thrown? clojure.lang.ExceptionInfo (u/convert 1 "Nm" "bar"))))

(deftest numbers
  (doseq [[text want] {"12,5" 12.5, "3/8" 0.375, "1-3/8" 1.375, "1 3/8" 1.375, "-2" -2, "1e3" 1000,
                       "1e-3" 0.001, "-1-1/2" -1.5, ".5" 0.5}]
    (is (near? want (u/parse-number text)) text))
  (doseq [bad ["" "abc" "1/0" "nan" "inf" "1--2" "1.5/2" "1-2" "5d"]]
    (is (thrown? clojure.lang.ExceptionInfo (u/parse-number bad)) bad)))

(deftest fractions
  (let [{:keys [inches difference-mm]} (u/nearest-fraction 13)]
    (is (= 33/64 inches))
    (is (= "33/64" (u/format-fraction inches)))
    (is (near? 0.096875 difference-mm)))
  (is (= "1 1/2" (u/format-fraction (:inches (u/nearest-fraction 38.1)))))
  (is (= "-1 1/2" (u/format-fraction -3/2)))
  (is (= "1" (u/format-fraction (:inches (u/nearest-fraction 25.4)))))
  (is (= "0" (u/format-fraction (:inches (u/nearest-fraction 0.1)))))
  (is (thrown? clojure.lang.ExceptionInfo (u/nearest-fraction 1 0))))
