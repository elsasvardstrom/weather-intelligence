library(tidyverse)
library(lubridate)
library(dplyr)
library(tidyr)
library(readr)
setwd("~/Desktop/weather-study/data")
foros <- read_csv("SMHI_20251111_1800.csv")
foroy <- read_csv("YR_20251111_1800.csv")
obs <- read.csv("real1csv.csv", sep = ";", dec = ",")
obs <- obs[-nrow(obs), ]
obs <- obs |>
  mutate(forecast_time_utc = as.POSIXct(forecast_time_utc,
                                        tz = "UTC"))
smhi <- read_csv("SMHI_20251112_1516.csv")
yr <- read_csv("YR_20251112_1516.csv")
open <- read_csv("OpenMeteo_20251112_1516.csv")
smhi_foro <- foros %>%
  filter(location == "Fårösund") %>%
  select(forecast_time_utc, temperature_C)
View(obs)
str(obs)
str(smhi_foro)
yr_foro <- foroy %>%
  filter(location == "Fårösund") %>%
  select(forecast_time_utc, temperature_C)
smhi_foro <- smhi_foro %>% mutate(source = "SMHI")
yr_foro   <- yr_foro   %>% mutate(source = "YR")
obs       <- obs       %>% mutate(source = "Observation")


# Slå ihop alla tre
combined <- bind_rows(smhi_foro, yr_foro, obs)
ggplot(combined, aes(x = forecast_time_utc,
                     y = temperature_C,
                     color = source,
                     linetype = source)) +
  geom_line(size = 1) +
  scale_linetype_manual(values = c(
    "Observation" = "solid",
    "SMHI"        = "dashed",
    "YR"          = "dashed"
  )) +
  labs(
    title = "Jämförelse av timvisa temperaturprognoser - Fårösund",
    x = "Prognos tid (UTC)",
    y = "Temperatur (°C)",
    color = "Källa",
    linetype = "Källa"
  ) +
  theme_minimal()
ggplot(combined, aes(x = forecast_time_utc, 
                     y = temperature_C,
                     color = source)) +
  geom_line(size = 1) +
  labs(
    title = "Jämförelse av timvisa temperaturprognoser - Fårösund",
    x = "Prognos tid (UTC)",
    y = "Temperatur (°C)",
    color = "Källa"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14)
  )
wide <- combined %>%
  select(forecast_time_utc, source, temperature_C) %>%
  pivot_wider(
    names_from = source,
    values_from = temperature_C
  )
mae_smhi <- mean(abs(wide$SMHI - wide$Observation), na.rm = TRUE)
mae_yr   <- mean(abs(wide$YR   - wide$Observation), na.rm = TRUE)

mae_smhi
mae_yr

rmse_smhi <- sqrt(mean((wide$SMHI - wide$Observation)^2, na.rm = TRUE))
rmse_yr   <- sqrt(mean((wide$YR   - wide$Observation)^2, na.rm = TRUE))

rmse_smhi
rmse_yr

wide2 <- wide %>%
  mutate(
    winner = ifelse(abs(SMHI - Observation) < abs(YR - Observation),
                    "SMHI", "YR")
  )

ggplot(wide2, aes(x = forecast_time_utc, y = Observation)) +
  geom_point(aes(color = winner), size = 4) +
  labs(
    title = "Vilken modell är närmast observationerna per timme?",
    x = "Tid (UTC)",
    y = "Observation (°C)",
    color = "Närmast"
  ) +
  theme_minimal()

ggplot(combined, aes(x = forecast_time_utc, y = temperature_C)) +
  geom_line(size = 1) +
  labs(
    title = "Jämförelse av timvisa temperaturprognoser - Fårösund",
    x = "Prognos tid (UTC)",
    y = "Temperatur (°C)",
    color = "Källa"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
  )
ggplot(combined, aes(x = forecast_time_utc, y = wind_speed_ms, color = source)) +
  geom_line(size = 1) +
  labs(
    title = "Jämförelse av vindhastighet - Fårösund",
    x = "Prognos tid (UTC)",
    y = "Vindhastighet (m/s)",
    color = "Källa"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
  )
  

ggplot(combined, aes(x = forecast_time_utc, y = wind_direction_deg, color = source)) +
  geom_line(size = 1) +
  labs(
    title = "Jämförelse av vindriktning - Fårösund",
    x = "Prognos tid (UTC)",
    y = "Vindriktning (grader)",
    color = "Källa"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
  )
?select
glimpse(day1)
unique(day1$provider)
unique(day1$location)
uppsala <- day1 %>% filter(location == "Uppsala Aut (97510)")

ggplot(uppsala, aes(x = forecast_time_utc, y = temperature_C, color = provider)) +
  geom_line(size = 1) +
  labs(
    title = "Temperature forecast comparison – Uppsala",
    x = "Forecast hour (UTC)",
    y = "Temperature (°C)",
    color = "Provider"
  ) +
  theme_minimal()

ggplot(uppsala, aes(x = forecast_time_utc, y = wind_speed_ms, color = provider)) +
  geom_line(size = 1) +
  labs(
    title = "Wind speed forecast comparison – Uppsala",
    x = "Forecast hour (UTC)",
    y = "Wind speed (m/s)",
    color = "Provider"
  ) +
  theme_minimal()
ggplot(uppsala, aes(x = forecast_time_utc, y = wind_direction_deg, color = provider)) +
  geom_line(size = 1) +
  labs(
    title = "Wind direction forecast comparison – Uppsala",
    x = "Forecast hour (UTC)",
    y = "Direction (°)",
    color = "Provider"
  ) +
  theme_minimal()
places <- unique(df$location)

for (p in places) {
  plot_data <- df %>% filter(location == p)
  print(
    ggplot(plot_data, aes(x = forecast_time_utc, y = temperature_C, color = provider)) +
      geom_line(size = 1) +
      labs(
        title = paste("Temperature forecast comparison –", p),
        x = "Forecast hour (UTC)",
        y = "Temperature (°C)",
        color = "Provider"
      ) +
      theme_minimal()
  )
}
ggplot(df, aes(x = forecast_time_utc, y = temperature_C, color = provider)) +
  geom_line() +
  facet_wrap(~ location, scales = "free_y") +
  theme_minimal()

