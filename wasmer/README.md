# workshop-units

A small offline command line converter for the units found on tools and in repair manuals: torque, pressure, air flow, power, mass and length.

```
$ workshop-units 110 Nm lbf.ft
81.1318 lbf.ft
$ workshop-units 3/8 in mm
9.525 mm
$ workshop-units --fraction 13
33/64 in (+0.097 mm)
```

- Leave out the second unit to see all units of the same quantity: `workshop-units 8 bar`.
- Numbers may be written as `12.5`, `12,5`, `3/8` or `1-3/8`.
- Common spellings such as `ft-lb`, `in-lb`, `kgm` or `lpm` are understood. `--list` shows every unit.
- `PS` is metric horsepower, `hp` is mechanical horsepower, `t` is the metric tonne, `at` is the technical atmosphere.
- `--fraction` finds the nearest inch size to a metric one and shows the difference. It is a size comparison only: a spanner that is nearly right can still round off a bolt.
- `--json` for scripts.

## Run

```
wasmer run ello-lithuania/workshop-units -- 110 Nm lbf.ft
```

The tool is a few plain Python files that run on the `python/python` package. It needs no network and reads no files.

Source: https://github.com/ello-lithuania/workshop-units

Made for [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian shop for workshops and tools.
