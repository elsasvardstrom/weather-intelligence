# Run with Rscript scripts/prepare.R /path/to/weather-study/data
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args) == 1)
library(forecast)
library(sandwich)
library(jsonlite)
stations <- read.delim("scripts/stations.tsv", check.names=FALSE, fileEncoding="UTF-8")
reference <- read.delim("scripts/thesis-results.tsv", check.names=FALSE)
read_csv <- function(name) read.csv2(file.path(args[1], paste0(name,".csv")),
                                    dec=".", na.strings=c("","NA","NaN"), check.names=FALSE)
forecasts <- lapply(c("SMHI","YR"), function(p) read_csv(paste0(p,"_prognoser")))
window <- format(seq(as.POSIXct("2025-11-12 18:00:00", tz="UTC"), by="hour", length.out=720),
                 "%Y-%m-%dT%H:%M:%SZ", tz="UTC")
forecast_keys <- lapply(forecasts, function(f) {
  ids <- sub(".*\\(([0-9]+)\\)$","\\1",f$location)
  times <- sub("\\+00:00$","Z",f$forecast_time_utc)
  keys <- paste(ids,times)
  stopifnot(length(keys) == nrow(stations)*length(window), !anyDuplicated(keys))
  keys
})
series <- list()
stats <- list()
metrics <- function(e) c(mean(e),mean(abs(e)),sqrt(mean(e^2)),
                         100*mean(abs(e)<=2+1e-12))
for (i in seq_len(nrow(stations))) {
  station <- stations[i,]
  obs <- read_csv(station$file)
  # The study exports invert the two wind headers. The original R uses
  # Vindriktning as speed. Vinga also has a separate quality code column.
  obs_time <- paste0(obs$Datum,"T",obs[["Tid (UTC)"]],"Z")
  stopifnot(setequal(obs_time,window), !anyDuplicated(obs_time))
  obs <- obs[match(window,obs_time),]
  joined <- lapply(seq_along(forecasts), function(j) {
    idx <- match(paste(station$id,window),forecast_keys[[j]])
    stopifnot(!anyNA(idx))
    forecasts[[j]][idx,]
  })
  stopifnot(all(is.na(obs$Vindriktning) | obs$Vindriktning >= 0),
            max(obs$Vindriktning,na.rm=TRUE)<60)
  cols <- list(temperature=data.frame(observed=obs$Lufttemperatur,
    smhi=joined[[1]]$temperature_C, yr=joined[[2]]$temperature_C),
    wind=data.frame(observed=obs$Vindriktning,
    smhi=joined[[1]]$wind_speed_ms, yr=joined[[2]]$wind_speed_ms))
  for (variable in names(cols)) {
    x <- cols[[variable]]
    keep <- complete.cases(x)
    smhi <- x$smhi[keep]-x$observed[keep]
    yr <- x$yr[keep]-x$observed[keep]
    d <- abs(smhi)-abs(yr)
    tests <- lapply(1:2, function(power) {
      test <- dm.test(smhi,yr,h=24,power=power)
      list(dm=unname(test$statistic),p=test$p.value)
    })
    mde <- qnorm(.975)*sqrt(NeweyWest(lm(d~1),lag=23,prewhite=FALSE,adjust=TRUE)[1,1])
    stats[[length(stats)+1]] <- data.frame(id=station$id,variable=variable,n=sum(keep),
      smhiBias=metrics(smhi)[1], yrBias=metrics(yr)[1],
      smhiMAE=metrics(smhi)[2],yrMAE=metrics(yr)[2],
      smhiRMSE=metrics(smhi)[3],yrRMSE=metrics(yr)[3],
      smhiHit=metrics(smhi)[4],yrHit=metrics(yr)[4],
      dm1=tests[[1]]$dm,p1=tests[[1]]$p,dm2=tests[[2]]$dm,p2=tests[[2]]$p,
      delta=mean(d),mde=mde)
  }
  series[[as.character(station$id)]] <- lapply(cols, function(x) unname(as.matrix(x)))
}
results <- do.call(rbind,stats)
out <- merge(reference, results, by=c("id","variable"),suffixes=c(".thesis",".computed"),sort=FALSE)
stopifnot(nrow(out)==26)
dir.create("public",showWarnings=FALSE)
write_json(list(hours=window,stations=stations[setdiff(names(stations),"file")],
               series=series,results=results,reference=reference),
           "public/study.json",digits=12,na="null",auto_unbox=TRUE)
write.csv(out,"public/verification.csv",row.names=FALSE,na="")
