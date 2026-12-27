# workshop-units

Workshop unit conversions: torque, pressure, air flow, power, mass and length. No dependencies.

```rust
use workshop_units::{convert, nearest_fraction};

let torque = convert(80.0, "ft-lb", "Nm")?;
assert_eq!(format!("{torque:.2}"), "108.47");
let (inches, _) = nearest_fraction(13.0, 64)?;
assert_eq!(inches.to_string(), "33/64");
# Ok::<(), workshop_units::Error>(())
```

Inputs that make no sense are returned as an `Error` instead of a wrong number.

Made by [dirbtuvems.lt](https://dirbtuvems.lt/), a Lithuanian shop for workshop tools. MIT licence.
