import workshopunits.WorkshopUnits;

class Test {
	static var failures = 0;

	static function ok(condition:Bool, what:String):Void {
		if (!condition) {
			failures++;
			Sys.println("FAIL " + what);
		}
	}

	static function near(a:Null<Float>, b:Float, what:String):Void {
		ok(a != null && Math.abs(a - b) <= 1e-8 * Math.max(Math.abs(b), 1), what + ": got " + a);
	}

	static function refused(f:() -> Void, what:String):Void {
		var thrown = false;
		try
			f()
		catch (e:haxe.Exception)
			thrown = true;
		ok(thrown, "accepted " + what);
	}

	static function known(from:String, to:String, expected:Float):Void
		near(WorkshopUnits.convert(1, from, to), expected, from + " to " + to);

	static function main() {
		known("lbf.ft", "Nm", 1.3558179483);
		known("kgf.m", "Nm", 9.80665);
		known("lbf.in", "Nm", 0.112984829);
		known("bar", "psi", 14.503773773);
		known("atm", "kPa", 101.325);
		known("MPa", "bar", 10);
		known("cfm", "l/min", 28.316846592);
		known("m3/h", "l/min", 16.6666666667);
		known("hp", "W", 745.69987158);
		known("PS", "W", 735.49875);
		known("ft", "mm", 304.8);
		ok(WorkshopUnits.find("ft-lb").name == "lbf.ft", "ft-lb");
		ok(WorkshopUnits.find(" KPA ").name == "kPa", "KPA");
		ok(WorkshopUnits.find("\"").name == "in", "inch mark");
		refused(() -> WorkshopUnits.find("furlong"), "furlong");
		refused(() -> WorkshopUnits.convert(1, "Nm", "bar"), "Nm to bar");
		refused(() -> WorkshopUnits.convert(Math.NaN, "Nm", "Nm"), "NaN");
		var names = [for (u in WorkshopUnits.all()) u.name.toLowerCase()];
		for (n in names)
			ok(names.indexOf(n) == names.lastIndexOf(n), "names clash: " + n);
		function text(mm:Float, d:Int, expected:String):Void {
			var got = WorkshopUnits.nearestFraction(mm, d).text;
			ok(got == expected, mm + " mm: got " + got);
		}
		text(13, 64, "33/64");
		text(38.1, 64, "1 1/2");
		text(25.4, 64, "1");
		text(0, 64, "0");
		text(10, 16, "3/8");
		near(WorkshopUnits.nearestFraction(13).differenceMm, 0.096875, "difference");
		refused(() -> WorkshopUnits.nearestFraction(-1), "negative length");
		refused(() -> WorkshopUnits.nearestFraction(1, 0), "denominator 0");
		refused(() -> WorkshopUnits.nearestFraction(Math.NaN), "NaN length");
		Sys.println(failures == 0 ? "ok" : failures + " failed");
		Sys.exit(failures == 0 ? 0 : 1);
	}
}
