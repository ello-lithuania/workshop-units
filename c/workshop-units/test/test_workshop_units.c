/* Expected values come from the Python version in this repository. */
#include "workshop_units.h"

#include <math.h>
#include <stdio.h>

static int failed, passed;

static void check(int ok, int line)
{
    if (ok) {
        passed++;
    } else {
        failed++;
        printf("line %d failed\n", line);
    }
}

static void close_to(double got, double want, int line)
{
    check(fabs(got - want) <= 1e-9 * (1 + fabs(want)), line);
}

static double conv(double value, const char *from, const char *to)
{
    double r = NAN;

    return wu_convert(value, from, to, &r) == WU_OK ? r : NAN;
}

static int fraction(double mm, int den, long w, int n, int d)
{
    long whole;
    int numerator, denominator;

    if (isnan(wu_inch_fraction(mm, den, &whole, &numerator, &denominator))) {
        return 0;
    }
    return whole == w && numerator == n && denominator == d;
}

int main(void)
{
    double untouched = 7;
    long w;
    int n, d;

    close_to(conv(110, "Nm", "ft-lb"), 81.13183642049921, __LINE__);
    close_to(conv(8, "bar", "psi"), 116.03019018416738, __LINE__);
    close_to(conv(150, "l/min", "CFM"), 5.297200008223291, __LINE__);
    close_to(conv(2.2, "kw", "hp"), 2.950248597109062, __LINE__);
    close_to(conv(1.5, "t", "lbs"), 3306.9339327731636, __LINE__);
    close_to(conv(19, "mm", "inch"), 0.7480314960629921, __LINE__);
    close_to(conv(12, "kg.cm", "NM"), 1.176798, __LINE__);
    close_to(conv(1, "at", "kPa"), 98.0665, __LINE__);
    close_to(conv(3, "short-ton", "kg"), 2721.55422, __LINE__);
    close_to(conv(10, "m3h", "l/s"), 2.777777777777778, __LINE__);
    close_to(conv(100, "PS", "kW"), 73.549875, __LINE__);
    close_to(wu_inch_fraction(10, 64, &w, &n, &d), -0.078125, __LINE__);
    check(isnan(conv(1, "Nm", "bar")), __LINE__);
    check(wu_convert(1, "Nm", "bar", &untouched) == WU_DIFFERENT_QUANTITY, __LINE__);
    check(wu_convert(1, "Nm", "x", &untouched) == WU_UNKNOWN_UNIT, __LINE__);
    check(untouched == 7, __LINE__);
    check(wu_find(NULL) == NULL, __LINE__);
    check(wu_find("") == NULL, __LINE__);
    check(wu_find("n") == NULL, __LINE__);
    check(fraction(10, 64, 0, 25, 64), __LINE__);
    check(fraction(9.525, 64, 0, 3, 8), __LINE__);
    check(fraction(25.4, 64, 1, 0, 1), __LINE__);
    check(fraction(50.8, 16, 2, 0, 1), __LINE__);
    check(fraction(34.925, 8, 1, 3, 8), __LINE__);
    check(fraction(-34.925, 8, -1, -3, 8), __LINE__);
    check(fraction(-3, 64, 0, -1, 8), __LINE__);
    check(fraction(0, 64, 0, 0, 1), __LINE__);
    check(fraction(25.39, 16, 1, 0, 1), __LINE__);
    check(fraction(3, 1, 0, 0, 1), __LINE__);
    check(isnan(wu_inch_fraction(10, 0, &w, &n, &d)), __LINE__);
    check(isnan(wu_inch_fraction(10, 48, &w, &n, &d)), __LINE__);
    check(isnan(wu_inch_fraction(NAN, 64, &w, &n, &d)), __LINE__);

    printf("%d passed, %d failed\n", passed, failed);
    return failed != 0;
}
