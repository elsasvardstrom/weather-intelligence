library(tidyverse)
library(ggplot2)
library(dplyr)
library(readr)
library(lubridate)
library(forecast)
library(sandwich)

setwd("~/Desktop/weather-study/data")
# --- Sökvägar ---
smhi_path <- "~/Desktop/weather-study/data/SMHI"
yr_path   <- "~/Desktop/weather-study/data/YR"
obs_path <- "~/Desktop/weather-study/data/OBS"

#### PROGNOSER ####
setwd("~/Desktop/weather-study/data")

SMHI_prognoser <- read_delim("SMHI_prognoser.csv", 
                             delim = ";", escape_double = FALSE, trim_ws = TRUE)

YR_prognoser <- read_delim("YR_prognoser.csv", 
                           delim = ";", escape_double = FALSE, trim_ws = TRUE)

# Stockholm Bromma flygplats (97200)
smhi_sthlm <- SMHI_prognoser[SMHI_prognoser$location == "Stockholm Bromma flygplats (97200)", ]
yr_sthlm <- YR_prognoser[YR_prognoser$location == "Stockholm Bromma flygplats (97200)", ]

# Uppsala Aut (97510)
smhi_uppsala <- SMHI_prognoser[SMHI_prognoser$location == "Uppsala Aut (97510)", ]
yr_uppsala <- YR_prognoser[YR_prognoser$location == "Uppsala Aut (97510)", ]

# Malmö A (52350)
smhi_malmo <- SMHI_prognoser[SMHI_prognoser$location == "Malmö A (52350)", ]
yr_malmo <- YR_prognoser[YR_prognoser$location == "Malmö A (52350)", ]

# Idre Fjäll (112540)
smhi_idre <- SMHI_prognoser[SMHI_prognoser$location == "Idre Fjäll (112540)", ]
yr_idre <- YR_prognoser[YR_prognoser$location == "Idre Fjäll (112540)", ]

# Svenska Högarna (99280)
smhi_svenskahogarna <- SMHI_prognoser[SMHI_prognoser$location == "Svenska Högarna (99280)", ]
yr_svenskahogarna <- YR_prognoser[YR_prognoser$location == "Svenska Högarna (99280)", ]

# Fårösund Ar A (78550)
smhi_faro <- SMHI_prognoser[SMHI_prognoser$location == "Fårösund Ar A (78550)", ]
yr_faro <- YR_prognoser[YR_prognoser$location == "Fårösund Ar A (78550)", ]

# Storlien-Storvallen A (132170)
smhi_storlien <- SMHI_prognoser[SMHI_prognoser$location == "Storlien-Storvallen A (132170)", ]
yr_storlien <- YR_prognoser[YR_prognoser$location == "Storlien-Storvallen A (132170)", ]

# Katterjåkk A (188850)
smhi_katterjakk <- SMHI_prognoser[SMHI_prognoser$location == "Katterjåkk A (188850)", ]
yr_katterjakk <- YR_prognoser[YR_prognoser$location == "Katterjåkk A (188850)", ]

# Haparanda A (163960)
smhi_haparanda <- SMHI_prognoser[SMHI_prognoser$location == "Haparanda A (163960)", ]
yr_haparanda <- YR_prognoser[YR_prognoser$location == "Haparanda A (163960)", ]

# Vinga A (71380)
smhi_vinga <- SMHI_prognoser[SMHI_prognoser$location == "Vinga A (71380)", ]
yr_vinga <- YR_prognoser[YR_prognoser$location == "Vinga A (71380)", ]

# Göteborg A (71420)
smhi_goteborg <- SMHI_prognoser[SMHI_prognoser$location == "Göteborg A (71420)", ]
yr_goteborg <- YR_prognoser[YR_prognoser$location == "Göteborg A (71420)", ]

# Måseskär A (81050)
smhi_maseskar <- SMHI_prognoser[SMHI_prognoser$location == "Måseskär A (81050)", ]
yr_maseskar <- YR_prognoser[YR_prognoser$location == "Måseskär A (81050)", ]

# Nordkoster A (81540)
smhi_nordkoster <- SMHI_prognoser[SMHI_prognoser$location == "Nordkoster A (81540)", ]
yr_nordkoster <- YR_prognoser[YR_prognoser$location == "Nordkoster A (81540)", ]


#### OBSERVATIONER ####
setwd("~/Desktop/weather-study/data")

malmo_obs <- read_delim("malmo_obs.csv", 
                        delim = ";", escape_double = FALSE, trim_ws = TRUE)

idre_obs <- read_delim("idre_obs.csv", 
                        delim = ";", escape_double = FALSE, trim_ws = TRUE)

svenskahogarna_obs <- read_delim("svenskahogarna_obs.csv", 
                        delim = ";", escape_double = FALSE, trim_ws = TRUE)

faro_obs <- read_delim("faro_obs.csv", 
                                 delim = ";", escape_double = FALSE, trim_ws = TRUE)

storlien_obs <- read_delim("storlien_obs.csv", 
                                 delim = ";", escape_double = FALSE, trim_ws = TRUE)

katterjakk_obs <- read_delim("katterjakk_obs.csv", 
                       delim = ";", escape_double = FALSE, trim_ws = TRUE)

haparanda_obs <- read_delim("haparanda_obs.csv", 
                       delim = ";", escape_double = FALSE, trim_ws = TRUE)

vinga_obs <- read_delim("vinga_obs.csv", 
                       delim = ";", escape_double = FALSE, trim_ws = TRUE)

goteborg_obs <- read_delim("goteborg_obs.csv", 
                       delim = ";", escape_double = FALSE, trim_ws = TRUE)

maseskar_obs <- read_delim("maseskar_obs.csv", 
                       delim = ";", escape_double = FALSE, trim_ws = TRUE)

nordkoster_obs <- read_delim("nordkoster_obs.csv", 
                       delim = ";", escape_double = FALSE, trim_ws = TRUE)

sthlm_obs <- read_delim("sthlm_obs2.0.csv", 
                        delim = ";", escape_double = FALSE, trim_ws = TRUE)

uppsala_obs <- read_delim("uppsala_obs2.0.csv", 
                        delim = ";", escape_double = FALSE, trim_ws = TRUE)
#### STOCKHOLM ####
sthlm_obs <- sthlm_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_sthlm_df <- data.frame(
  timestamp = smhi_sthlm$forecast_time_utc,
  temperatur = smhi_sthlm$temperature_C,
  vind = smhi_sthlm$wind_speed_ms,
  riktning = smhi_sthlm$wind_direction_deg,
  källa = "SMHI"
)
yr_sthlm_df <- data.frame(
  timestamp = yr_sthlm$forecast_time_utc,
  temperatur = yr_sthlm$temperature_C,
  vind = yr_sthlm$wind_speed_ms,
  riktning = yr_sthlm$wind_direction_deg,
  källa = "YR"
)

