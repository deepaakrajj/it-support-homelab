# formats.R - convert lab data between TSV, Stata (.dta) and SAS (.xpt)
# Common support request: researchers moving datasets between R, Stata and SAS
library(haven)
d <- read.delim("equipment.tsv", stringsAsFactors = FALSE)
write_dta(d, "equipment.dta")   # Stata
write_xpt(d, "equipment.xpt")   # SAS transport
stata <- read_dta("equipment.dta")
sas   <- read_xpt("equipment.xpt")
cat("Rows  - original:", nrow(d), "| Stata:", nrow(stata), "| SAS:", nrow(sas), "\n")
cat("Match - Stata:", isTRUE(all.equal(d$name, stata$name, check.attributes = FALSE)), "| SAS:", isTRUE(all.equal(d$name, sas$name, check.attributes = FALSE)), "\n")
print(head(stata, 3))
