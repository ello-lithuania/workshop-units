.inch <- 0.0254
.lb <- 0.45359237
.g <- 9.80665
.lbf <- .lb * .g

.units <- list(
  torque = c("Nm" = 1, "kgf.m" = .g, "kgf.cm" = .g / 100, "lbf.ft" = .lbf * 12 * .inch, "lbf.in" = .lbf * .inch),
  pressure = c("Pa" = 1, "kPa" = 1e3, "MPa" = 1e6, "bar" = 1e5, "psi" = .lbf / .inch^2, "atm" = 101325, "at" = .g * 1e4),
  flow = c("l/min" = 1, "l/s" = 60, "m3/h" = 1000 / 60, "cfm" = (12 * .inch)^3 * 1000),
  power = c("W" = 1, "kW" = 1e3, "PS" = 75 * .g, "hp" = 550 * .lbf * 12 * .inch),
  mass = c("kg" = 1, "g" = 1e-3, "t" = 1e3, "lb" = .lb, "oz" = .lb / 16, "short-ton" = 2000 * .lb),
  length = c("mm" = 1e-3, "cm" = 1e-2, "m" = 1, "in" = .inch, "ft" = 12 * .inch)
)

workshop_units <- function() {
  data.frame(
    quantity = rep(names(.units), lengths(.units)),
    unit = unlist(lapply(.units, names), use.names = FALSE)
  )
}

find_unit <- function(unit) {
  u <- workshop_units()
  if (!is.character(unit) || length(unit) != 1L || is.na(unit)) stop("give one unit name", call. = FALSE)
  hit <- which(u$unit == unit)
  if (!length(hit)) hit <- which(tolower(u$unit) == tolower(unit))
  if (length(hit) != 1L) stop("unknown unit: ", unit, call. = FALSE)
  u[hit, ]
}

convert_unit <- function(value, from, to) {
  if (!is.numeric(value)) stop("value must be a number", call. = FALSE)
  a <- find_unit(from)
  b <- find_unit(to)
  if (a$quantity != b$quantity) stop("cannot convert ", a$quantity, " to ", b$quantity, call. = FALSE)
  f <- .units[[a$quantity]]
  value * f[[a$unit]] / f[[b$unit]]
}

nearest_inch <- function(mm, denominator = 64) {
  if (!is.numeric(mm) || any(!is.finite(mm)) || any(mm < 0)) stop("mm must be zero or more", call. = FALSE)
  if (!is.numeric(denominator) || length(denominator) != 1L || !denominator %in% 2^(0:10))
    stop("denominator must be a power of two up to 1024", call. = FALSE)
  one <- function(x) {
    n <- round(x / 25.4 * denominator)
    d <- denominator
    while (d > 1 && n %% 2 == 0) {
      n <- n / 2
      d <- d / 2
    }
    whole <- n %/% d
    rest <- n %% d
    if (rest == 0) return(as.character(whole))
    paste0(if (whole > 0) paste0(whole, " "), rest, "/", d)
  }
  vapply(mm, one, "")
}
