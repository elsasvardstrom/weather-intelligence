#!/usr/bin/env python3
import os
from datetime import datetime, timedelta, timezone
from dateutil import tz
import requests
import pandas as pd

# ------------------------------------
# INSTÄLLNINGAR
# ------------------------------------
USER_AGENT = "elsa-weather-study/1.0 (contact: din.email@exempel.se)"   # BYT till din mail

RUN_TIME_TZ = "Europe/Stockholm"

LOCATIONS = [
    {"name": "Stockholm Bromma flygplats (97200)", "lat": 59.3537, "lon": 17.9513},
    {"name": "Uppsala Aut (97510)",      "lat": 59.8471, "lon": 17.6320},
    {"name": "Malmö A (52350)",          "lat": 55.5715, "lon": 13.0708},
    {"name": "Idre Fjäll (112540)",      "lat": 61.8897, "lon": 12.8525},
    {"name": "Svenska Högarna (99280)",  "lat": 59.4423, "lon": 19.5022},
    {"name": "Fårösund Ar A (78550)",    "lat": 57.9165, "lon": 18.9533},
    {"name": "Storlien-Storvallen A (132170)", "lat": 63.2826, "lon": 12.1218},
    {"name": "Katterjåkk A (188850)", "lat": 68.4202, "lon": 18.1680},
    {"name": "Haparanda A (163960)",  "lat": 65.8237, "lon": 24.1112},
    {"name": "Vinga A (71380)",      "lat": 57.6322, "lon": 11.6048},
    {"name": "Göteborg A (71420)",  "lat": 57.7156, "lon": 11.9924},
    {"name": "Måseskär A (81050)",    "lat": 58.0937, "lon": 11.3312},
    {"name": "Nordkoster A (81540)",    "lat": 58.8920, "lon": 11.0038}, 
    {"name": "Karlsborg (84310)",    "lat": 62.4494, "lon": 14.5070},
    {"name": "Tännäs A (122260)",    "lat": 57.9165, "lon": 12.6676},
]

OUTDIR = "data"
os.makedirs(OUTDIR, exist_ok=True)


# ------------------------------------
# HJÄLPFUNKTIONER
# ------------------------------------
def now_local_iso():
    tzinfo = tz.gettz(RUN_TIME_TZ)
    return datetime.now(tzinfo).isoformat(timespec="seconds")

def to_utc(dt_str):
    return datetime.fromisoformat(dt_str.replace("Z", "+00:00")).astimezone(timezone.utc)

def within_next_24h(iso_time_utc):
    t = to_utc(iso_time_utc)
    now = datetime.now(timezone.utc)
    return now <= t <= (now + timedelta(hours=24))


# ------------------------------------
# 1) YR / MET Norway
# ------------------------------------
# Temperatur: instant.details.air_temperature
# Vindstyrka: instant.details.wind_speed
# Vindriktning: instant.details.wind_from_direction

def fetch_yr(lat, lon):
    url = "https://api.met.no/weatherapi/locationforecast/2.0/compact"
    headers = {"User-Agent": USER_AGENT, "Accept": "application/json"}

    r = requests.get(url, params={"lat": lat, "lon": lon}, headers=headers, timeout=30)
    r.raise_for_status()
    data = r.json()

    rows = []
    for ts in data["properties"]["timeseries"]:
        t_iso = ts["time"]
        if not within_next_24h(t_iso):
            continue
        
        det = ts["data"]["instant"]["details"]

        rows.append({
            "provider": "YR",
            "forecast_time_utc": to_utc(t_iso).isoformat(timespec="seconds"),
            "temperature_C": det.get("air_temperature"),
            "wind_speed_ms": det.get("wind_speed"),
            "wind_direction_deg": det.get("wind_from_direction"),
        })
    return rows


# ------------------------------------
# 2) SMHI PMP3g
# ------------------------------------
# Temperatur: parameter "t"
# Vindstyrka: "ws"
# Vindriktning: "wd"

def fetch_smhi(lat, lon):
    url = f"https://opendata-download-metfcst.smhi.se/api/category/pmp3g/version/2/geotype/point/lon/{lon}/lat/{lat}/data.json"
    r = requests.get(url, timeout=30)
    r.raise_for_status()
    data = r.json()

    rows = []
    for ts in data["timeSeries"]:
        t_iso = ts["validTime"]
        if not within_next_24h(t_iso):
            continue

        params = {p["name"]: p["values"][0] for p in ts["parameters"]}

        rows.append({
            "provider": "SMHI",
            "forecast_time_utc": to_utc(t_iso).isoformat(timespec="seconds"),
            "temperature_C": params.get("t"),
            "wind_speed_ms": params.get("ws"),
            "wind_direction_deg": params.get("wd"),
        })
    return rows



# ------------------------------------
# HUVUDFUNKTION
# ------------------------------------
def main():
    collected_at = now_local_iso()
    all_rows = []
    rows_smhi = []
    rows_yr = []

    for loc in LOCATIONS:
        name, lat, lon = loc["name"], loc["lat"], loc["lon"]

        # YR
        try:
            for r in fetch_yr(lat, lon):
                r.update({"location": name, "lat": lat, "lon": lon, "collected_at": collected_at})
                all_rows.append(r)
                rows_yr.append(r)
        except Exception as e:
            print("YR fail:", name, e)

        # SMHI
        try:
            for r in fetch_smhi(lat, lon):
                r.update({"location": name, "lat": lat, "lon": lon, "collected_at": collected_at})
                all_rows.append(r)
                rows_smhi.append(r)
        except Exception as e:
            print("SMHI fail:", name, e)


    if not all_rows:
        print("Inget data hämtats.")
        return


    # Filnamn
    ts = datetime.now(tz=tz.gettz(RUN_TIME_TZ)).strftime("%Y%m%d_%H%M")
    COL_ORDER = [
    "provider",
    "forecast_time_utc",
    "temperature_C",
    "wind_speed_ms",
    "wind_direction_deg", 
    "location",
    "lat",
    "lon",
    "collected_at"
]
    df_yr = pd.DataFrame(rows_yr)[COL_ORDER]
    df_smhi = pd.DataFrame(rows_smhi)[COL_ORDER]
    df_yr.to_csv(os.path.join(OUTDIR, f"YR_{ts}.csv"), index=False)
    df_smhi.to_csv(os.path.join(OUTDIR, f"SMHI_{ts}.csv"), index=False)
    print("Skapade filer:")
    print(f" - YR_{ts}.csv")
    print(f" - SMHI_{ts}.csv")
    print(f" - OpenMeteo_{ts}.csv")

if __name__ == "__main__":
    main()

# cd Desktop/weather-study
# pwd
# python3 fetch_weather.py
