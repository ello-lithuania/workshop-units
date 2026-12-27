# workshop-units for C

Convert between the units met in a workshop. Useful for showing a torque, pressure or load sensor in the units printed on the tool, and for callipers that show inch fractions.

One header and one source file, C99, no memory allocation and no dependencies besides `math.h`.

## Install

```sh
idf.py add-dependency "ello-lithuania/workshop-units^1.0.0"
```

Outside ESP-IDF, add `workshop_units.c` and `include/workshop_units.h` to your project, or use the CMake file.

## Example

```c
#include <stdio.h>
#include "workshop_units.h"

double psi;
long whole;
int num, den;

if (wu_convert(8, "bar", "psi", &psi) == WU_OK) {
    printf("8 bar = %.1f psi\n", psi);
}
wu_inch_fraction(34.925, 64, &whole, &num, &den);
printf("34.925 mm = %ld %d/%d in\n", whole, num, den);
```

A complete ESP-IDF project is in `examples/basic`. All functions are described in [the header](include/workshop_units.h).

## Licence

Made by [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian shop for workshop tools, including [mechanic's tools](https://dirbtuvems.lt/produkto-kategorija/mechaniko-irankiai/) (in Lithuanian). MIT licence.
