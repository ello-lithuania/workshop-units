#![doc = include_str!("../README.md")]
#![forbid(unsafe_code)]
#![warn(missing_docs)]

/// Why an input was refused.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Error(String);

impl std::fmt::Display for Error {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_'>) -> std::fmt::Result {
        f.write_str(&self.0)
    }
}

impl std::error::Error for Error {}

fn ensure(ok: bool, message: &str) -> Result<(), Error> {
    if ok {
        Ok(())
    } else {
        Err(Error(message.to_string()))
    }
}

const INCH: f64 = 0.0254;
const LB: f64 = 0.45359237;
const G: f64 = 9.80665;
const LBF: f64 = LB * G;

/// What a unit measures.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[allow(missing_docs)]
pub enum Kind {
    Torque,
    Pressure,
    Flow,
    Power,
    Mass,
    Length,
}

/// A unit and its size in the base unit of its kind.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Unit {
    /// What it measures.
    pub kind: Kind,
    /// Its symbol, such as `lbf.ft`.
    pub name: &'static str,
    /// Its size in the base unit.
    pub factor: f64,
}

const fn unit(kind: Kind, name: &'static str, factor: f64) -> Unit {
    Unit { kind, name, factor }
}

/// All known units.
pub const UNITS: [Unit; 31] = [
    unit(Kind::Torque, "Nm", 1.0),
    unit(Kind::Torque, "kgf.m", G),
    unit(Kind::Torque, "kgf.cm", G / 100.0),
    unit(Kind::Torque, "lbf.ft", LBF * 12.0 * INCH),
    unit(Kind::Torque, "lbf.in", LBF * INCH),
    unit(Kind::Pressure, "Pa", 1.0),
    unit(Kind::Pressure, "kPa", 1e3),
    unit(Kind::Pressure, "MPa", 1e6),
    unit(Kind::Pressure, "bar", 1e5),
    unit(Kind::Pressure, "psi", LBF / (INCH * INCH)),
    unit(Kind::Pressure, "atm", 101_325.0),
    unit(Kind::Pressure, "at", G * 1e4),
    unit(Kind::Flow, "l/min", 1.0),
    unit(Kind::Flow, "l/s", 60.0),
    unit(Kind::Flow, "m3/h", 1000.0 / 60.0),
    unit(Kind::Flow, "cfm", (12.0 * INCH) * (12.0 * INCH) * (12.0 * INCH) * 1000.0),
    unit(Kind::Power, "W", 1.0),
    unit(Kind::Power, "kW", 1e3),
    unit(Kind::Power, "PS", 75.0 * G),
    unit(Kind::Power, "hp", 550.0 * LBF * 12.0 * INCH),
    unit(Kind::Mass, "kg", 1.0),
    unit(Kind::Mass, "g", 1e-3),
    unit(Kind::Mass, "t", 1e3),
    unit(Kind::Mass, "lb", LB),
    unit(Kind::Mass, "oz", LB / 16.0),
    unit(Kind::Mass, "short-ton", 2000.0 * LB),
    unit(Kind::Length, "mm", 1e-3),
    unit(Kind::Length, "cm", 1e-2),
    unit(Kind::Length, "m", 1.0),
    unit(Kind::Length, "in", INCH),
    unit(Kind::Length, "ft", 12.0 * INCH),
];

/// Finds a unit by name or a common spelling, such as `ft-lb`; case does not matter.
pub fn find(name: &str) -> Result<Unit, Error> {
    let lower = name.trim().to_lowercase();
    let wanted = match lower.as_str() {
        "n.m" | "n-m" => "nm",
        "kgm" | "kg.m" => "kgf.m",
        "kgcm" | "kg.cm" => "kgf.cm",
        "ftlb" | "ft-lb" | "ft.lb" | "lb-ft" | "lb.ft" | "lbft" => "lbf.ft",
        "inlb" | "in-lb" | "in.lb" | "lb-in" => "lbf.in",
        "lpm" => "l/min",
        "lps" => "l/s",
        "m3h" => "m3/h",
        "ft3/min" => "cfm",
        "inch" | "\"" => "in",
        "lbs" => "lb",
        other => other,
    };
    UNITS
        .into_iter()
        .find(|u| u.name.to_lowercase() == wanted)
        .ok_or_else(|| Error(format!("unknown unit: {name}")))
}

