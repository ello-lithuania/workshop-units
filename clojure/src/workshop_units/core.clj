(ns workshop-units.core
  "Unit conversions used in a workshop."
  (:require [clojure.string :as str]))

(def ^:private inch 0.0254)
(def ^:private foot (* 12 inch))
(def ^:private lb 0.45359237)
(def ^:private g 9.80665)
(def ^:private lbf (* lb g))

(def units
  "Factor of every unit to the base unit of its quantity. Exact by definition where possible."
  {"torque"   {"Nm" 1.0, "kgf.m" g, "kgf.cm" (/ g 100), "lbf.ft" (* lbf foot), "lbf.in" (* lbf inch)}
   "pressure" {"Pa" 1.0, "kPa" 1e3, "MPa" 1e6, "bar" 1e5, "psi" (/ lbf (* inch inch)),
               "atm" 101325.0, "at" (* g 1e4)}
   "flow"     {"l/min" 1.0, "l/s" 60.0, "m3/h" (/ 1000.0 60), "cfm" (* foot foot foot 1000)}
   "power"    {"W" 1.0, "kW" 1e3, "PS" (* 75 g), "hp" (* 550 lbf foot)}
   "mass"     {"kg" 1.0, "g" 1e-3, "t" 1e3, "lb" lb, "oz" (/ lb 16), "short-ton" (* 2000 lb)}
   "length"   {"mm" 1e-3, "cm" 1e-2, "m" 1.0, "in" inch, "ft" foot}})

(def ^:private aliases
  {"n.m" "Nm", "n-m" "Nm", "kgm" "kgf.m", "kgcm" "kgf.cm", "kg.m" "kgf.m", "kg.cm" "kgf.cm"
   "ftlb" "lbf.ft", "ft-lb" "lbf.ft", "ft.lb" "lbf.ft", "lb-ft" "lbf.ft", "lb.ft" "lbf.ft", "lbft" "lbf.ft"
   "inlb" "lbf.in", "in-lb" "lbf.in", "in.lb" "lbf.in", "lb-in" "lbf.in"
   "lpm" "l/min", "lps" "l/s", "m3h" "m3/h", "ft3/min" "cfm", "inch" "in", "\"" "in", "lbs" "lb"})

(defn find-unit
  "[quantity unit] for a unit written in any common way."
  [unit]
  (let [wanted (get aliases (str/lower-case unit) unit)
        all (for [[quantity table] units, u (keys table)] [quantity u])
        exact (filter #(= wanted (second %)) all)
        loose (filter #(.equalsIgnoreCase ^String wanted (second %)) all)]
    (cond
      (seq exact) (first exact)
      (= 1 (count loose)) (first loose)
      :else (throw (ex-info (str "unknown unit: " unit) {:unit unit})))))

(defn convert
  "Convert a value between two units of the same quantity."
  [value from to]
  (let [[q1 u1] (find-unit from)
        [q2 u2] (find-unit to)]
    (when (not= q1 q2)
      (throw (ex-info (str "cannot convert " q1 " to " q2) {:from from :to to})))
    (/ (* value (get-in units [q1 u1])) (get-in units [q2 u2]))))

(defn convert-all
  "A map with the value in every other unit of the same quantity."
  [value from]
  (let [[quantity unit] (find-unit from)]
    (into {} (for [u (keys (units quantity)) :when (not= u unit)]
               [u (convert value unit u)]))))

(defn parse-number
  "Read 12.5, 12,5, 3/8, 1-3/8 or \"1 3/8\" as a double."
  [text]
  (let [t (str/replace (str/trim text) "," ".")
        [_ sign whole n d] (re-matches #"([+-]?)(?:(\d+)[ -])?(\d+)/(\d+)" t)
        value (cond
                (and d (not (zero? (parse-double d))))
                (+ (if whole (parse-double whole) 0.0) (/ (parse-double n) (parse-double d)))

                (re-matches #"[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?" t)
                (parse-double t))]
    (when-not value
      (throw (ex-info (str "not a number: " text) {:text text})))
    (if (= "-" sign) (- value) value)))

(defn nearest-fraction
  "Nearest inch fraction to a length in mm.
  :inches is an exact ratio or integer, :difference-mm how far off it is."
  ([mm] (nearest-fraction mm 64))
  ([mm denominator]
   (when-not (and (integer? denominator) (pos? denominator))
     (throw (ex-info "denominator must be a whole number of at least 1" {:denominator denominator})))
   (let [f (/ (long (Math/rint (* (/ mm 25.4) denominator))) denominator)]
     {:inches f :difference-mm (- (* (double f) 25.4) mm)})))

(defn format-fraction
  "33/64, 1 1/2 or 2."
  [f]
  (let [size (abs f)
        whole (quot size 1)
        part (- size whole)]
    (str (when (neg? f) "-")
         (cond
           (zero? part) whole
           (zero? whole) part
           :else (str whole " " part)))))
