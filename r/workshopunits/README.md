# workshopunits

Unit Conversions for the Workshop in R.

```r
install.packages("workshopunits", repos = c("https://ello-lithuania.r-universe.dev", "https://cloud.r-project.org"))
library(workshopunits)

convert_unit(110, "Nm", "lbf.ft")   # 81.13
convert_unit(8, "bar", "psi")       # 116.03
nearest_inch(c(13, 38.1))           # "33/64" "1 1/2"
```

Made for [Dirbtuvems.lt](https://dirbtuvems.lt/). Source and issues: https://github.com/ello-lithuania/workshop-units
