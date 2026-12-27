\name{nearest_inch}
\alias{nearest_inch}
\title{Nearest inch fraction}
\description{Nearest inch fraction.}
\usage{
nearest_inch(mm, denominator = 64)
}
\arguments{
\item{mm}{Lengths in millimetres.}
\item{denominator}{Finest fraction, a power of two up to 1024.}
}
\value{A character vector such as \code{"33/64"} or \code{"1 1/2"}.}
\examples{
nearest_inch(c(13, 38.1))
}
