package lt.dirbtuvems.workshopunits;

import java.util.Locale;

/**
 * Unit conversions for a workshop: torque, pressure, air flow, power, mass and length. Unknown
 * units and wrong values throw an {@link IllegalArgumentException}.
 */
public final class WorkshopUnits {
    private static final double INCH = 0.0254;
    private static final double LB = 0.45359237;
    private static final double G = 9.80665;
    private static final double LBF = LB * G;

    private WorkshopUnits() {
    }

    /**
     * Converts a value between two units of the same kind.
     *
     * @param value the value to convert
     * @param from unit name such as {@code lbf.ft}
     * @param to unit name such as {@code Nm}
     * @return the converted value
     */
    public static double convert(double value, String from, String to) {
        return convert(value, Unit.of(from), Unit.of(to));
    }

    /**
     * Converts a value between two units of the same kind.
     *
     * @param value the value to convert
     * @param from unit of the value
     * @param to unit wanted
     * @return the converted value
     */
    public static double convert(double value, Unit from, Unit to) {
        ensure(!Double.isNaN(value) && !Double.isInfinite(value), "the value must be a finite number");
        ensure(from.kind == to.kind, "cannot convert " + from.kind + " to " + to.kind);
        return value * from.factor / to.factor;
    }

    /**
     * Nearest inch size to a length in millimetres.
     *
     * @param mm length from 0 to 1000000 mm
     * @param denominator finest step, for example 64 for sixty-fourths; from 1 to 1024
     * @return the size in lowest terms
     */
    public static Fraction nearestFraction(double mm, int denominator) {
        ensure(mm >= 0 && mm <= 1e6, "the length must be from 0 to 1000000 mm");
        ensure(denominator >= 1 && denominator <= 1024, "the denominator must be from 1 to 1024");
        int n = (int) Math.floor(mm / 25.4 * denominator + 0.5);
        int divisor = gcd(n, denominator);
        return new Fraction(n / divisor, denominator / divisor, n * 25.4 / denominator - mm);
    }

    private static int gcd(int a, int b) {
        return b == 0 ? a : gcd(b, a % b);
    }

    private static void ensure(boolean ok, String message) {
        if (!ok) {
            throw new IllegalArgumentException(message);
        }
    }

    /** What a unit measures. */
    public enum Kind {
        /** Torque; the base unit is Nm. */
        TORQUE,
        /** Pressure; the base unit is Pa. */
        PRESSURE,
        /** Air flow; the base unit is l/min. */
        FLOW,
        /** Power; the base unit is W. */
        POWER,
        /** Mass; the base unit is kg. */
        MASS,
        /** Length; the base unit is m. */
        LENGTH
    }

    /** Known units; {@link #symbol()} is the name used in text. */
    public enum Unit {
        /** Newton metre. */
        NM(Kind.TORQUE, "Nm", 1),
        /** Kilogram-force metre. */
        KGF_M(Kind.TORQUE, "kgf.m", G),
        /** Kilogram-force centimetre. */
        KGF_CM(Kind.TORQUE, "kgf.cm", G / 100),
        /** Pound-force foot. */
        LBF_FT(Kind.TORQUE, "lbf.ft", LBF * 12 * INCH),
        /** Pound-force inch. */
        LBF_IN(Kind.TORQUE, "lbf.in", LBF * INCH),
        /** Pascal. */
        PA(Kind.PRESSURE, "Pa", 1),
        /** Kilopascal. */
        KPA(Kind.PRESSURE, "kPa", 1e3),
        /** Megapascal. */
        MPA(Kind.PRESSURE, "MPa", 1e6),
        /** Bar. */
        BAR(Kind.PRESSURE, "bar", 1e5),
        /** Pound-force per square inch. */
        PSI(Kind.PRESSURE, "psi", LBF / (INCH * INCH)),
        /** Standard atmosphere. */
        ATM(Kind.PRESSURE, "atm", 101325),
        /** Technical atmosphere. */
        AT(Kind.PRESSURE, "at", G * 1e4),
        /** Litres a minute. */
        L_MIN(Kind.FLOW, "l/min", 1),
        /** Litres a second. */
        L_S(Kind.FLOW, "l/s", 60),
        /** Cubic metres an hour. */
        M3_H(Kind.FLOW, "m3/h", 1000.0 / 60),
        /** Cubic feet a minute. */
        CFM(Kind.FLOW, "cfm", 28.316846592),
        /** Watt. */
        W(Kind.POWER, "W", 1),
        /** Kilowatt. */
        KW(Kind.POWER, "kW", 1e3),
        /** Metric horsepower. */
        PS(Kind.POWER, "PS", 75 * G),
        /** Mechanical horsepower. */
        HP(Kind.POWER, "hp", 550 * LBF * 12 * INCH),
        /** Kilogram. */
        KG(Kind.MASS, "kg", 1),
        /** Gram. */
        GRAM(Kind.MASS, "g", 1e-3),
        /** Tonne. */
        TONNE(Kind.MASS, "t", 1e3),
        /** Pound. */
        POUND(Kind.MASS, "lb", LB),
        /** Ounce. */
        OZ(Kind.MASS, "oz", LB / 16),
        /** Short ton of 2000 pounds. */
        SHORT_TON(Kind.MASS, "short-ton", 2000 * LB),
        /** Millimetre. */
        MM(Kind.LENGTH, "mm", 1e-3),
        /** Centimetre. */
        CM(Kind.LENGTH, "cm", 1e-2),
        /** Metre. */
        M(Kind.LENGTH, "m", 1),
        /** Inch. */
        IN(Kind.LENGTH, "in", INCH),
        /** Foot. */
        FT(Kind.LENGTH, "ft", 12 * INCH);

