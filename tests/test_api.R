source("R/qc.R")
source("R/api.R")
fails <- function(expr) inherits(try(force(expr),silent=TRUE),"try-error")
stopifnot(fails(validate_extraction(NULL)), fails(validate_extraction(data.frame(x=1))),
          fails(validate_extraction(data.frame(Study_ID="S1"),unique_ids=NA)))
dup <- data.frame(Study_ID="S1",x=1); names(dup)[2] <- "Study_ID"
stopifnot(fails(validate_extraction(dup)))
empty <- data.frame(Study_ID=character(),Intervention_N=integer(),Intervention_Events=integer())
stopifnot(nrow(validate_extraction(empty))==0L)
x <- data.frame(Study_ID=c("S1","S2"),Intervention_N=c(10L,10L),Intervention_Events=c(0L,11L))
before <- x
a <- validate_extraction(x,c("S1","S2"),TRUE)
b <- validate_extraction(x,c("S1","S2"),TRUE)
stopifnot(identical(a,b),identical(x,before),nrow(a)==1L,
          identical(a$issue,"Events exceed denominator"),a$row==3L)
cat("API input, empty-frame, determinism, non-mutation and denominator boundary tests passed.\n")

# Level indices can turn 9 > 8 into 1 == 1, or reverse a valid comparison.
labels <- data.frame(Study_ID=c("a","b","c"), Intervention_N=c("8","12","NR"),
                     Intervention_Events=c("9","8","1"), CI_Lower=c("3","0","1"),
                     CI_Upper=c("2","1","3"), stringsAsFactors=FALSE)
encoded <- data.frame(lapply(labels, factor))
encoded$CI_Lower <- ordered(labels$CI_Lower)
saved <- encoded
expected <- validate_extraction(labels, labels$Study_ID)
actual <- validate_extraction(encoded, factor(labels$Study_ID))
stopifnot(identical(actual, expected), identical(saved, encoded),
          nrow(actual)==2L, all(actual$row==2L),
          setequal(actual$issue, c("Events exceed denominator","Reversed confidence interval")))
single <- data.frame(Study_ID="z", Intervention_N=factor("8"), Intervention_Events=factor("9"))
stopifnot(identical(validate_extraction(single)$issue,"Events exceed denominator"))
cat("Factor labels, ordered intervals and non-mutation checks passed.\n")
