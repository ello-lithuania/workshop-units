/* SPDX-License-Identifier: MIT */
#include "workshop_units.h"

#include <math.h>
#include <stddef.h>

#define INCH 0.0254
#define LB 0.45359237
#define G 9.80665
#define LBF (LB * G)

static const wu_unit_t UNITS[] = {
    {"Nm", WU_TORQUE, 1.0},
    {"kgf.m", WU_TORQUE, G},
    {"kgf.cm", WU_TORQUE, G / 100},
    {"lbf.ft", WU_TORQUE, LBF * 12 * INCH},
    {"lbf.in", WU_TORQUE, LBF * INCH},
    {"Pa", WU_PRESSURE, 1.0},
    {"kPa", WU_PRESSURE, 1000.0},
    {"MPa", WU_PRESSURE, 1000000.0},
    {"bar", WU_PRESSURE, 100000.0},
    {"psi", WU_PRESSURE, LBF / (INCH * INCH)},
    {"atm", WU_PRESSURE, 101325.0},
    {"at", WU_PRESSURE, G * 1e4},
    {"l/min", WU_FLOW, 1.0},
    {"l/s", WU_FLOW, 60.0},
    {"m3/h", WU_FLOW, 1000.0 / 60},
    {"cfm", WU_FLOW, (12 * INCH) * (12 * INCH) * (12 * INCH) * 1000},
    {"W", WU_POWER, 1.0},
    {"kW", WU_POWER, 1000.0},
    {"PS", WU_POWER, 75 * G},
    {"hp", WU_POWER, 550 * LBF * 12 * INCH},
    {"kg", WU_MASS, 1.0},
    {"g", WU_MASS, 0.001},
    {"t", WU_MASS, 1000.0},
    {"lb", WU_MASS, LB},
    {"oz", WU_MASS, LB / 16},
    {"short-ton", WU_MASS, 2000 * LB},
    {"mm", WU_LENGTH, 0.001},
    {"cm", WU_LENGTH, 0.01},
    {"m", WU_LENGTH, 1.0},
    {"in", WU_LENGTH, INCH},
    {"ft", WU_LENGTH, 12 * INCH},
};

static const struct {
    const char *alias;
    const char *unit;
} ALIASES[] = {
    {"n.m", "Nm"},
    {"n-m", "Nm"},
    {"kgm", "kgf.m"},
    {"kgcm", "kgf.cm"},
    {"kg.m", "kgf.m"},
    {"kg.cm", "kgf.cm"},
    {"ftlb", "lbf.ft"},
    {"ft-lb", "lbf.ft"},
    {"ft.lb", "lbf.ft"},
    {"lb-ft", "lbf.ft"},
    {"lb.ft", "lbf.ft"},
    {"lbft", "lbf.ft"},
    {"inlb", "lbf.in"},
    {"in-lb", "lbf.in"},
    {"in.lb", "lbf.in"},
    {"lb-in", "lbf.in"},
    {"lpm", "l/min"},
    {"lps", "l/s"},
    {"m3h", "m3/h"},
    {"ft3/min", "cfm"},
    {"inch", "in"},
    {"\"", "in"},
    {"lbs", "lb"},
};

#define COUNT(a) (sizeof(a) / sizeof((a)[0]))

static char lower(char c)
{
    return c >= 'A' && c <= 'Z' ? (char)(c - 'A' + 'a') : c;
}

static int same(const char *a, const char *b)
{
    while (*a && lower(*a) == lower(*b)) {
        a++;
        b++;
    }
    return lower(*a) == lower(*b);
}

const wu_unit_t *wu_find(const char *unit)
{
    size_t i;

    if (unit == NULL) {
        return NULL;
    }
    for (i = 0; i < COUNT(ALIASES); i++) {
        if (same(unit, ALIASES[i].alias)) {
            unit = ALIASES[i].unit;
            break;
        }
    }
    for (i = 0; i < COUNT(UNITS); i++) {
        if (same(unit, UNITS[i].name)) {
            return &UNITS[i];
        }
    }
    return NULL;
}

wu_result_t wu_convert(double value, const char *from, const char *to, double *result)
{
    const wu_unit_t *a = wu_find(from), *b = wu_find(to);

    if (a == NULL || b == NULL) {
        return WU_UNKNOWN_UNIT;
    }
    if (a->quantity != b->quantity) {
        return WU_DIFFERENT_QUANTITY;
    }
    *result = value * a->factor / b->factor;
    return WU_OK;
}

double wu_inch_fraction(double mm, int max_denominator, long *whole, int *numerator, int *denominator)
{
    double parts, inches;
    int num, den = max_denominator;

    if (den < 1 || den > 1024 || (den & (den - 1)) != 0 || !isfinite(mm) || fabs(mm) > 1e9) {
        return NAN;
    }
    parts = rint(mm / 25.4 * den);
    inches = trunc(parts / den);
    num = (int)(parts - inches * den);
    *whole = (long)inches;
    while (den > 1 && num % 2 == 0) {
        num /= 2;
        den /= 2;
    }
    *numerator = num;
    *denominator = den;
    return parts / max_denominator * 25.4 - mm;
}
