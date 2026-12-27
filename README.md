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

## Install

From source: `pip install .` (Python 3.9 or newer, no dependencies). A snap recipe is in `snap/`.

## R package

```r
install.packages("workshopunits", repos = c("https://ello-lithuania.r-universe.dev", "https://cloud.r-project.org"))
library(workshopunits)
convert_unit(110, "Nm", "lbf.ft")   # 81.13
convert_unit(8, "bar", "psi")       # 116.03
nearest_inch(c(13, 38.1))           # "33/64" "1 1/2"
```

## D library

The same calculations for D programs: `dub add workshop-units`.

```d
import workshop_units;
import std.stdio;

void main()
{
    writefln("%.2f Nm", convert(80, "ft-lb", "Nm"));
    writeln(nearestFraction(13).fraction); // 33/64
}
```

## Rust library

The same calculations for Rust programs are in [`rust/`](rust/).

## Java library

The same calculations for Java programs are in [`java/`](java/).

## Windows program

`choco install workshop-units` once the package is approved, or the zip from the [releases](https://github.com/ello-lithuania/workshop-units/releases). The source is in [`chocolatey/`](chocolatey/).

Made by [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian shop for workshop tools. MIT licence.
