# workshop-units for GNU Octave

Convert torque, pressure, air flow, power, mass and length between the metric and imperial units printed on tools, and find the nearest inch fraction for a size in millimetres.

```octave
pkg install https://github.com/ello-lithuania/workshop-units/raw/main/octave/dist/workshop-units-1.0.0.tar.gz
pkg load workshop-units

convert_unit (110, "Nm", "lbf.ft")   # 81.132
convert_unit (8, "bar", "psi")       # 116.03
nearest_inch ([13 38.1])             # 33/64 and 1 1/2
```

`help convert_unit` and the other function names explain the arguments. Vectors work wherever they make sense.

Works with Octave 7.1 and newer. Tests: `cd octave; run_tests` (installs the packaged file first).

Made for [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian workshop equipment and tool shop.
