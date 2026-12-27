# workshop-units

Workshop unit conversions: torque, pressure, air flow, power, mass and length. No dependencies.

```haxe
import workshopunits.WorkshopUnits;

var torque = WorkshopUnits.convert(80, "ft-lb", "Nm"); // about 108.47
var inches = WorkshopUnits.nearestFraction(13); // 13 mm in steps of 1/64 inch
trace(inches.text, inches.differenceMm); // 33/64 and about 0.097
```

Inputs that make no sense throw a `haxe.Exception` instead of giving a wrong number.

Source: https://github.com/ello-lithuania/workshop-units

Made by [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian shop for workshop tools, including [mechanic's tools](https://dirbtuvems.lt/produkto-kategorija/mechaniko-irankiai/) (in Lithuanian). MIT licence.
