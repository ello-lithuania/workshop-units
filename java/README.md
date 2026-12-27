# workshop-units for Java

Torque, pressure, air flow, power, mass and length conversions for a workshop, and the nearest fractional inch size. No dependencies. Java 11 or newer.

```xml
<dependency>
  <groupId>io.github.ello-lithuania</groupId>
  <artifactId>workshop-units</artifactId>
  <version>1.0.0</version>
</dependency>
```

```java
import lt.dirbtuvems.workshopunits.WorkshopUnits;

WorkshopUnits.convert(80, "lbf.ft", "Nm"); // about 108.47
WorkshopUnits.nearestFraction(13, 64);     // 33/64
```

Impossible values throw an `IllegalArgumentException`. Run the tests with `mvn verify`.

Made by [dirbtuvems.lt](https://dirbtuvems.lt/). MIT licence.
