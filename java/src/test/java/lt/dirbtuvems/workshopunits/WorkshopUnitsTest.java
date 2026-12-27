package lt.dirbtuvems.workshopunits;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertThrows;

import lt.dirbtuvems.workshopunits.WorkshopUnits.Unit;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.function.Executable;

class WorkshopUnitsTest {
    private static void known(String from, String to, double expected) {
        double got = WorkshopUnits.convert(1, from, to);
        assertEquals(expected, got, expected * 1e-9, from + " to " + to);
        assertEquals(1, WorkshopUnits.convert(got, to, from), 1e-12);
    }

    private static void refused(Executable call) {
        assertThrows(IllegalArgumentException.class, call);
    }

    private static void size(double mm, int denominator, String expected) {
        assertEquals(expected, WorkshopUnits.nearestFraction(mm, denominator).toString());
    }

    @Test
    void conversions() {
        known("lbf.ft", "Nm", 1.3558179483314);
        known("kgf.m", "Nm", 9.80665);
        known("bar", "psi", 14.503773773);
        known("atm", "kPa", 101.325);
        known("MPa", "bar", 10);
        known("cfm", "l/min", 28.316846592);
        known("m3/h", "l/min", 1000.0 / 60);
        known("hp", "W", 745.69987158);
        known("PS", "W", 735.49875);
        known("ft", "mm", 304.8);
        known("lb", "oz", 16);
        refused(() -> WorkshopUnits.convert(1, "Nm", "bar"));
        refused(() -> WorkshopUnits.convert(Double.NaN, "Nm", "Nm"));
    }

    @Test
    void names() {
        assertSame(Unit.LBF_FT, Unit.of("ft-lb"));
        assertSame(Unit.KPA, Unit.of(" KPA "));
        assertSame(Unit.IN, Unit.of("\""));
        for (Unit unit : Unit.values()) {
            assertSame(unit, Unit.of(unit.symbol()));
        }
        refused(() -> Unit.of("furlong"));
    }

    @Test
    void fractions() {
        size(13, 64, "33/64");
        size(38.1, 64, "1 1/2");
        size(25.4, 64, "1");
        size(0, 64, "0");
        size(10, 16, "3/8");
        assertEquals(0.096875, WorkshopUnits.nearestFraction(13, 64).differenceMm(), 1e-9);
        refused(() -> WorkshopUnits.nearestFraction(-1, 64));
        refused(() -> WorkshopUnits.nearestFraction(1, 0));
        refused(() -> WorkshopUnits.nearestFraction(Double.NaN, 64));
    }
}
