library(readr)
library(dplyr)
library(lubridate)
library(purrr)
library(tidyr)
library(stringr)
# stations <- c(
#   Stockholm = 97200,
#   Uppsala = 97510,
#   Malmö = 52350,
#   Idre = 112540,
#   Visby = 78400,
#   SvenskaHögarna = 99280
# )
# params <- c(
#   temp = 1,          # Lufttemperatur
#   wind_dir = 3,      # Vindriktning
#   wind_speed = 4,    # Vindhastighet
#   precip = 23        # Nederbörd
# )

#### Tempratur ####
smhi_sthlm_temp <- read_delim("smhi-sthlm-temp.csv", 
                              delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                              skip = 8)
smhi_sthlm_temp3 <- smhi_sthlm_temp2[565188:567379, ]
View(smhi_sthlm_temp3)
summary(smhi_sthlm_temp3)
smhi_sthlm_temp2$Datum <- as.Date(smhi_sthlm_temp2$Datum)
smhi_sthlm_temp3 <- smhi_sthlm_temp2[
  smhi_sthlm_temp2$Datum >= as.Date("2025-06-01") &
    smhi_sthlm_temp2$Datum <= as.Date("2025-06-30"),]

smhi_uppsala_temp <- read_delim("smhi-uppsala-temp.csv", 
                              delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                              skip = 9)
smhi_uppsala_temp2 <- select(smhi_uppsala_temp,1:4)
smhi_uppsala_temp3 <- smhi_uppsala_temp2[330089:332233, ]
View(smhi_uppsala_temp3)

smhi_malmo_temp <- read_delim("smhi-malmo-temp.csv", 
                                delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                skip = 9)
smhi_malmo_temp2 <- select(smhi_malmo_temp,1:4)
smhi_malmo_temp3 <- smhi_malmo_temp2[304659:306700, ]
View(smhi_malmo_temp3)


smhi_idre_temp <- read_delim("smhi-idre-temp.csv", 
                              delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                              skip = 10)
smhi_idre_temp2 <- select(smhi_idre_temp,1:4)
smhi_idre_temp3 <- smhi_idre_temp2[319035:321240, ]
View(smhi_idre_temp3)


smhi_svenska_temp <- read_delim("smhi-svenskahogarna-temp.csv", 
                             delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                             skip = 8)
smhi_svenska_temp2 <- select(smhi_svenska_temp,1:4)
smhi_svenska_temp3 <- smhi_svenska_temp2[129287:131494, ]
View(smhi_svenska_temp3)

#### Vindriktning ####
smhi_sthlm_wind_dir <- read_delim("smhi-sthlm-wind-dir.csv", 
                              delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                              skip = 8)
smhi_sthlm_wind_dir2 <- select(smhi_sthlm_wind_dir,1:4)
smhi_sthlm_wind_dir3 <- smhi_sthlm_wind_dir2[587787:589978, ]
View(smhi_sthlm_wind_dir3)

smhi_uppsala_wind_dir <- read_delim("smhi-uppsala-wind.dir.csv", 
                                  delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                  skip = 9)
smhi_uppsala_wind_dir2 <- select(smhi_uppsala_wind_dir,1:4)
smhi_uppsala_wind_dir2$Datum <- as.Date(smhi_uppsala_wind_dir2$Datum)
smhi_uppsala_wind_dir3 <- smhi_uppsala_wind_dir2[
  smhi_uppsala_wind_dir2$Datum >= as.Date("2025-05-01") &
    smhi_uppsala_wind_dir2$Datum <= as.Date("2025-07-31"),]
View(smhi_uppsala_wind_dir3)

smhi_malmo_wind_dir <- read_delim("smhi-malmo-wind-dir.csv", 
                                    delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                    skip = 9)
smhi_malmo_wind_dir2 <- select(smhi_malmo_wind_dir,1:4)
smhi_malmo_wind_dir2$Datum <- as.Date(smhi_malmo_wind_dir2$Datum)
smhi_malmo_wind_dir3 <- smhi_malmo_wind_dir2[
  smhi_malmo_wind_dir2$Datum >= as.Date("2025-05-01") &
    smhi_malmo_wind_dir2$Datum <= as.Date("2025-07-31"),]
View(smhi_malmo_wind_dir3)

smhi_idre_wind_dir <- read_delim("smhi-idre-wind-dir.csv", 
                                  delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                  skip = 10)
smhi_idre_wind_dir2 <- select(smhi_idre_wind_dir,1:4)
smhi_idre_wind_dir2$Datum <- as.Date(smhi_idre_wind_dir2$Datum)
smhi_idre_wind_dir3 <- smhi_idre_wind_dir2[
  smhi_idre_wind_dir2$Datum >= as.Date("2025-05-01") &
    smhi_idre_wind_dir2$Datum <= as.Date("2025-07-31"),]
View(smhi_idre_wind_dir3)

smhi_svenska_wind_dir <- read_delim("smhi-svenskahogarna-wind-dir.csv", 
                                 delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                 skip = 8)
smhi_svenska_wind_dir2 <- select(smhi_svenska_wind_dir,1:4)
smhi_svenska_wind_dir2$Datum <- as.Date(smhi_svenska_wind_dir2$Datum)
smhi_svenska_wind_dir3 <- smhi_svenska_wind_dir2[
  smhi_svenska_wind_dir2$Datum >= as.Date("2025-05-01") &
    smhi_svenska_wind_dir2$Datum <= as.Date("2025-07-31"),]
