# workshop-units

Workshop unit conversions: torque, pressure, air flow, power, mass, length and inch fractions. Pure Clojure, no dependencies.

```clojure
;; deps.edn
net.clojars.ellolt/workshop-units {:mvn/version "1.0.0"}
```

```clojure
(require '[workshop-units.core :as units])

(units/convert 80 "ft-lb" "Nm")    ; about 108.47
(units/convert-all 8 "bar")        ; {"psi" 116.03..., "kPa" 800.0, ...}
(units/parse-number "1-3/8")       ; 1.375

(def r (units/nearest-fraction 13)) ; 13 mm in steps of 1/64 inch
(units/format-fraction (:inches r)) ; "33/64"
(:difference-mm r)                  ; about 0.097
```

Inputs that make no sense throw an `ex-info` instead of giving a wrong number.

Source: https://github.com/ello-lithuania/workshop-units

Made by [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian shop for workshop tools, including [mechanic's tools](https://dirbtuvems.lt/produkto-kategorija/mechaniko-irankiai/) (in Lithuanian). MIT licence.
