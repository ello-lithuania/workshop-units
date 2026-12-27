## Table of units: name, quantity, size in the base unit of that quantity.
function u = unit_table ()
  inch = 0.0254;
  lb = 0.45359237;
  g = 9.80665;
  lbf = lb * g;
  u = {
    "Nm",        "torque",   1;
    "kgf.m",     "torque",   g;
    "kgf.cm",    "torque",   g / 100;
    "lbf.ft",    "torque",   lbf * 12 * inch;
    "lbf.in",    "torque",   lbf * inch;
    "Pa",        "pressure", 1;
    "kPa",       "pressure", 1e3;
    "MPa",       "pressure", 1e6;
    "bar",       "pressure", 1e5;
    "psi",       "pressure", lbf / inch ^ 2;
    "atm",       "pressure", 101325;
    "at",        "pressure", g * 1e4;
    "l/min",     "flow",     1;
    "l/s",       "flow",     60;
    "m3/h",      "flow",     1000 / 60;
    "cfm",       "flow",     (12 * inch) ^ 3 * 1000;
    "W",         "power",    1;
    "kW",        "power",    1e3;
    "PS",        "power",    75 * g;
    "hp",        "power",    550 * lbf * 12 * inch;
    "kg",        "mass",     1;
    "g",         "mass",     1e-3;
    "t",         "mass",     1e3;
    "lb",        "mass",     lb;
    "oz",        "mass",     lb / 16;
    "short-ton", "mass",     2000 * lb;
    "mm",        "length",   1e-3;
    "cm",        "length",   1e-2;
    "m",         "length",   1;
    "in",        "length",   inch;
    "ft",        "length",   12 * inch
  };
endfunction
