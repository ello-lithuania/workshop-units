package workshopunits;

/** What a unit measures. **/
enum abstract Kind(String) to String {
	var Torque = "torque";
	var Pressure = "pressure";
	var Flow = "flow";
	var Power = "power";
	var Mass = "mass";
	var Length = "length";
}

/** A unit and its size in the base unit of its kind. **/
typedef Unit = {
	final kind:Kind;
	final name:String;
	final factor:Float;
}

/** An inch size in lowest terms; `text` reads as `33/64`, `1 1/2` or `1`. **/
typedef Fraction = {
	final numerator:Int;
	final denominator:Int;
	final text:String;

	/** How much larger the inch size is than the length it was found for. **/
	final differenceMm:Float;
}

/** Unit conversions for a workshop. Unknown units and wrong values throw a `haxe.Exception`. **/
class WorkshopUnits {
	static inline final INCH = 0.0254;
	static inline final LB = 0.45359237;
	static inline final G = 9.80665;
	static inline final LBF = LB * G;

	static final units:Array<Unit> = [
		{kind: Torque, name: "Nm", factor: 1},
		{kind: Torque, name: "kgf.m", factor: G},
		{kind: Torque, name: "kgf.cm", factor: G / 100},
		{kind: Torque, name: "lbf.ft", factor: LBF * 12 * INCH},
		{kind: Torque, name: "lbf.in", factor: LBF * INCH},
		{kind: Pressure, name: "Pa", factor: 1},
		{kind: Pressure, name: "kPa", factor: 1e3},
		{kind: Pressure, name: "MPa", factor: 1e6},
		{kind: Pressure, name: "bar", factor: 1e5},
		{kind: Pressure, name: "psi", factor: LBF / (INCH * INCH)},
		{kind: Pressure, name: "atm", factor: 101325},
		{kind: Pressure, name: "at", factor: G * 1e4},
		{kind: Flow, name: "l/min", factor: 1},
		{kind: Flow, name: "l/s", factor: 60},
		{kind: Flow, name: "m3/h", factor: 1000 / 60},
		{kind: Flow, name: "cfm", factor: 28.316846592},
		{kind: Power, name: "W", factor: 1},
		{kind: Power, name: "kW", factor: 1e3},
		{kind: Power, name: "PS", factor: 75 * G},
		{kind: Power, name: "hp", factor: 550 * LBF * 12 * INCH},
		{kind: Mass, name: "kg", factor: 1},
		{kind: Mass, name: "g", factor: 1e-3},
		{kind: Mass, name: "t", factor: 1e3},
		{kind: Mass, name: "lb", factor: LB},
		{kind: Mass, name: "oz", factor: LB / 16},
		{kind: Mass, name: "short-ton", factor: 2000 * LB},
		{kind: Length, name: "mm", factor: 1e-3},
		{kind: Length, name: "cm", factor: 1e-2},
		{kind: Length, name: "m", factor: 1},
		{kind: Length, name: "in", factor: INCH},
		{kind: Length, name: "ft", factor: 12 * INCH}
	];

	/** All known units. **/
	public static function all():Array<Unit>
		return units.copy();

	/** Finds a unit by name or a common spelling, such as `ft-lb`; case does not matter. **/
	public static function find(name:String):Unit {
		var lower = StringTools.trim(name).toLowerCase();
		var wanted = switch (lower) {
			case "n.m" | "n-m": "nm";
			case "kgm" | "kg.m": "kgf.m";
			case "kgcm" | "kg.cm": "kgf.cm";
			case "ftlb" | "ft-lb" | "ft.lb" | "lb-ft" | "lb.ft" | "lbft": "lbf.ft";
			case "inlb" | "in-lb" | "in.lb" | "lb-in": "lbf.in";
			case "lpm": "l/min";
			case "lps": "l/s";
			case "m3h": "m3/h";
			case "ft3/min": "cfm";
			case "inch" | "\"": "in";
			case "lbs": "lb";
			default: lower;
		}
		for (u in units)
			if (u.name.toLowerCase() == wanted)
				return u;
		throw new haxe.Exception("unknown unit: " + name);
	}

	/** Converts a value between two units of the same kind. **/
	public static function convert(value:Float, from:String, to:String):Float {
		ensure(Math.isFinite(value), "the value must be a finite number");
		var a = find(from);
		var b = find(to);
		ensure(a.kind == b.kind, "cannot convert " + a.kind + " to " + b.kind);
		return value * a.factor / b.factor;
	}

	/**
		Nearest inch size to a length in millimetres, with steps of 1/`denominator`.
		Lengths up to one kilometre and denominators up to 1024 are accepted.
	**/
	public static function nearestFraction(mm:Float, denominator:Int = 64):Fraction {
		ensure(mm >= 0 && mm <= 1e6, "the length must be from 0 to 1000000 mm");
		ensure(denominator >= 1 && denominator <= 1024, "the denominator must be from 1 to 1024");
		var n = Math.floor(mm / 25.4 * denominator + 0.5);
		var divisor = gcd(n, denominator);
		var numerator = Std.int(n / divisor);
		var lower = Std.int(denominator / divisor);
		var whole = Std.int(numerator / lower);
		var rest = numerator % lower;
		return {
			numerator: numerator,
			denominator: lower,
			text: rest == 0 ? "" + whole : (whole == 0 ? "" : whole + " ") + rest + "/" + lower,
			differenceMm: n * 25.4 / denominator - mm
		};
	}

	static function gcd(a:Int, b:Int):Int
		return b == 0 ? a : gcd(b, a % b);

	static function ensure(ok:Bool, message:String):Void {
		if (!ok)
			throw new haxe.Exception(message);
	}
}