obs_sthlm_df <- data.frame(
  timestamp = sthlm_obs$timestamp,
  temperatur = sthlm_obs$Lufttemperatur,
  vind = sthlm_obs$Vindriktning,
  riktning = sthlm_obs$Vindhastighet,
  källa = "Observation"
)
sthlm_combined_data <- bind_rows(smhi_sthlm_df, yr_sthlm_df, obs_sthlm_df)

# FELMÅTT ----------------------------------------------------------------------

fel_temp_smhi <- smhi_sthlm_df$temperatur - obs_sthlm_df$temperatur
fel_temp_yr <- yr_sthlm_df$temperatur - obs_sthlm_df$temperatur

# Träff inom ±2°C
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

bias_smhi1 <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr1 <- mean(fel_temp_yr, na.rm = TRUE)
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


#### STOCKHOLM VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_sthlm_df$riktning
pred_yr <- yr_sthlm_df$riktning
obs  <- obs_sthlm_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)


# PLOTTAR ----------------------------------------------------------------------

sthlm_combined_data$källa <- factor(sthlm_combined_data$källa, 
                                   levels = c("SMHI", "YR", "Observation"))

ggplot(sthlm_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("sthlm_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_sthlm_df$temperatur - obs_sthlm_df$temperatur
e_temp_yr <- yr_sthlm_df$temperatur - obs_sthlm_df$temperatur
# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)

d <- abs(e_smhi_clean) - abs(e_yr_clean)
d_bar <- mean(d)
fit <- lm(d ~ 1)

se_dbar <- sqrt(
  NeweyWest(fit, lag = 23, prewhite = FALSE, adjust = TRUE)[1,1]
)

se_dbar
alpha <- 0.05
zcrit <- qnorm(1 - alpha/2)

MDE <- zcrit * se_dbar
MDE
data.frame(
  d_bar   = d_bar,
  MDE     = MDE
)
print(dm_result1)
print(dm_result2)
print(d_bar)

#### STOCKHOLM VIND ####
# felmått 
fel_vind_smhi <- smhi_sthlm_df$vind - obs_sthlm_df$vind
fel_vind_yr <- yr_sthlm_df$vind - obs_sthlm_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(sthlm_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("sthlm_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### UPPSALA ####
uppsala_obs <- uppsala_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_uppsala_df <- data.frame(
  timestamp = smhi_uppsala$forecast_time_utc,
  temperatur = smhi_uppsala$temperature_C,
  vind = smhi_uppsala$wind_speed_ms,
  riktning = smhi_uppsala$wind_direction_deg,
  källa = "SMHI"
)
yr_uppsala_df <- data.frame(
  timestamp = yr_uppsala$forecast_time_utc,
  temperatur = yr_uppsala$temperature_C,
  vind = yr_uppsala$wind_speed_ms,
  riktning = yr_uppsala$wind_direction_deg,
  källa = "YR"
)

obs_uppsala_df <- data.frame(
  timestamp = uppsala_obs$timestamp,
  temperatur = uppsala_obs$Lufttemperatur,
  vind = uppsala_obs$Vindriktning,
  riktning = uppsala_obs$Vindhastighet,
  källa = "Observation"
)
uppsala_combined_data <- bind_rows(smhi_uppsala_df, yr_uppsala_df, obs_uppsala_df)

# FELMÅTT ----------------------------------------------------------------------

fel_temp_smhi <- smhi_uppsala_df$temperatur - obs_uppsala_df$temperatur
fel_temp_yr <- yr_uppsala_df$temperatur - obs_uppsala_df$temperatur

# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")


bias_smhi2 <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr2 <- mean(fel_temp_yr, na.rm = TRUE)
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_uppsala_df$temperatur - obs_uppsala_df$temperatur
e_temp_yr <- yr_uppsala_df$temperatur - obs_uppsala_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)
d <- abs(e_smhi_clean) - abs(e_yr_clean)
d_bar <- mean(d)
fit <- lm(d ~ 1)

se_dbar <- sqrt(
  NeweyWest(fit, lag = 23, prewhite = FALSE, adjust = TRUE)[1,1]
)

se_dbar
alpha <- 0.05
zcrit <- qnorm(1 - alpha/2)

MDE <- zcrit * se_dbar
MDE
data.frame(
  d_bar   = d_bar,
  MDE     = MDE
)

# PLOTTAR ----------------------------------------------------------------------

uppsala_combined_data$källa <- factor(uppsala_combined_data$källa, 
                                    levels = c("SMHI", "YR", "Observation"))

ggplot(uppsala_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("uppsala_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


#### UPPSALA VIND ####
# felmått 
fel_vind_smhi <- smhi_uppsala_df$vind - obs_uppsala_df$vind
fel_vind_yr <- yr_uppsala_df$vind - obs_uppsala_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(uppsala_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("uppsala_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)
#### UPPSALA VINDRIKTNING ####

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_uppsala_df$riktning
pred_yr <- yr_uppsala_df$riktning
obs  <- obs_uppsala_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)
#### MALMÖ TEMP ####

malmo_obs <- malmo_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_malmo_df <- data.frame(
  timestamp = smhi_malmo$forecast_time_utc,
  temperatur = smhi_malmo$temperature_C,
  vind = smhi_malmo$wind_speed_ms,
  riktning = smhi_malmo$wind_direction_deg,
  källa = "SMHI"
)
yr_malmo_df <- data.frame(
  timestamp = yr_malmo$forecast_time_utc,
  temperatur = yr_malmo$temperature_C,
  vind = yr_malmo$wind_speed_ms,
  riktning = yr_malmo$wind_direction_deg,
  källa = "YR"
)

obs_malmo_df <- data.frame(
  timestamp = malmo_obs$timestamp,
  temperatur = malmo_obs$Lufttemperatur,
  vind = malmo_obs$Vindriktning,
  riktning = malmo_obs$Vindhastighet,
  källa = "Observation"
)
malmo_combined_data <- bind_rows(smhi_malmo_df, yr_malmo_df, obs_malmo_df)

# FELMÅTT ----------------------------------------------------------------------

fel_temp_smhi <- smhi_malmo_df$temperatur - obs_malmo_df$temperatur
fel_temp_yr <- yr_malmo_df$temperatur - obs_malmo_df$temperatur

# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

bias_smhi3 <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr3 <- mean(fel_temp_yr, na.rm = TRUE)

# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### MALMÖ VINDRIKTNING FELMÅTT ####

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_malmo_df$riktning
pred_yr <- yr_malmo_df$riktning
obs  <- obs_malmo_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_malmo_df$temperatur - obs_malmo_df$temperatur
e_temp_yr <- yr_malmo_df$temperatur - obs_malmo_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

# PLOTTAR ----------------------------------------------------------------------
malmo_combined_data$källa <- factor(malmo_combined_data$källa, 
                                    levels = c("SMHI", "YR", "Observation"))

# --- Övriga exempel ----
ggplot(smhi_malmo_df, aes(x = timestamp, y = fel_temp_smhi)) +
  geom_line(color = "#007FFF", size = 0.6) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  labs(title = "SMHI-fel över tid", y = "Fel (°C)", x = "Datum") +
  theme_minimal()
ggplot(yr_malmo_df, aes(x = timestamp, y = fel_temp_yr)) +
  geom_line(color = "#007FFF", size = 0.6) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  labs(title = "YR-fel över tid", y = "Fel (°C)", x = "Datum") +
  theme_minimal()

ggplot(smhi_malmo_df, aes(x = fel_temp_smhi)) +
  geom_histogram(binwidth = 0.5, fill = "#007FFF", color = "white") +
  labs(title = "Histogram av SMHIs prognosfel", x = "Fel (°C)", y = "Antal") +
  theme_minimal()

df_smhi <- inner_join(smhi_malmo_df, obs_malmo_df, by = "timestamp") %>%
  rename(prognos = temperatur.x, observation = temperatur.y)

# 2. Skapa dataram för YR vs Observation
df_yr <- inner_join(yr_malmo_df, obs_malmo_df, by = "timestamp") %>%
  rename(prognos = temperatur.x, observation = temperatur.y)

# 3. SMHI – Korrelationsplot
ggplot(df_smhi, aes(x = prognos, y = observation)) +
  geom_point(alpha = 0.5, color = "#007FFF") +
  geom_smooth(method = "lm", se = FALSE, color = "black") +
  labs(
    title = "Korrelationsplot – SMHI prognos vs observerad temperatur (Malmö)",
    x = "SMHI prognos (°C)",
    y = "Observerad temperatur (°C)"
  ) +
  theme_minimal()

# 4. YR – Korrelationsplot
ggplot(df_yr, aes(x = prognos, y = observation)) +
  geom_point(alpha = 0.5, color = "#FF7F00") +
  geom_smooth(method = "lm", se = FALSE, color = "black") +
  labs(
    title = "Korrelationsplot – YR prognos vs observerad temperatur (Malmö)",
    x = "YR prognos (°C)",
    y = "Observerad temperatur (°C)"
  ) +
  theme_minimal()
library(ggpubr)

ggplot(df_smhi, aes(x = prognos, y = observation)) +
  geom_point(alpha = 0.5, color = "#007FFF") +
  geom_smooth(method = "lm", se = FALSE, color = "black") +
  stat_cor(method = "pearson", label.x = min(df_smhi$prognos), label.y = max(df_smhi$observation)) +
  labs(
    title = "Korrelationsplot – SMHI prognos vs observerad temperatur (Malmö)",
    x = "SMHI prognos (°C)",
    y = "Observerad temperatur (°C)"
  ) +
  theme_minimal()
# -----
ggplot(malmo_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
      axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
      axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
      axis.text.y  = element_text(size = 10)   # Temperaturskala
    )
  

ggsave("malmo_temperatur_plot3.0.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


ggplot(malmo_combined_data , aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa), size = 1) +
  facet_wrap(~källa, ncol = 1) +  # en rad per källa
  theme_minimal()

#### MALMÖ VIND ####
# felmått 
fel_vind_smhi <- smhi_malmo_df$vind - obs_malmo_df$vind
fel_vind_yr <- yr_malmo_df$vind - obs_malmo_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

malmo_combined_data$källa <- factor(malmo_combined_data$källa, 
                                    levels = c("SMHI", "YR", "Observation"))
ggplot(malmo_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("malmo_vind2.0_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


#### IDRE TEMP ####
idre_obs <- idre_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_idre_df <- data.frame(
  timestamp = smhi_idre$forecast_time_utc,
  temperatur = smhi_idre$temperature_C,
  vind = smhi_idre$wind_speed_ms,
  riktning = smhi_idre$wind_direction_deg,
  källa = "SMHI"
)
yr_idre_df <- data.frame(
  timestamp = yr_idre$forecast_time_utc,
  temperatur = yr_idre$temperature_C,
  vind = yr_idre$wind_speed_ms,
  riktning = yr_idre$wind_direction_deg,
  källa = "YR"
)

obs_idre_df <- data.frame(
  timestamp = idre_obs$timestamp,
  temperatur = idre_obs$Lufttemperatur,
  vind = idre_obs$Vindriktning,
  riktning = idre_obs$Vindhastighet,
  källa = "Observation"
)
idre_combined_data <- bind_rows(smhi_idre_df, yr_idre_df, obs_idre_df)

### FELMÅTT 
fel_temp_smhi <- smhi_idre_df$temperatur - obs_idre_df$temperatur
fel_temp_yr <- yr_idre_df$temperatur - obs_idre_df$temperatur

# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

bias_smhi4 <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr4 <- mean(fel_temp_yr, na.rm = TRUE)
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### IDRE VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_idre_df$riktning
pred_yr <- yr_idre_df$riktning
obs  <- obs_idre_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_idre_df$temperatur - obs_idre_df$temperatur
e_temp_yr <- yr_idre_df$temperatur - obs_idre_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)



idre_combined_data$källa <- factor(idre_combined_data$källa, 
                                    levels = c("SMHI", "YR", "Observation"))

ggplot(idre_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("idre_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)
#### IDRE VIND ####
# felmått 
fel_vind_smhi <- smhi_idre_df$vind - obs_idre_df$vind
fel_vind_yr <- yr_idre_df$vind - obs_idre_df$vind
#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

idre_combined_data$källa <- factor(idre_combined_data$källa, 
                                    levels = c("SMHI", "YR", "Observation"))
ggplot(idre_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("idre_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### SVENSKA HÖGARNA TEMP ####
svenskahogarna_obs <- svenskahogarna_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_svenskahogarna_df <- data.frame(
  timestamp = smhi_svenskahogarna$forecast_time_utc,
  temperatur = smhi_svenskahogarna$temperature_C,
  vind = smhi_svenskahogarna$wind_speed_ms,
  riktning = smhi_svenskahogarna$wind_direction_deg,
  källa = "SMHI"
)
yr_svenskahogarna_df <- data.frame(
  timestamp = yr_svenskahogarna$forecast_time_utc,
  temperatur = yr_svenskahogarna$temperature_C,
  vind = yr_svenskahogarna$wind_speed_ms,
  riktning = yr_svenskahogarna$wind_direction_deg,
  källa = "YR"
)

obs_svenskahogarna_df <- data.frame(
  timestamp = svenskahogarna_obs$timestamp,
  temperatur = svenskahogarna_obs$Lufttemperatur,
  vind = svenskahogarna_obs$Vindriktning,
  riktning = svenskahogarna_obs$Vindhastighet,
  källa = "Observation"
)
svenskahogarna_combined_data <- bind_rows(smhi_svenskahogarna_df,
                                          yr_svenskahogarna_df, 
                                          obs_svenskahogarna_df)

### FELMÅTT 
fel_temp_smhi <- smhi_svenskahogarna_df$temperatur - obs_svenskahogarna_df$temperatur
fel_temp_yr <- yr_svenskahogarna_df$temperatur - obs_svenskahogarna_df$temperatur


# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

bias_smhi5 <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr5 <- mean(fel_temp_yr, na.rm = TRUE)
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### SVENSKA HÖGARNA VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_svenskahogarna_df$riktning
pred_yr <- yr_svenskahogarna_df$riktning
obs  <- obs_svenskahogarna_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_svenskahogarna_df$temperatur - obs_svenskahogarna_df$temperatur
e_temp_yr <- yr_svenskahogarna_df$temperatur - obs_svenskahogarna_df$temperatur


# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

d <- abs(e_smhi_clean) - abs(e_yr_clean)
d_bar <- mean(d)
fit <- lm(d ~ 1)

se_dbar <- sqrt(
  NeweyWest(fit, lag = 23, prewhite = FALSE, adjust = TRUE)[1,1]
)

se_dbar
alpha <- 0.05
zcrit <- qnorm(1 - alpha/2)

MDE <- zcrit * se_dbar
MDE
data.frame(
  d_bar   = d_bar,
  MDE     = MDE
)

svenskahogarna_combined_data$källa <- factor(svenskahogarna_combined_data$källa, 
                                   levels = c("SMHI", "YR", "Observation"))

ggplot(svenskahogarna_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("svenskahogarna_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)
#### SVENSKA HÖGARNA VIND ####
# felmått 
fel_vind_smhi <- smhi_svenskahogarna_df$vind - obs_svenskahogarna_df$vind
fel_vind_yr <- yr_svenskahogarna_df$vind - obs_svenskahogarna_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(svenskahogarna_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("svenskahogarna_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### FÅRÖ SUND TEMP ####
faro_obs <- faro_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_faro_df <- data.frame(
  timestamp = smhi_faro$forecast_time_utc,
  temperatur = smhi_faro$temperature_C,
  vind = smhi_faro$wind_speed_ms,
  riktning = smhi_faro$wind_direction_deg,
  källa = "SMHI"
)
yr_faro_df <- data.frame(
  timestamp = yr_faro$forecast_time_utc,
  temperatur = yr_faro$temperature_C,
  vind = yr_faro$wind_speed_ms,
  riktning = yr_faro$wind_direction_deg,
  källa = "YR"
)

obs_faro_df <- data.frame(
  timestamp = faro_obs$timestamp,
  temperatur = faro_obs$Lufttemperatur,
  vind = faro_obs$Vindriktning,
  riktning = faro_obs$Vindhastighet,
  källa = "Observation"
)
faro_combined_data <- bind_rows(smhi_faro_df,
                                          yr_faro_df, 
                                          obs_faro_df)

### FELMÅTT 
fel_temp_smhi <- smhi_faro_df$temperatur - obs_faro_df$temperatur
fel_temp_yr <- yr_faro_df$temperatur - obs_faro_df$temperatur


# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


#### FÅRÖ VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_faro_df$riktning
pred_yr <- yr_faro_df$riktning
obs  <- obs_faro_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_faro_df$temperatur - obs_faro_df$temperatur
e_temp_yr <- yr_faro_df$temperatur - obs_faro_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

d <- abs(e_smhi_clean) - abs(e_yr_clean)
d_bar <- mean(d)
fit <- lm(d ~ 1)

se_dbar <- sqrt(
  NeweyWest(fit, lag = 23, prewhite = FALSE, adjust = TRUE)[1,1]
)

se_dbar
alpha <- 0.05
zcrit <- qnorm(1 - alpha/2)

MDE <- zcrit * se_dbar
MDE
data.frame(
  d_bar   = d_bar,
  MDE     = MDE
)


faro_combined_data$källa <- factor(svenskahogarna_combined_data$källa, 
                                             levels = c("SMHI", "YR", "Observation"))

ggplot(faro_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("faro_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)
#### FÅRÖ SUND VIND ####
# felmått 
fel_vind_smhi <- smhi_faro_df$vind - obs_faro_df$vind
fel_vind_yr <- yr_faro_df$vind - obs_faro_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(faro_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("faro_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


#### STORLIEN TEMP ####
storlien_obs <- storlien_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_storlien_df <- data.frame(
  timestamp = smhi_storlien$forecast_time_utc,
  temperatur = smhi_storlien$temperature_C,
  vind = smhi_storlien$wind_speed_ms,
  riktning = smhi_storlien$wind_direction_deg,
  källa = "SMHI"
)
yr_storlien_df <- data.frame(
  timestamp = yr_storlien$forecast_time_utc,
  temperatur = yr_storlien$temperature_C,
  vind = yr_storlien$wind_speed_ms,
  riktning = yr_storlien$wind_direction_deg,
  källa = "YR"
)

obs_storlien_df <- data.frame(
  timestamp = storlien_obs$timestamp,
  temperatur = storlien_obs$Lufttemperatur,
  vind = storlien_obs$Vindriktning,
  riktning = storlien_obs$Vindhastighet,
  källa = "Observation"
)
storlien_combined_data <- bind_rows(smhi_storlien_df,
                                yr_storlien_df, 
                                obs_storlien_df)

### FELMÅTT 
fel_temp_smhi <- smhi_storlien_df$temperatur - obs_storlien_df$temperatur
fel_temp_yr <- yr_storlien_df$temperatur - obs_storlien_df$temperatur


# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### STORLIEN VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_storlien_df$riktning
pred_yr <- yr_storlien_df$riktning
obs  <- obs_storlien_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_storlien_df$temperatur - obs_storlien_df$temperatur
e_temp_yr <- yr_storlien_df$temperatur - obs_storlien_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

storlien_combined_data$källa <- factor(storlien_combined_data$källa, 
                                   levels = c("SMHI", "YR", "Observation"))

ggplot(storlien_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("storlien_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)
#### STORLIEN VIND ####
# felmått 
fel_vind_smhi <- smhi_storlien_df$vind - obs_storlien_df$vind
fel_vind_yr <- yr_storlien_df$vind - obs_storlien_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(storlien_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("storlien_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


#### KATTERJÅKK TEMP ####
katterjakk_obs <- katterjakk_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_katterjakk_df <- data.frame(
  timestamp = smhi_katterjakk$forecast_time_utc,
  temperatur = smhi_katterjakk$temperature_C,
  vind = smhi_katterjakk$wind_speed_ms,
  riktning = smhi_katterjakk$wind_direction_deg,
  källa = "SMHI"
)
yr_katterjakk_df <- data.frame(
  timestamp = yr_katterjakk$forecast_time_utc,
  temperatur = yr_katterjakk$temperature_C,
  vind = yr_katterjakk$wind_speed_ms,
  riktning = yr_katterjakk$wind_direction_deg,
  källa = "YR"
)

obs_katterjakk_df <- data.frame(
  timestamp = katterjakk_obs$timestamp,
  temperatur = katterjakk_obs$Lufttemperatur,
  vind = katterjakk_obs$Vindriktning,
  riktning = katterjakk_obs$Vindhastighet,
  källa = "Observation"
)
katterjakk_combined_data <- bind_rows(smhi_katterjakk_df,
                                    yr_katterjakk_df, 
                                    obs_katterjakk_df)

### FELMÅTT 
fel_temp_smhi <- smhi_katterjakk_df$temperatur - obs_katterjakk_df$temperatur
fel_temp_yr <- yr_katterjakk_df$temperatur - obs_katterjakk_df$temperatur


# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### KATTERJÅKK VINDRIKTNING FELMÅTT ####

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_katterjakk_df$riktning
pred_yr <- yr_katterjakk_df$riktning
obs  <- obs_katterjakk_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_katterjakk_df$temperatur - obs_katterjakk_df$temperatur
e_temp_yr <- yr_katterjakk_df$temperatur - obs_katterjakk_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

d <- abs(e_smhi_clean) - abs(e_yr_clean)
d_bar <- mean(d)
fit <- lm(d ~ 1)

se_dbar <- sqrt(
  NeweyWest(fit, lag = 23, prewhite = FALSE, adjust = TRUE)[1,1]
)

se_dbar
alpha <- 0.05
zcrit <- qnorm(1 - alpha/2)

MDE <- zcrit * se_dbar
MDE
data.frame(
  d_bar   = d_bar,
  MDE     = MDE
)


katterjakk_combined_data$källa <- factor(katterjakk_combined_data$källa, 
                                       levels = c("SMHI", "YR", "Observation"))

ggplot(katterjakk_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("katterjakk_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)
#### KATTERJÅKK VIND ####
# felmått 
fel_vind_smhi <- smhi_katterjakk_df$vind - obs_katterjakk_df$vind
fel_vind_yr <- yr_katterjakk_df$vind - obs_katterjakk_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(katterjakk_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("katterjakk_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)



#### HAPARANDA ####
haparanda_obs <- haparanda_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_haparanda_df <- data.frame(
  timestamp = smhi_haparanda$forecast_time_utc,
  temperatur = smhi_haparanda$temperature_C,
  vind = smhi_haparanda$wind_speed_ms,
  riktning = smhi_haparanda$wind_direction_deg,
  källa = "SMHI"
)
yr_haparanda_df <- data.frame(
  timestamp = yr_haparanda$forecast_time_utc,
  temperatur = yr_haparanda$temperature_C,
  vind = yr_haparanda$wind_speed_ms,
  riktning = yr_haparanda$wind_direction_deg,
  källa = "YR"
)

obs_haparanda_df <- data.frame(
  timestamp = haparanda_obs$timestamp,
  temperatur = haparanda_obs$Lufttemperatur,
  vind = haparanda_obs$Vindriktning,
  riktning = haparanda_obs$Vindhastighet,
  källa = "Observation"
)
haparanda_combined_data <- bind_rows(smhi_haparanda_df,
                                      yr_haparanda_df, 
                                      obs_haparanda_df)

### FELMÅTT 
fel_temp_smhi <- smhi_haparanda_df$temperatur - obs_haparanda_df$temperatur
fel_temp_yr <- yr_haparanda_df$temperatur - obs_haparanda_df$temperatur
# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### HAPARANDA VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_haparanda_df$riktning
pred_yr <- yr_haparanda_df$riktning
obs  <- obs_haparanda_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_haparanda_df$temperatur - obs_haparanda_df$temperatur
e_temp_yr <- yr_haparanda_df$temperatur - obs_haparanda_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)
d <- abs(e_smhi_clean) - abs(e_yr_clean)
d_bar <- mean(d)
fit <- lm(d ~ 1)

se_dbar <- sqrt(
  NeweyWest(fit, lag = 23, prewhite = FALSE, adjust = TRUE)[1,1]
)

se_dbar
alpha <- 0.05
zcrit <- qnorm(1 - alpha/2)

MDE <- zcrit * se_dbar
MDE
data.frame(
  d_bar   = d_bar,
  MDE     = MDE
)

haparanda_combined_data$källa <- factor(haparanda_combined_data$källa, 
                                         levels = c("SMHI", "YR", "Observation"))

ggplot(haparanda_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("haparanda_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### HAPARANDA VIND ####
# felmått 
fel_vind_smhi <- smhi_haparanda_df$vind - obs_haparanda_df$vind
fel_vind_yr <- yr_haparanda_df$vind - obs_haparanda_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(haparanda_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("haparanda_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


#### VINGA TEMP ####
vinga_obs <- vinga_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_vinga_df <- data.frame(
  timestamp = smhi_vinga$forecast_time_utc,
  temperatur = smhi_vinga$temperature_C,
  vind = smhi_vinga$wind_speed_ms,
  riktning = smhi_vinga$wind_direction_deg,
  källa = "SMHI"
)
yr_vinga_df <- data.frame(
  timestamp = yr_vinga$forecast_time_utc,
  temperatur = yr_vinga$temperature_C,
  vind = yr_vinga$wind_speed_ms,
  riktning = yr_vinga$wind_direction_deg,
  källa = "YR"
)

obs_vinga_df <- data.frame(
  timestamp = vinga_obs$timestamp,
  temperatur = vinga_obs$Lufttemperatur,
  vind = vinga_obs$Vindriktning,
  riktning = vinga_obs$Vindhastighet,
  källa = "Observation"
)
vinga_combined_data <- bind_rows(smhi_vinga_df,
                                     yr_vinga_df, 
                                     obs_vinga_df)

### FELMÅTT 
fel_temp_smhi <- smhi_vinga_df$temperatur - obs_vinga_df$temperatur
fel_temp_yr <- yr_vinga_df$temperatur - obs_vinga_df$temperatur
# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### VINGA VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_vinga_df$riktning
pred_yr <- yr_vinga_df$riktning
obs  <- obs_vinga_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_vinga_df$temperatur - obs_vinga_df$temperatur
e_temp_yr <- yr_vinga_df$temperatur - obs_vinga_df$temperatur

# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

vinga_combined_data$källa <- factor(vinga_combined_data$källa, 
                                        levels = c("SMHI", "YR", "Observation"))

ggplot(vinga_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("vinga_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### VINGA VIND ####
# felmått 
fel_vind_smhi <- smhi_vinga_df$vind - obs_vinga_df$vind
fel_vind_yr <- yr_vinga_df$vind - obs_vinga_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(vinga_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("vinga_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### GÖTEBORG TEMP ####
goteborg_obs <- goteborg_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_goteborg_df <- data.frame(
  timestamp = smhi_goteborg$forecast_time_utc,
  temperatur = smhi_goteborg$temperature_C,
  vind = smhi_goteborg$wind_speed_ms,
  riktning = smhi_goteborg$wind_direction_deg,
  källa = "SMHI"
)
yr_goteborg_df <- data.frame(
  timestamp = yr_goteborg$forecast_time_utc,
  temperatur = yr_goteborg$temperature_C,
  vind = yr_goteborg$wind_speed_ms,
  riktning = yr_goteborg$wind_direction_deg,
  källa = "YR"
)

obs_goteborg_df <- data.frame(
  timestamp = goteborg_obs$timestamp,
  temperatur = goteborg_obs$Lufttemperatur,
  vind = goteborg_obs$Vindriktning,
  riktning = goteborg_obs$Vindhastighet,
  källa = "Observation"
)
goteborg_combined_data <- bind_rows(smhi_goteborg_df,
                                 yr_goteborg_df, 
                                 obs_goteborg_df)

### FELMÅTT 
fel_temp_smhi <- smhi_goteborg_df$temperatur - obs_goteborg_df$temperatur
fel_temp_yr <- yr_goteborg_df$temperatur - obs_goteborg_df$temperatur

# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)
#### GÖTEBORG VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_goteborg_df$riktning
pred_yr <- yr_goteborg_df$riktning
obs  <- obs_goteborg_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#____________


goteborg_obs <- goteborg_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_goteborg_df <- data.frame(
  timestamp = smhi_goteborg$forecast_time_utc,
  temperatur = smhi_goteborg$temperature_C,
  vind = smhi_goteborg$wind_speed_ms,
  riktning = smhi_goteborg$wind_direction_deg,
  källa = "SMHI"
)
yr_goteborg_df <- data.frame(
  timestamp = yr_goteborg$forecast_time_utc,
  temperatur = yr_goteborg$temperature_C,
  vind = yr_goteborg$wind_speed_ms,
  riktning = yr_goteborg$wind_direction_deg,
  källa = "YR"
)

obs_goteborg_df <- data.frame(
  timestamp = goteborg_obs$timestamp,
  temperatur = goteborg_obs$Lufttemperatur,
  vind = goteborg_obs$Vindriktning,
  riktning = goteborg_obs$Vindhastighet,
  källa = "Observation"
)
goteborg_combined_data <- bind_rows(smhi_goteborg_df,
                                 yr_goteborg_df, 
                                 obs_goteborg_df)

### FELMÅTT 
fel_temp_smhi <- smhi_goteborg_df$temperatur - obs_goteborg_df$temperatur
fel_temp_yr <- yr_goteborg_df$temperatur - obs_goteborg_df$temperatur

# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_goteborg_df$temperatur - obs_goteborg_df$temperatur
e_temp_yr <- yr_goteborg_df$temperatur - obs_goteborg_df$temperatur


# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

goteborg_combined_data$källa <- factor(goteborg_combined_data$källa, 
                                    levels = c("SMHI", "YR", "Observation"))

ggplot(goteborg_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("goteborg_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### GÖTEBORG VIND ####
# felmått 
fel_vind_smhi <- smhi_goteborg_df$vind - obs_goteborg_df$vind
fel_vind_yr <- yr_goteborg_df$vind - obs_goteborg_df$vind
#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(goteborg_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("goteborg_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### MÅSESKÄR TEMP ####
maseskar_obs <- maseskar_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_maseskar_df <- data.frame(
  timestamp = smhi_maseskar$forecast_time_utc,
  temperatur = smhi_maseskar$temperature_C,
  vind = smhi_maseskar$wind_speed_ms,
  riktning = smhi_maseskar$wind_direction_deg,
  källa = "SMHI"
)
yr_maseskar_df <- data.frame(
  timestamp = yr_maseskar$forecast_time_utc,
  temperatur = yr_maseskar$temperature_C,
  vind = yr_maseskar$wind_speed_ms,
  riktning = yr_maseskar$wind_direction_deg,
  källa = "YR"
)

obs_maseskar_df <- data.frame(
  timestamp = maseskar_obs$timestamp,
  temperatur = maseskar_obs$Lufttemperatur,
  vind = maseskar_obs$Vindriktning,
  riktning = maseskar_obs$Vindhastighet,
  källa = "Observation"
)
maseskar_combined_data <- bind_rows(smhi_maseskar_df,
                                    yr_maseskar_df, 
                                    obs_maseskar_df)

### FELMÅTT 
fel_temp_smhi <- smhi_maseskar_df$temperatur - obs_maseskar_df$temperatur
fel_temp_yr <- yr_maseskar_df$temperatur - obs_maseskar_df$temperatur
# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)

#### MÅSESKÄR VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_maseskar_df$riktning
pred_yr <- yr_maseskar_df$riktning
obs  <- obs_maseskar_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_maseskar_df$temperatur - obs_maseskar_df$temperatur
e_temp_yr <- yr_maseskar_df$temperatur - obs_maseskar_df$temperatur


# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

maseskar_combined_data$källa <- factor(maseskar_combined_data$källa, 
                                       levels = c("SMHI", "YR", "Observation"))

ggplot(maseskar_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("maseskar_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


#### MÅSESKÄR VIND ####
# felmått 
fel_vind_smhi <- smhi_maseskar_df$vind - obs_maseskar_df$vind
fel_vind_yr <- yr_maseskar_df$vind - obs_maseskar_df$vind

#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")

# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(maseskar_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("maseskar_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### NORDKOSTER TEMP ####
nordkoster_obs <- nordkoster_obs %>%
  mutate(timestamp = as.POSIXct(paste(Datum, `Tid (UTC)`), format = "%Y-%m-%d %H:%M:%S"))

smhi_nordkoster_df <- data.frame(
  timestamp = smhi_nordkoster$forecast_time_utc,
  temperatur = smhi_nordkoster$temperature_C,
  vind = smhi_nordkoster$wind_speed_ms,
  riktning = smhi_nordkoster$wind_direction_deg,
  källa = "SMHI"
)
yr_nordkoster_df <- data.frame(
  timestamp = yr_nordkoster$forecast_time_utc,
  temperatur = yr_nordkoster$temperature_C,
  vind = yr_nordkoster$wind_speed_ms,
  riktning = yr_nordkoster$wind_direction_deg,
  källa = "YR"
)

obs_nordkoster_df <- data.frame(
  timestamp = nordkoster_obs$timestamp,
  temperatur = nordkoster_obs$Lufttemperatur,
  vind = nordkoster_obs$Vindriktning,
  riktning = nordkoster_obs$Vindhastighet,
  källa = "Observation"
)
nordkoster_combined_data <- bind_rows(smhi_nordkoster_df,
                                    yr_nordkoster_df, 
                                    obs_nordkoster_df)

### FELMÅTT 
fel_temp_smhi <- smhi_nordkoster_df$temperatur - obs_nordkoster_df$temperatur
fel_temp_yr <- yr_nordkoster_df$temperatur - obs_nordkoster_df$temperatur

# INDEX
träff_smhi <- abs(fel_temp_smhi) <= 2
träff_yr <- abs(fel_temp_yr) <= 2
index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_temp_smhi, na.rm = TRUE)
bias_yr <- mean(fel_temp_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_temp_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_temp_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_temp_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_temp_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)
#### NORDKOSTER VINDRIKTNING FELMÅTT

# Cirkulär bias (medelriktat fel)
angle_diff <- function(a, b) {
  diff <- a - b
  diff <- (diff + 180) %% 360 - 180  # mappa till [-180, 180)
  return(diff)
}

pred_smhi <- smhi_nordkoster_df$riktning
pred_yr <- yr_nordkoster_df$riktning
obs  <- obs_nordkoster_df$riktning

diff_angles_smhi <- angle_diff(pred_smhi, obs)
diff_angles_yr <- angle_diff(pred_yr, obs)

# BIAS 
bias_angle_smhi <- mean(diff_angles_smhi, na.rm = TRUE)
bias_angle_yr <- mean(diff_angles_yr, na.rm = TRUE)

# MAAE (mean absolute angular error)
maae_smhi <- mean(abs(diff_angles_smhi), na.rm = TRUE)
maae_yr <- mean(abs(diff_angles_yr), na.rm = TRUE)

# RMSE (Root Mean Squared Angular Error)
rmse_smhi <- sqrt(mean(diff_angles_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(diff_angles_yr^2, na.rm = TRUE))

felmått <- round(cbind(bias_angle_smhi, bias_angle_yr, 
                       maae_smhi, maae_yr, 
                       rmse_smhi, rmse_yr), digits = 4)
print(felmått)

# DM TEST ----------------------------------------------------------------------
# prognosfel
e_temp_smhi <- smhi_nordkoster_df$temperatur - obs_nordkoster_df$temperatur
e_temp_yr <- yr_nordkoster_df$temperatur - obs_nordkoster_df$temperatur


# 1. Skapa en logisk vektor som hittar rader där ingen av serierna har NA
valid_indices <- !is.na(e_temp_smhi) & !is.na(e_temp_yr)
e_smhi_clean <- e_temp_smhi[valid_indices]
e_yr_clean <- e_temp_yr[valid_indices]

# kvadrerade fel
dm_result1 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 2)

# absoluta fel
dm_result2 <- dm.test(e_smhi_clean, e_yr_clean, 
                      alternative = "two.sided", h = 24, power = 1)
print(dm_result1)
print(dm_result2)

nordkoster_combined_data$källa <- factor(nordkoster_combined_data$källa, 
                                       levels = c("SMHI", "YR", "Observation"))

ggplot(nordkoster_combined_data, aes(x = timestamp, y = temperatur)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad temperatur")
  ) +
  
  labs(
    x = "Datum", y = "Temperatur (°C)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("nordkoster_temperatur_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


#### NORDKOSTER VIND ####
# felmått 
fel_vind_smhi <- smhi_nordkoster_df$vind - obs_nordkoster_df$vind
fel_vind_yr <- yr_nordkoster_df$vind - obs_nordkoster_df$vind
#INDEX
träff_smhi <- abs(fel_vind_smhi) <= 2
träff_yr <- abs(fel_vind_yr) <= 2

index_smhi <- mean(träff_smhi, na.rm = TRUE)
index_yr <- mean(träff_yr, na.rm = TRUE)
cat("SMHI träffindex:", round(index_smhi * 100, 1), "%\n")
cat("YR träffindex:", round(index_yr * 100, 1), "%\n")
# Felmått
bias_smhi <- mean(fel_vind_smhi, na.rm = TRUE)
bias_yr <- mean(fel_vind_yr, na.rm = TRUE)

mae_smhi <- mean(abs(fel_vind_smhi), na.rm = TRUE)
mae_yr <- mean(abs(fel_vind_yr), na.rm = TRUE)

rmse_smhi <- sqrt(mean(fel_vind_smhi^2, na.rm = TRUE))
rmse_yr <- sqrt(mean(fel_vind_yr^2, na.rm = TRUE))
felmått <- round(cbind(bias_smhi, bias_yr, mae_smhi, mae_yr, rmse_smhi, rmse_yr), digits = 4)
print(felmått)


ggplot(nordkoster_combined_data, aes(x = timestamp, y = vind)) +
  geom_line(aes(color = källa, linetype = källa), size = 0.5) +
  
  scale_color_manual(
    values = c("SMHI" = "#007FFF", "YR" = "#FF7F00", "Observation" = "black"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  scale_linetype_manual(
    values = c("SMHI" = "solid", "YR" = "solid", "Observation" = "dashed"),
    labels = c("SMHI", "YR", "Observerad vindhastighet")
  ) +
  
  labs(
    x = "Datum", y = "Vindhastighet (m/s)"
  ) +
  
  scale_x_datetime(date_breaks = "3 days", date_labels = "%b %d", 
                   expand = expansion(mult = c(0.01, 0.01))) +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "bottom",   
    legend.background = element_rect(fill = "white", color = "grey80"),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(size = 11),  # X-axelns rubrik (Datum)
    axis.title.y = element_text(size = 11),  # Y-axelns rubrik (Temperatur)
    axis.text.y  = element_text(size = 10)   # Temperaturskala
  )


ggsave("nordkoster_vind_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)


  


#### TEMPERATUR BIAS BERÄKNING ####
bias_smhi_tot <- c(0.0316, -0.2908, -0.0315, -0.1168,  0.6273, -4.9773, 
              0.1989, -0.5112, 0.222, -0.1793, 0.5227, 0.2182, 0.1514)
bias_yr_tot <-  c(0.3864, 0.1349, 0.2185, 0.0426, 0.971, -4.2133, 0.3164, 
             -0.1588, 0.2955, 0.1111, 0.2108, -0.0266, 0.1209)
t_test_bias <- t.test(bias_smhi_tot, bias_yr_tot, paired = TRUE)
print(t_test_bias)

mean(bias_smhi_tot)
sd(bias_smhi_tot)
hist(bias_smhi_tot, plot = TRUE)

mean(bias_yr_tot)
sd(bias_yr_tot)
hist(bias_yr_tot)

stationer <- c("Stockholm","Göteborg", "Malmö", "Uppsala","Haparanda", "Katterjåkk",
               "Idre Fjäll","Storlien-Storvallen", "Svenska Högarna","Fårösund",  
               "Nordkoster",  "Vinga", "Måseskär")
# Skapa dataframe för ggplot
bias_df <- tibble::tibble(
  Station = rep(stationer, times = 2),
  Bias = c(bias_smhi_tot, bias_yr_tot),
  Källa = rep(c("SMHI", "YR"), each = length(stationer))
)


ggplot(bias_df, aes(x = Station, y = Bias, fill = Källa)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.8), width = 0.6) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_text(aes(label = round(Bias, 2)), 
            vjust = ifelse(bias_df$Bias >= 0, -0.5, 1.2),
            size = 3, position = position_dodge(0.8)) +
  scale_fill_manual(values = c("SMHI" = "#007FFF", "YR" = "#FF7F00")) +
  labs(
    x = "Station", 
    y = "Bias (°C)", 
    fill = "Källa"
  ) +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), 
        legend.position = "bottom",   
        legend.background = element_rect(fill = "white", color = "grey80"),
        legend.title = element_blank(),
        legend.text = element_text(size = 8)
  )

ggsave("temperaturbias_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### VINDHASTIGHET BIAS BERÄKNING ####

bias_smhi_vind_tot <- c(0.6644, 1.5909, 2.1151, 1.321, 1.913, 0.8447, -2.5909,
                        2.519, 0.3053, -0.8675, 0.0636, -0.1765, 0.073)

bias_yr_vind_tot <- c(0.7915, 1.7923, 2.1029, 1.2993, 1.666, 0.3657, -1.9779, 
                      2.3125, 0.272, -0.3584, 0.2555, -0.1287, 0.0395)
# Skapa dataframe för ggplot
bias_vind_df <- tibble::tibble(
  Station = rep(stationer, times = 2),
  Bias = c(bias_smhi_vind_tot, bias_yr_vind_tot),
  Källa = rep(c("SMHI", "YR"), each = length(stationer))
)


ggplot(bias_vind_df, aes(x = Station, y = Bias, fill = Källa)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.8), width = 0.6) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_text(aes(label = round(Bias, 2)), 
            vjust = ifelse(bias_vind_df$Bias >= 0, -0.5, 1.2),
            size = 3, position = position_dodge(0.8)) +
  scale_fill_manual(values = c("SMHI" = "#007FFF", "YR" = "#FF7F00")) +
  labs(
    x = "Station", 
    y = "Bias (m/s)", 
    fill = "Källa"
  ) +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), 
        legend.position = "bottom",   
        legend.background = element_rect(fill = "white", color = "grey80"),
        legend.title = element_blank(),
        legend.text = element_text(size = 8)
  )

ggsave("vindbias_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)

#### VINDRIKTNING BIAS BERÄKNING ####
bias_smhi_vinddir_tot <- c(10.5141, 9.7185, 4.9916, 11.5063, -0.2983, -13.8165, 
                        -12.6064, -0.2731, 6.1078, 4.2185, 3.0966, -0.5728, 1.9902)

bias_yr_vinddir_tot <- c(13.431, 6.091, 3.1681, 14.7955, 6.7661, -17.3908, -17.0882, 
                      -4.3697, 10.0364, 7.6134, -1.0196, -3.0728, -2.2199)
# Skapa dataframe för ggplot
bias_vind_df <- tibble::tibble(
  Station = rep(stationer, times = 2),
  Bias = c(bias_smhi_vinddir_tot, bias_yr_vinddir_tot),
  Källa = rep(c("SMHI", "YR"), each = length(stationer))
)


ggplot(bias_vind_df, aes(x = Station, y = Bias, fill = Källa)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.8), width = 0.6) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_text(aes(label = round(Bias, 2)), 
            vjust = ifelse(bias_vind_df$Bias >= 0, -0.5, 1.2),
            size = 3, position = position_dodge(0.8)) +
  scale_fill_manual(values = c("SMHI" = "#007FFF", "YR" = "#FF7F00")) +
  labs(
    x = "Station", 
    y = "Bias (grader)", 
    fill = "Källa"
  ) +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), 
        legend.position = "bottom",   
        legend.background = element_rect(fill = "white", color = "grey80"),
        legend.title = element_blank(),
        legend.text = element_text(size = 8)
  )

ggsave("vinddirbias_plot.png", width = 6.3, height = 4.5, units = "in", dpi = 300)
#### MEDEL MÅTT FELMÅTT####
#### TEMPERATUR
df <- data.frame(
  Station = c("Stockholm", "Göteborg", "Malmö", "Uppsala", "Haparanda",
              "Katterjåkk", "Idre Fjäll", "Storlien-Storvallen", "Svenska Högarna",
              "Fårösund", "Nordkoster", "Vinga", "Måseskär"),
  
  Bias_SMHI = c(0.0316, -0.2908, -0.0315, -0.1168, 0.6273, -4.9773,
                0.1989, -0.5112, 0.2220, -0.1793, 0.5227, 0.2182, 0.1514),
  
  Bias_YR = c(0.3864, 0.1349, 0.2185, 0.0426, 0.971, -4.2133,
              0.3164, -0.1588, 0.2955, 0.1111, 0.2108, -0.0266, 0.1209),
  
  MAE_SMHI = c(0.8269, 0.6095, 0.7307, 0.8552, 1.3225, 5.4742,
               1.0529, 1.3728, 0.4332, 0.5174, 0.6796, 0.5986, 0.5794),
  
  MAE_YR = c(0.9208, 0.5450, 0.6706, 0.9933, 1.6402, 4.8609,
             0.9085, 1.3190, 0.4779, 0.5368, 0.6147, 0.5207, 0.6108),
  
  RMSE_SMHI = c(1.1097, 0.7869, 1.0898, 1.046, 1.9439, 6.9284,
                1.3777, 1.8733, 0.5945, 0.7064, 0.9833, 0.8084, 0.8182),
  
  RMSE_YR = c(1.3589, 0.8011, 1.0358, 1.276, 2.4109, 6.3479,
              1.1546, 1.7888, 0.6291, 0.7141, 0.8927, 0.7111, 0.8991)
)

# Räkna ut medelvärden
means <- colMeans(df[, -1])  # uteslut 'Station'-kolumnen

# Visa medelvärden
print(round(means, 4))