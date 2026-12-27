#include <stdio.h>

#include "workshop_units.h"

void app_main(void)
{
    double psi;
    long whole;
    int num, den;

    if (wu_convert(8, "bar", "psi", &psi) == WU_OK) {
        printf("8 bar = %.1f psi\n", psi);
    }
    wu_inch_fraction(34.925, 64, &whole, &num, &den);
    printf("34.925 mm = %ld %d/%d in\n", whole, num, den);
}