/// Converts a value between two units of the same kind.
pub fn convert(value: f64, from: &str, to: &str) -> Result<f64, Error> {
    ensure(value.is_finite(), "the value must be a finite number")?;
    let (a, b) = (find(from)?, find(to)?);
    if a.kind != b.kind {
        return Err(Error(format!("cannot convert {:?} to {:?}", a.kind, b.kind)));
    }
    Ok(value * a.factor / b.factor)
}

/// A fraction of an inch in lowest terms; prints as `33/64`, `1 1/2` or `1`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Fraction {
    /// Upper number; larger than the lower one above one inch.
    pub numerator: u64,
    /// Lower number.
    pub denominator: u64,
}

impl std::fmt::Display for Fraction {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        let (whole, rest) = (self.numerator / self.denominator, self.numerator % self.denominator);
        match (whole, rest) {
            (_, 0) => write!(f, "{whole}"),
            (0, _) => write!(f, "{rest}/{}", self.denominator),
            _ => write!(f, "{whole} {rest}/{}", self.denominator),
        }
    }
}

/// Nearest inch size to a length in millimetres, with steps of 1/`denominator`, and how much
/// larger that size is, in millimetres.
pub fn nearest_fraction(mm: f64, denominator: u32) -> Result<(Fraction, f64), Error> {
    ensure(
        mm.is_finite() && (0.0..1e9).contains(&mm),
        "the length must be zero or more",
    )?;
    ensure(denominator >= 1, "the denominator must be at least 1")?;
    let steps = f64::from(denominator);
    let n = (mm / 25.4 * steps).round_ties_even();
    let (numerator, denominator) = (n as u64, u64::from(denominator));
    let d = gcd(numerator, denominator);
    let fraction = Fraction { numerator: numerator / d, denominator: denominator / d };
    Ok((fraction, n * 25.4 / steps - mm))
}

fn gcd(a: u64, b: u64) -> u64 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn known_values() {
        for (from, to, expected) in [
            ("lbf.ft", "Nm", 1.3558179483),
            ("kgf.m", "Nm", 9.80665),
            ("lbf.in", "Nm", 0.112984829),
            ("bar", "psi", 14.503773773),
            ("atm", "kPa", 101.325),
            ("MPa", "bar", 10.0),
            ("cfm", "l/min", 28.316846592),
            ("m3/h", "l/min", 16.6666666667),
            ("hp", "W", 745.69987158),
            ("PS", "W", 735.49875),
            ("ft", "mm", 304.8),
        ] {
            let got = convert(1.0, from, to).unwrap();
            assert!((got - expected).abs() <= 1e-8 * expected, "{from} {to} {got}");
        }
    }

    #[test]
    fn spellings_and_refusals() {
        assert_eq!(find("ft-lb").unwrap().name, "lbf.ft");
        assert_eq!(find(" KPA ").unwrap().name, "kPa");
        assert_eq!(find("\"").unwrap().name, "in");
        assert!(find("furlong").is_err());
        assert!(convert(1.0, "Nm", "bar").is_err());
        assert!(convert(f64::NAN, "Nm", "Nm").is_err());
    }

    #[test]
    fn names_do_not_clash_when_case_is_ignored() {
        for (i, a) in UNITS.iter().enumerate() {
            for b in &UNITS[i + 1..] {
                assert_ne!(a.name.to_lowercase(), b.name.to_lowercase());
            }
        }
    }

    #[test]
    fn fractions() {
        let text = |mm, d| nearest_fraction(mm, d).unwrap().0.to_string();
        assert_eq!(text(13.0, 64), "33/64");
        assert_eq!(text(38.1, 64), "1 1/2");
        assert_eq!(text(25.4, 64), "1");
        assert_eq!(text(0.0, 64), "0");
        assert_eq!(text(10.0, 16), "3/8");
        assert!((nearest_fraction(13.0, 64).unwrap().1 - 0.096875).abs() < 1e-9);
        assert!(nearest_fraction(-1.0, 64).is_err());
        assert!(nearest_fraction(1.0, 0).is_err());
        assert!(nearest_fraction(f64::NAN, 64).is_err());
    }
}
