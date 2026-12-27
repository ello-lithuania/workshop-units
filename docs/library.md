# Python library

```python
from workshop_units import convert, nearest_fraction, format_fraction, parse_number

print(round(convert(110, "Nm", "lbf.ft"), 2))    # 81.13
print(convert(parse_number("3/8"), "in", "mm"))
fraction, difference = nearest_fraction(13)
print(format_fraction(fraction))                 # 33/64
```

| Function | What it does |
| --- | --- |
| `convert(value, source, target)` | converts between two units of the same quantity |
| `convert_all(value, source)` | returns a dictionary with every other unit |
| `find(unit)` | returns the quantity and the standard name of a unit |
| `parse_number(text)` | reads `12.5`, `12,5`, `3/8` or `1-3/8` |
| `nearest_fraction(mm, denominator=64)` | nearest inch fraction and the difference in mm |
| `format_fraction(f)` | writes a fraction as `1 3/8` |

Unknown units and conversions between different quantities, for example from torque to pressure, raise `ValueError`.

The factors come from the exact definitions: 1 in = 25.4 mm, 1 lb = 0.45359237 kg and standard gravity 9.80665 m/s2.
