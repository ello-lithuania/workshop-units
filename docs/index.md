# workshop-units

`workshop-units` converts the units found on tools and in repair manuals: torque, pressure, air flow, power, mass and length. It is a small offline command line tool and Python library with no dependencies.

```
$ workshop-units 110 Nm lbf.ft
81.1318 lbf.ft
```

## Install

You need Python 3.9 or newer.

```
git clone https://github.com/ello-lithuania/workshop-units
cd workshop-units
pip install .
```

## Where to go next

- [Units in the workshop](guide.md) explains the units that are easy to mix up.
- [Python library](library.md) lists the functions.

The project is free software under the MIT licence. It is maintained by dirbtuvems.lt, a Lithuanian shop for workshop tools. For tonnes and bar in practice, see its guide to [hydraulic presses](https://dirbtuvems.lt/hidraulinis-presas-dirbtuvems/) (in Lithuanian). Report mistakes in the [issue tracker](https://github.com/ello-lithuania/workshop-units/issues).
