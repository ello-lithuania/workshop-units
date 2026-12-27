/// Workshop unit conversions: torque, pressure, air flow, power, mass and length.
module workshop_units;

import std.exception : enforce;
import std.math : isFinite;

private enum double inch = 0.0254;
private enum double lb = 0.45359237;
private enum double g = 9.80665;
private enum double lbf = lb * g;

/// A unit and its size in the base unit of its kind.
struct Unit
{
    string kind;
    string name;
    double factor;
}

/// All known units.
immutable Unit[] units = [
    Unit("torque", "Nm", 1), Unit("torque", "kgf.m", g), Unit("torque", "kgf.cm", g / 100),
    Unit("torque", "lbf.ft", lbf * 12 * inch), Unit("torque", "lbf.in", lbf * inch),
    Unit("pressure", "Pa", 1), Unit("pressure", "kPa", 1e3), Unit("pressure", "MPa", 1e6),
    Unit("pressure", "bar", 1e5), Unit("pressure", "psi", lbf / (inch * inch)),
    Unit("pressure", "atm", 101_325), Unit("pressure", "at", g * 1e4),
    Unit("flow", "l/min", 1), Unit("flow", "l/s", 60), Unit("flow", "m3/h", 1000.0 / 60),
    Unit("flow", "cfm", (12 * inch) * (12 * inch) * (12 * inch) * 1000),
    Unit("power", "W", 1), Unit("power", "kW", 1e3), Unit("power", "PS", 75 * g),
    Unit("power", "hp", 550 * lbf * 12 * inch),
    Unit("mass", "kg", 1), Unit("mass", "g", 1e-3), Unit("mass", "t", 1e3), Unit("mass", "lb", lb),
    Unit("mass", "oz", lb / 16), Unit("mass", "short-ton", 2000 * lb),
    Unit("length", "mm", 1e-3), Unit("length", "cm", 1e-2), Unit("length", "m", 1),
    Unit("length", "in", inch), Unit("length", "ft", 12 * inch),
];

private immutable string[2][] aliases = [
    ["n.m", "Nm"], ["n-m", "Nm"], ["kgm", "kgf.m"], ["kg.m", "kgf.m"], ["kgcm", "kgf.cm"],
    ["kg.cm", "kgf.cm"], ["ftlb", "lbf.ft"], ["ft-lb", "lbf.ft"], ["ft.lb", "lbf.ft"],
    ["lb-ft", "lbf.ft"], ["lb.ft", "lbf.ft"], ["lbft", "lbf.ft"], ["inlb", "lbf.in"],
    ["in-lb", "lbf.in"], ["in.lb", "lbf.in"], ["lb-in", "lbf.in"], ["lpm", "l/min"], ["lps", "l/s"],
    ["m3h", "m3/h"], ["ft3/min", "cfm"], ["inch", "in"], [`"`, "in"], ["lbs", "lb"],
];

/// Finds a unit by name or a common spelling, such as `ft-lb`; case matters only when it is ambiguous.
Unit find(string name) @safe
{
    import std.string : strip, toLower;

    string wanted = name.strip;
    foreach (a; aliases)
        if (a[0] == wanted.toLower)
        {
            wanted = a[1];
            break;
        }
    Unit[] matches;
    foreach (u; units)
    {
        if (u.name == wanted)
            return u;
        if (u.name.toLower == wanted.toLower)
            matches ~= u;
    }
    enforce(matches.length == 1, "unknown unit: " ~ name);
    return matches[0];
}

/// Converts a value between two units of the same kind.
double convert(double value, string from, string to) @safe
{
    enforce(isFinite(value), "the value must be a finite number");
    immutable a = find(from), b = find(to);
    enforce(a.kind == b.kind, "cannot convert " ~ a.kind ~ " to " ~ b.kind);
    return value * a.factor / b.factor;
}

/// A fraction of an inch in lowest terms.
struct Fraction
{
    long numerator;
    long denominator;

    /// `33/64`, `1 1/2` or `1`.
    string toString() const @safe
    {
        import std.format : format;

        immutable whole = numerator / denominator, rest = numerator % denominator;
        if (rest == 0)
            return format!"%d"(whole);
        return whole == 0 ? format!"%d/%d"(rest, denominator) : format!"%d %d/%d"(whole, rest, denominator);
    }
}

/// Nearest inch size to a length in millimetres, and how much larger it is, in millimetres.
struct Nearest
{
    Fraction fraction;
    double differenceMm;
}

/// ditto
Nearest nearestFraction(double mm, int denominator = 64) @safe
{
    import std.math : rint;
    import std.numeric : gcd;

    enforce(isFinite(mm) && mm >= 0 && mm < 1e9, "the length must be zero or more");
    enforce(denominator >= 1, "the denominator must be at least 1");
    immutable n = cast(long) rint(mm / 25.4 * denominator);
    immutable d = gcd(n, cast(long) denominator);
    return Nearest(Fraction(n / d, denominator / d), n * 25.4 / denominator - mm);
}

unittest
{
    import std.exception : assertThrown;
    import std.math : isClose;

    static bool near(double a, double b) { return isClose(a, b, 1e-8); }

    assert(near(convert(1, "lbf.ft", "Nm"), 1.3558179483));
    assert(near(convert(1, "kgf.m", "Nm"), 9.80665));
    assert(near(convert(1, "lbf.in", "Nm"), 0.112984829));
    assert(near(convert(1, "bar", "psi"), 14.503773773));
    assert(near(convert(1, "atm", "kPa"), 101.325));
    assert(near(convert(1, "MPa", "bar"), 10));
    assert(near(convert(1, "cfm", "l/min"), 28.316846592));
    assert(near(convert(1, "m3/h", "l/min"), 16.6666666667));
    assert(near(convert(1, "PS", "W"), 735.49875));
    assert(near(convert(1, "hp", "W"), 745.69987158));
    assert(near(convert(1, "in", "mm"), 25.4));
    assert(near(convert(3, "t", "short-ton"), 3.3069339328));
    foreach (a; units)
        foreach (b; units)
            if (a.kind == b.kind)
                assert(near(convert(convert(7, a.name, b.name), b.name, a.name), 7));

    assert(find("ft-lb").name == "lbf.ft");
    assert(find("NM").name == "Nm");
    assert(find("BAR").name == "bar");
    assert(find("mpa").name == "MPa");
    assertThrown(find("parsec"));
    assertThrown(convert(1, "Nm", "bar"));
    assertThrown(convert(double.nan, "Nm", "Nm"));

    auto n = nearestFraction(13);
    assert(n.fraction.toString == "33/64");
    assert(isClose(n.differenceMm, 0.096875, 1e-6));
    assert(nearestFraction(38.1).fraction.toString == "1 1/2");
    assert(nearestFraction(25.4).fraction.toString == "1");
    assertThrown(nearestFraction(-1));
}
