# Units in the workshop

Leave out the second unit to see all units of the same kind.

## Torque

```
$ workshop-units 110 Nm
11.2169 kgf.m
1121.69 kgf.cm
81.1318 lbf.ft
973.582 lbf.in
```

Newton metres, kilogram-force metres and pound-force feet all describe torque. 1 kgf.m is 9.80665 Nm, so older manuals in kgf.m give numbers about ten times smaller than the same torque in Nm. Pound-force inches are twelve times smaller than pound-force feet. Check which of the two your wrench shows.

Always take the torque itself from the manual of the vehicle or machine. This tool only converts it.

## Pressure

```
$ workshop-units 8 bar
800000 Pa
800 kPa
0.8 MPa
116.03 psi
7.89539 atm
8.15773 at
```

`at` is the technical atmosphere (1 kgf on a square centimetre) and `atm` is the standard atmosphere (101 325 Pa). They differ by about 3 percent.

## Air flow

```
$ workshop-units 200 l/min
3.33333 l/s
12 m3/h
7.06293 cfm
```

Compressor labels may give the air drawn in or the air delivered. These are different quantities, and no conversion turns one into the other. Compare compressors by the same one.

## Power

```
$ workshop-units 1 PS
735.499 W
0.735499 kW
0.98632 hp
```

`PS` is metric horsepower and `hp` is mechanical horsepower.

## Mass

```
$ workshop-units 2 t
2000 kg
2e+06 g
4409.25 lb
70547.9 oz
2.20462 short-ton
```

`t` is the metric tonne. A `short-ton` is 2000 lb, which is about 9 percent less. That matters when you read the rating of a jack.

## Inch sizes

Fractions can be typed the way they are written on the tool:

```
$ workshop-units 3/8 in mm
9.525 mm
```

```
$ workshop-units 1-3/8 in mm
34.925 mm
```

`--fraction` goes the other way and finds the nearest inch size, to 1/64 in:

```
$ workshop-units --fraction 13
33/64 in (+0.097 mm)
```

The number in brackets is the difference. This is a comparison of sizes only: a spanner that nearly fits can still round off a bolt.

## All units

```
$ workshop-units --list
torque    Nm, kgf.m, kgf.cm, lbf.ft, lbf.in
pressure  Pa, kPa, MPa, bar, psi, atm, at
flow      l/min, l/s, m3/h, cfm
power     W, kW, PS, hp
mass      kg, g, t, lb, oz, short-ton
length    mm, cm, m, in, ft
```

Common spellings such as `ft-lb`, `in-lb`, `kgm` and `lpm` are understood too.
