/* Workshop unit conversions - torque, pressure, air flow, power, mass, length - and inch fractions. Plain C99, no allocations. */
/* SPDX-License-Identifier: MIT */
#ifndef WORKSHOP_UNITS_H
#define WORKSHOP_UNITS_H

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
    WU_TORQUE,
    WU_PRESSURE,
    WU_FLOW,
    WU_POWER,
    WU_MASS,
    WU_LENGTH,
} wu_quantity_t;

typedef struct {
    const char *name;
    wu_quantity_t quantity;
    double factor; /* to the base unit of the quantity */
} wu_unit_t;

typedef enum {
    WU_OK = 0,
    WU_UNKNOWN_UNIT = -1,
    WU_DIFFERENT_QUANTITY = -2
} wu_result_t;

/* Find a unit written in a common way, such as "Nm", "ft-lb" or "PSI".
 * NULL when it is not known. */
const wu_unit_t *wu_find(const char *unit);

/* Convert a value. *result is written only when WU_OK is returned. */
wu_result_t wu_convert(double value, const char *from, const char *to, double *result);

/* Nearest inch fraction to a length in mm: whole + numerator/denominator, all
 * of them with the sign of the length. max_denominator is a power of two from
 * 1 to 1024. Returns the difference in mm, or NAN when the input is not valid. */
double wu_inch_fraction(double mm, int max_denominator, long *whole, int *numerator, int *denominator);

#ifdef __cplusplus
}
#endif

#endif
