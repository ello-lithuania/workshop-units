\name{convert_unit}
\alias{convert_unit}
\title{Convert between workshop units}
\description{Convert between workshop units.}
\usage{
convert_unit(value, from, to)
}
\arguments{
\item{value}{A numeric vector.}
\item{from, to}{Unit names as listed by \code{\link{workshop_units}}. Upper and lower case do not matter unless two units differ only by case.}
}
\value{A numeric vector in the unit \code{to}.}
\examples{
convert_unit(110, "Nm", "lbf.ft")
convert_unit(8, "bar", "psi")
}
