# workshop-units

Torque, pressure, air flow, power, mass and inch conversions for a workshop. Plain Ruby 2.7 or newer, no dependencies.

```ruby
require "workshop_units"

WorkshopUnits.convert(100, "Nm", "ft-lb").round(2) # => 73.76
WorkshopUnits.parse_number("1-3/8")                # => 1.375
fraction, = WorkshopUnits.nearest_fraction(10)
WorkshopUnits.format_fraction(fraction)            # => "25/64"
```

Add it to a `Gemfile` straight from GitHub:

```ruby
gem "workshop-units", github: "ello-lithuania/workshop-units", glob: "ruby/*.gemspec"
```

Inputs that make no sense raise an `ArgumentError` instead of giving a wrong number.

Made by [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian shop for workshop tools, including [mechanic's tools](https://dirbtuvems.lt/produkto-kategorija/mechaniko-irankiai/) (in Lithuanian). MIT licence.
