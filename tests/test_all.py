import contextlib, io, unittest
from workshop_units import convert, find, format_fraction, nearest_fraction, parse_number, UNITS
from workshop_units.cli import main


def run(*args):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        assert main(list(args)) == 0
    return out.getvalue().strip()


class T(unittest.TestCase):
    def test_known_values(self):
        for v, a, b, want in [
            (1, "lbf.ft", "Nm", 1.3558179483), (1, "kgf.m", "Nm", 9.80665), (1, "lbf.in", "Nm", 0.112984829),
            (1, "bar", "psi", 14.503773773), (1, "atm", "kPa", 101.325), (1, "MPa", "bar", 10),
            (1, "cfm", "l/min", 28.316846592), (1, "m3/h", "l/min", 16.6666666667),
            (1, "PS", "W", 735.49875), (1, "hp", "W", 745.69987158), (1, "lb", "kg", 0.45359237),
            (1, "in", "mm", 25.4), (3, "t", "short-ton", 3.3069339328),
        ]:
            self.assertAlmostEqual(convert(v, a, b) / want, 1, places=8, msg=(a, b))

    def test_round_trip(self):
        for units in UNITS.values():
            for a in units:
                for b in units:
                    self.assertAlmostEqual(convert(convert(7, a, b), b, a), 7, places=9)

    def test_names(self):
        self.assertEqual(find("ft-lb"), ("torque", "lbf.ft"))
        self.assertEqual(find("NM"), ("torque", "Nm"))
        self.assertEqual(find("BAR"), ("pressure", "bar"))
        self.assertEqual(find("mpa"), ("pressure", "MPa"))
        with self.assertRaises(ValueError):
            find("parsec")
        with self.assertRaises(ValueError):
            convert(1, "Nm", "bar")

    def test_numbers(self):
        for text, want in [("12,5", 12.5), ("3/8", .375), ("1-3/8", 1.375), ("1 3/8", 1.375), ("-2", -2), ("1e3", 1000), ("1e-3", .001), ("-1-1/2", -1.5), (".5", .5)]:
            self.assertAlmostEqual(parse_number(text), want)
        for bad in ("", "abc", "1/0", "nan", "inf", "1--2", "1.5/2", "1-2"):
            with self.assertRaises(ValueError):
                parse_number(bad)

    def test_fraction(self):
        f, d = nearest_fraction(13)
        self.assertEqual(format_fraction(f), "33/64")
        self.assertAlmostEqual(d, 0.096875)
        self.assertEqual(format_fraction(nearest_fraction(38.1)[0]), "1 1/2")
        self.assertEqual(format_fraction(nearest_fraction(25.4)[0]), "1")

    def test_cli(self):
        self.assertEqual(run("3/8", "in", "mm"), "9.525 mm")
        self.assertEqual(run("110", "Nm", "ft-lb"), "81.1318 lbf.ft")
        self.assertIn("116.03 psi", run("8", "bar"))
        for bad in (["5"], ["5", "Nm", "bar"], ["--fraction", "x"]):
            with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
                main(bad)


unittest.main()