View(smhi_svenska_wind_dir3)

#### Vindhastighet ####
smhi_sthlm_wind <- read_delim("smhi-sthlm-wind.csv", 
                                  delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                  skip = 8)
smhi_sthlm_wind2 <- select(smhi_sthlm_wind,1:4)
smhi_sthlm_wind2$Datum <- as.Date(smhi_sthlm_wind2$Datum)
smhi_sthlm_wind3 <- smhi_sthlm_wind2[
  smhi_sthlm_wind2$Datum >= as.Date("2025-05-01") &
    smhi_sthlm_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_sthlm_wind3)

smhi_uppsala_wind <- read_delim("smhi-uppsala-wind.csv", 
                                    delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                    skip = 9)
smhi_uppsala_wind2 <- select(smhi_uppsala_wind,1:4)
smhi_uppsala_wind2$Datum <- as.Date(smhi_uppsala_wind2$Datum)
smhi_uppsala_wind3 <- smhi_uppsala_wind2[
  smhi_uppsala_wind2$Datum >= as.Date("2025-05-01") &
    smhi_uppsala_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_uppsala_wind3)

smhi_malmo_wind <- read_delim("smhi-malmo-wind.csv", 
                                  delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                  skip = 9)
smhi_malmo_wind2 <- select(smhi_malmo_wind,1:4)
smhi_malmo_wind2$Datum <- as.Date(smhi_malmo_wind2$Datum)
smhi_malmo_wind3 <- smhi_malmo_wind2[
  smhi_malmo_wind2$Datum >= as.Date("2025-05-01") &
    smhi_malmo_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_malmo_wind3)

smhi_idre_wind <- read_delim("smhi-idre-wind.csv", 
                                 delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                 skip = 10)
smhi_idre_wind2 <- select(smhi_idre_wind,1:4)
smhi_idre_wind2$Datum <- as.Date(smhi_idre_wind2$Datum)
smhi_idre_wind3 <- smhi_idre_wind2[
  smhi_idre_wind2$Datum >= as.Date("2025-05-01") &
    smhi_idre_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_idre_wind3)

smhi_svenska_wind <- read_delim("smhi-svenskahogarna-wind.csv", 
                                    delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                    skip = 8)
smhi_svenska_wind2 <- select(smhi_svenska_wind,1:4)
smhi_svenska_wind2$Datum <- as.Date(smhi_svenska_wind2$Datum)
smhi_svenska_wind3 <- smhi_svenska_wind2[
  smhi_svenska_wind2$Datum >= as.Date("2025-05-01") &
    smhi_svenska_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_svenska_wind3)


#### Nederbörd ####
smhi_sthlm_rain <- read_delim("smhi-sthlm-rain.csv", 
                              delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                              skip = 8)
smhi_sthlm_wind2 <- select(smhi_sthlm_wind,1:4)
smhi_sthlm_wind2$Datum <- as.Date(smhi_sthlm_wind2$Datum)
smhi_sthlm_wind3 <- smhi_sthlm_wind2[
  smhi_sthlm_wind2$Datum >= as.Date("2025-05-01") &
    smhi_sthlm_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_sthlm_rain)

smhi_uppsala_wind <- read_delim("smhi-uppsala-wind.csv", 
                                delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                skip = 9)
smhi_uppsala_wind2 <- select(smhi_uppsala_wind,1:4)
smhi_uppsala_wind2$Datum <- as.Date(smhi_uppsala_wind2$Datum)
smhi_uppsala_wind3 <- smhi_uppsala_wind2[
  smhi_uppsala_wind2$Datum >= as.Date("2025-05-01") &
    smhi_uppsala_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_uppsala_wind3)

smhi_malmo_wind <- read_delim("smhi-malmo-wind.csv", 
                              delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                              skip = 9)
smhi_malmo_wind2 <- select(smhi_malmo_wind,1:4)
smhi_malmo_wind2$Datum <- as.Date(smhi_malmo_wind2$Datum)
smhi_malmo_wind3 <- smhi_malmo_wind2[
  smhi_malmo_wind2$Datum >= as.Date("2025-05-01") &
    smhi_malmo_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_malmo_wind3)

smhi_idre_wind <- read_delim("smhi-idre-wind.csv", 
                             delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                             skip = 10)
smhi_idre_wind2 <- select(smhi_idre_wind,1:4)
smhi_idre_wind2$Datum <- as.Date(smhi_idre_wind2$Datum)
smhi_idre_wind3 <- smhi_idre_wind2[
  smhi_idre_wind2$Datum >= as.Date("2025-05-01") &
    smhi_idre_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_idre_wind3)

smhi_svenska_wind <- read_delim("smhi-svenskahogarna-wind.csv", 
                                delim = ";", escape_double = FALSE, trim_ws = TRUE, 
                                skip = 8)
smhi_svenska_wind2 <- select(smhi_svenska_wind,1:4)
smhi_svenska_wind2$Datum <- as.Date(smhi_svenska_wind2$Datum)
smhi_svenska_wind3 <- smhi_svenska_wind2[
  smhi_svenska_wind2$Datum >= as.Date("2025-05-01") &
    smhi_svenska_wind2$Datum <= as.Date("2025-07-31"),]
View(smhi_svenska_wind3)