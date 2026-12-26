import argparse
import json
import sys

from . import UNITS, __version__, convert, convert_all, find, format_fraction, nearest_fraction, parse_number


def build_parser():
    p = argparse.ArgumentParser(
        prog="workshop-units",
        description="Convert torque, pressure, air flow, power, mass and length for workshop use.",
        epilog="examples: workshop-units 110 Nm lbf.ft | workshop-units 8 bar | "
        "workshop-units 3/8 in mm | workshop-units --fraction 13 | workshop-units --list",
    )
    p.add_argument("value", nargs="?", help="number, decimal or fraction (12,5 or 1-3/8)")
    p.add_argument("source", nargs="?", metavar="from", help="unit of the number")
    p.add_argument("target", nargs="?", metavar="to", help="unit to convert to; all units if left out")
    p.add_argument("--fraction", metavar="MM", help="nearest inch fraction to a size in mm")
    p.add_argument("--denominator", type=int, default=64, help="finest fraction for --fraction (default 64)")
    p.add_argument("--list", action="store_true", help="show the known units")
    p.add_argument("--json", action="store_true")
    p.add_argument("--version", action="version", version=__version__)
    return p


def main(argv=None):
    parser = build_parser()
    a = parser.parse_args(argv)
    try:
        if a.list:
            if a.json:
                print(json.dumps({q: list(u) for q, u in UNITS.items()}))
            else:
                for q, units in UNITS.items():
                    print(f"{q:9} {', '.join(units)}")
            return 0
        if a.fraction is not None:
            f, diff = nearest_fraction(parse_number(a.fraction), a.denominator)
            if a.json:
                print(json.dumps({"inch": format_fraction(f), "difference_mm": round(diff, 4)}))
            else:
                print(f"{format_fraction(f)} in ({diff:+.3f} mm)")
            return 0
        if a.value is None or a.source is None:
            parser.error("give a number and a unit, for example: 110 Nm lbf.ft")
        value = parse_number(a.value)
        if a.target:
            result = {find(a.target)[1]: convert(value, a.source, a.target)}
        else:
            result = convert_all(value, a.source)
    except ValueError as e:
        parser.error(str(e))
    if a.json:
        print(json.dumps(result))
    else:
        for unit, v in result.items():
            print(f"{v:.6g} {unit}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
