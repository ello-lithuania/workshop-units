//! Command line version of the `workshop-units` library.

use workshop_units::{convert, find, nearest_fraction, Unit, UNITS};

const NAME: &str = "workshop-units";
const HELP: &str = r#"Convert torque, pressure, air flow, power, mass and length for workshop use.

usage: workshop-units VALUE FROM [TO]
       workshop-units --fraction MM [--denominator N]
       workshop-units --list

  VALUE             number, decimal or fraction (12,5 or 1-3/8)
  FROM, TO          units; all units are shown when TO is left out
  --fraction MM     nearest inch fraction to a size in mm
  --denominator N   finest fraction for --fraction (default 64)
  --list            show the known units

example: workshop-units 110 Nm lbf.ft
"#;

/// Command line split into plain values and `--name value` options.
struct Args {
    plain: Vec<String>,
    named: Vec<(String, String)>,
    flags: Vec<String>,
}

fn fail(message: &str) -> ! {
    eprintln!("{NAME}: error: {message}\nRun {NAME} --help for the options.");
    std::process::exit(2)
}

fn number(text: &str) -> f64 {
    match text.replace(',', ".").parse::<f64>() {
        Ok(v) if v.is_finite() => v,
        _ => fail(&format!("not a number: {text}")),
    }
}

impl Args {
    fn read(with_value: &[&str], switches: &[&str]) -> Self {
        let mut out = Args { plain: vec![], named: vec![], flags: vec![] };
        let mut items = std::env::args().skip(1);
        while let Some(item) = items.next() {
            let (key, inline) = match item.split_once('=') {
                Some((k, v)) if k.starts_with("--") => (k.to_string(), Some(v.to_string())),
                _ => (item.clone(), None),
            };
            match key.as_str() {
                "--help" | "-h" => {
                    print!("{HELP}");
                    std::process::exit(0)
                }
                "--version" => {
                    println!("{}", env!("CARGO_PKG_VERSION"));
                    std::process::exit(0)
                }
                k if with_value.contains(&k) => match inline.or_else(|| items.next()) {
                    Some(v) => out.named.push((key, v)),
                    None => fail(&format!("{k} needs a value")),
                },
                k if switches.contains(&k) && inline.is_none() => out.flags.push(key),
                k if k.starts_with("--") => fail(&format!("unknown option: {k}")),
                _ => out.plain.push(item),
            }
        }
        out
    }

    fn text(&self, name: &str) -> Option<&str> {
        self.named.iter().rev().find(|(k, _)| k == name).map(|(_, v)| v.as_str())
    }
}

fn main() {
    if let Err(e) = run() {
        fail(&e.to_string())
    }
}

/// Reads `12.5`, `12,5`, `3/8`, `1-3/8` or `1 3/8`.
fn value_of(text: &str) -> f64 {
    let Some((left, right)) = text.trim().split_once('/') else { return number(text) };
    let (sign, left) = match left.strip_prefix('-') {
        Some(rest) => (-1.0, rest),
        None => (1.0, left),
    };
    let (whole, top) = left.split_once(['-', ' ']).unwrap_or(("0", left));
    match (whole.parse::<u32>(), top.trim().parse::<u32>(), right.parse::<u32>()) {
        (Ok(whole), Ok(top), Ok(bottom)) if bottom > 0 => {
            sign * (f64::from(whole) + f64::from(top) / f64::from(bottom))
        }
        _ => fail(&format!("not a number: {text}")),
    }
}

/// Six significant digits without trailing zeros.
fn short(value: f64) -> String {
    let scientific = format!("{value:.5e}");
    let (digits, power) = scientific.split_once('e').unwrap_or((&scientific, "0"));
    let power: i32 = power.parse().unwrap_or(0);
    let trim = |s: &str| {
        if s.contains('.') {
            s.trim_end_matches('0').trim_end_matches('.').to_string()
        } else {
            s.to_string()
        }
    };
    if (-4..6).contains(&power) {
        trim(&format!("{value:.*}", (5 - power) as usize))
    } else {
        let sign = if power < 0 { '-' } else { '+' };
        format!("{}e{sign}{:02}", trim(digits), power.abs())
    }
}

fn run() -> Result<(), Box<dyn std::error::Error>> {
    let a = Args::read(&["--fraction", "--denominator"], &["--list"]);
    if !a.flags.is_empty() {
        let mut last = None;
        for u in UNITS {
            if last == Some(u.kind) {
                print!(", {}", u.name);
            } else {
                if last.is_some() {
                    println!();
                }
                print!("{:9} {}", format!("{:?}", u.kind).to_lowercase(), u.name);
            }
            last = Some(u.kind);
        }
        println!();
        return Ok(());
    }
    if let Some(mm) = a.text("--fraction") {
        let steps = a.text("--denominator").unwrap_or("64");
        let Ok(steps) = steps.parse() else { fail(&format!("not a whole number: {steps}")) };
        let (inch, difference) = nearest_fraction(value_of(mm), steps)?;
        println!("{inch} in ({difference:+.3} mm)");
        return Ok(());
    }
    let (value, from, to) = match a.plain.as_slice() {
        [value, from] => (value_of(value), find(from)?, None),
        [value, from, to] => (value_of(value), find(from)?, Some(find(to)?)),
        _ => fail("give a number and a unit, for example: 110 Nm lbf.ft"),
    };
    let wanted: Vec<Unit> = match to {
        Some(unit) => vec![unit],
        None => UNITS.into_iter().filter(|u| u.kind == from.kind && u.name != from.name).collect(),
    };
    for unit in wanted {
        println!("{} {}", short(convert(value, from.name, unit.name)?), unit.name);
    }
    Ok(())
}