        private final Kind kind;
        private final String symbol;
        private final double factor;

        Unit(Kind kind, String symbol, double factor) {
            this.kind = kind;
            this.symbol = symbol;
            this.factor = factor;
        }

        /**
         * Finds a unit by its symbol or a common spelling such as {@code ft-lb}; case does not
         * matter.
         *
         * @param name for example {@code psi}
         * @return the unit
         */
        public static Unit of(String name) {
            String lower = name.trim().toLowerCase(Locale.ROOT);
            String wanted = plain(lower);
            for (Unit unit : values()) {
                if (unit.symbol.toLowerCase(Locale.ROOT).equals(wanted)) {
                    return unit;
                }
            }
            throw new IllegalArgumentException("unknown unit: " + name);
        }

        private static String plain(String lower) {
            switch (lower) {
                case "n.m":
                case "n-m":
                    return "nm";
                case "kgm":
                case "kg.m":
                    return "kgf.m";
                case "kgcm":
                case "kg.cm":
                    return "kgf.cm";
                case "ftlb":
                case "ft-lb":
                case "ft.lb":
                case "lb-ft":
                case "lb.ft":
                case "lbft":
                    return "lbf.ft";
                case "inlb":
                case "in-lb":
                case "in.lb":
                case "lb-in":
                    return "lbf.in";
                case "lpm":
                    return "l/min";
                case "lps":
                    return "l/s";
                case "m3h":
                    return "m3/h";
                case "ft3/min":
                    return "cfm";
                case "inch":
                case "\"":
                    return "in";
                case "lbs":
                    return "lb";
                default:
                    return lower;
            }
        }

        /**
         * What the unit measures.
         *
         * @return the kind
         */
        public Kind kind() {
            return kind;
        }

        /**
         * Name used in text.
         *
         * @return for example {@code lbf.ft}
         */
        public String symbol() {
            return symbol;
        }

        /**
         * Size of the unit in the base unit of its kind.
         *
         * @return the factor
         */
        public double factor() {
            return factor;
        }
    }

    /** An inch size in lowest terms; {@link #toString()} reads as 33/64, 1 1/2 or 1. */
    public static final class Fraction {
        private final int numerator;
        private final int denominator;
        private final double differenceMm;

        private Fraction(int numerator, int denominator, double differenceMm) {
            this.numerator = numerator;
            this.denominator = denominator;
            this.differenceMm = differenceMm;
        }

        /**
         * Upper number of the fraction.
         *
         * @return the numerator
         */
        public int numerator() {
            return numerator;
        }

        /**
         * Lower number of the fraction.
         *
         * @return the denominator
         */
        public int denominator() {
            return denominator;
        }

        /**
         * How much larger the inch size is than the length it was found for.
         *
         * @return millimetres
         */
        public double differenceMm() {
            return differenceMm;
        }

        @Override
        public String toString() {
            int whole = numerator / denominator;
            int rest = numerator % denominator;
            if (rest == 0) {
                return Integer.toString(whole);
            }
            return (whole == 0 ? "" : whole + " ") + rest + "/" + denominator;
        }
    }
}
