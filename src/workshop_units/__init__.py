"""Unit conversions used in a workshop."""

import re
from fractions import Fraction

__version__ = "1.0.0"

INCH = 0.0254
LB = 0.45359237
G = 9.80665
LBF = LB * G

# Factor to the SI unit of each quantity. Exact by definition where possible.
UNITS = {
    "torque": {"Nm": 1.0, "kgf.m": G, "kgf.cm": G / 100, "lbf.ft": LBF * 12 * INCH, "lbf.in": LBF * INCH},
    "pressure": {"Pa": 1.0, "kPa": 1e3, "MPa": 1e6, "bar": 1e5, "psi": LBF / INCH**2,
                 "atm": 101325.0, "at": G * 1e4},
    "flow": {"l/min": 1.0, "l/s": 60.0, "m3/h": 1000 / 60, "cfm": (12 * INCH) ** 3 * 1000},
    "power": {"W": 1.0, "kW": 1e3, "PS": 75 * G, "hp": 550 * LBF * 12 * INCH},
    "mass": {"kg": 1.0, "g": 1e-3, "t": 1e3, "lb": LB, "oz": LB / 16, "short-ton": 2000 * LB},
    "length": {"mm": 1e-3, "cm": 1e-2, "m": 1.0, "in": INCH, "ft": 12 * INCH},
}
ALIASES = {
    "n.m": "Nm", "n-m": "Nm", "kgm": "kgf.m", "kgcm": "kgf.cm", "kg.m": "kgf.m", "kg.cm": "kgf.cm",
    "ftlb": "lbf.ft", "ft-lb": "lbf.ft", "ft.lb": "lbf.ft", "lb-ft": "lbf.ft", "lb.ft": "lbf.ft",
    "lbft": "lbf.ft", "inlb": "lbf.in", "in-lb": "lbf.in", "in.lb": "lbf.in", "lb-in": "lbf.in",
    "lpm": "l/min", "lps": "l/s", "m3h": "m3/h", "ft3/min": "cfm", "inch": "in", '"': "in", "lbs": "lb",
}


_NUMBER = re.compile(
    r"(?P<sign>[+-]?)(?:(?:(?P<whole>\d+)[ -])?(?P<num>\d+)/(?P<den>\d+)|(?P<dec>(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?))",
    re.IGNORECASE | re.ASCII,
)


def parse_number(text):
    """Read 12.5, 12,5, 3/8, 1-3/8 or "1 3/8" as a float."""
    m = _NUMBER.fullmatch(text.strip().replace(",", "."))
    if not m or (m["den"] and int(m["den"]) == 0):
        raise ValueError(f"not a number: {text}")
    value = float(m["dec"]) if m["dec"] else int(m["whole"] or 0) + int(m["num"]) / int(m["den"])
    return -value if m["sign"] == "-" else value


def find(unit):
    """Return (quantity, unit name) for a unit written in any common way."""
    key = ALIASES.get(unit.lower(), unit)
    for quantity, units in UNITS.items():
        if key in units:
            return quantity, key
    hits = [(q, u) for q, units in UNITS.items() for u in units if u.lower() == key.lower()]
    if len(hits) == 1:
        return hits[0]
    raise ValueError(f"unknown unit: {unit}")


def convert(value, source, target):
    q1, u1 = find(source)
    q2, u2 = find(target)
    if q1 != q2:
        raise ValueError(f"cannot convert {q1} to {q2}")
    return value * UNITS[q1][u1] / UNITS[q2][u2]


def convert_all(value, source):
    quantity, unit = find(source)
    return {u: convert(value, unit, u) for u in UNITS[quantity] if u != unit}


def nearest_fraction(mm, denominator=64):
    """Nearest inch fraction to a length in mm, and the difference in mm."""
    if denominator < 1:
        raise ValueError("denominator must be at least 1")
    f = Fraction(round(mm / 25.4 * denominator), denominator)
    return f, float(f) * 25.4 - mm


def format_fraction(f):
    sign = "-" if f < 0 else ""
    whole, rest = divmod(abs(f.numerator), f.denominator)
    if not rest:
        return f"{sign}{whole}"
    return f"{sign}{whole} {rest}/{f.denominator}" if whole else f"{sign}{rest}/{f.denominator}"
