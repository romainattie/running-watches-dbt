"""Generate the fictional raw exports in raw/.

One invented runner uses a Garmin watch from January to March, then switches to
a Suunto. Same training, two very different files. The seed is fixed, so running
this script again produces exactly the same data.
"""

import json
import random
from datetime import datetime, timedelta
from pathlib import Path

RAW = Path(__file__).resolve().parent.parent / "raw"
START = datetime(2026, 1, 5)  # a Monday
WEEKS = 26
FIRST_SUUNTO_DAY = datetime(2026, 4, 1)  # a Wednesday: that week mixes both watches

# weekday, hour, sport, name, km, pace (s/km), heart rate, share of time in each heart rate zone
SESSIONS = [
    (1, 18, "run", "Easy run", 8, 345, 142, (0.15, 0.65, 0.18, 0.02, 0.0)),
    (3, 18, "run", "Intervals", 10, 305, 161, (0.10, 0.30, 0.20, 0.28, 0.12)),
    (5, 9, "ride", "Bike ride", 35, 135, 128, (0.45, 0.45, 0.10, 0.0, 0.0)),
    (6, 9, "run", "Long run", 15, 355, 146, (0.10, 0.62, 0.25, 0.03, 0.0)),
]


def make_sessions(rng):
    for week in range(WEEKS):
        # Training load: three weeks up, one week easier.
        load = (1 + 0.015 * week) * (0.7 if week % 4 == 3 else 1)
        for weekday, hour, sport, name, km, pace, hr, zones in SESSIONS:
            if rng.random() < 0.06:  # life happens
                continue
            start = START + timedelta(
                weeks=week, days=weekday, hours=hour, minutes=rng.randint(0, 40), seconds=rng.randint(0, 59)
            )
            trail = name == "Long run" and week % 5 == 4
            distance_m = round(km * load * rng.uniform(0.93, 1.07) * 1000, 1)
            pace_s = pace * (1.18 if trail else 1) * (1 - 0.0015 * week) * rng.uniform(0.98, 1.02)
            duration_s = round(distance_m / 1000 * pace_s, 1)
            avg_hr = hr + rng.randint(-4, 4)
            steps_per_min = rng.uniform(166, 176)
            yield {
                "start": start,
                "sport": "trail" if trail else sport,
                "name": "Trail long run" if trail else name,
                "distance_m": distance_m,
                "duration_s": duration_s,
                "avg_hr": avg_hr,
                "max_hr": avg_hr + rng.randint(14, 26),
                "climb_m": round(distance_m / 1000 * (28 if trail else 6) * rng.uniform(0.7, 1.3)),
                "steps_per_min": steps_per_min,
                "stride_m": distance_m / (duration_s / 60 * steps_per_min),
                "zones_s": [round(duration_s * share) for share in zones],
            }


def to_garmin(s, number):
    record = {
        "activityId": 21000000000 + number * 7919,
        "activityName": s["name"],
        "startTimeLocal": s["start"].strftime("%Y-%m-%d %H:%M:%S"),
        "activityType": {"typeKey": {"run": "running", "trail": "trail_running", "ride": "cycling"}[s["sport"]]},
        "distance": s["distance_m"],
        "duration": s["duration_s"],
        "elevationGain": s["climb_m"],
        "averageHR": s["avg_hr"],
        "maxHR": s["max_hr"],
        "averageRunningCadenceInStepsPerMinute": None,
        "avgStrideLength": None,
    }
    if s["sport"] != "ride":
        record["averageRunningCadenceInStepsPerMinute"] = round(s["steps_per_min"], 1)
        record["avgStrideLength"] = round(s["stride_m"] * 100, 1)  # centimetres
    for zone, seconds in enumerate(s["zones_s"], start=1):
        record[f"hrTimeInZone_{zone}"] = seconds
    return record


def to_suunto(s, number):
    record = {
        "id": f"i{88000000 + number * 613}",
        "name": s["name"],
        "start_date_local": s["start"].strftime("%Y-%m-%dT%H:%M:%S"),
        "type": {"run": "Run", "trail": "TrailRun", "ride": "Ride"}[s["sport"]],
        "distance": s["distance_m"],
        "elapsed_time": s["duration_s"],
        "total_elevation_gain": s["climb_m"],
        "average_heartrate": s["avg_hr"],
        "max_heartrate": s["max_hr"],
        "average_cadence": None,
        "average_stride": None,
        "hr_zone_times": s["zones_s"],
    }
    if s["sport"] != "ride":
        record["average_cadence"] = round(s["steps_per_min"] / 2, 1)  # one foot only
        record["average_stride"] = round(s["stride_m"], 3)  # metres
    return record


def write(name, records):
    lines = ",\n".join("  " + json.dumps(r) for r in records)
    (RAW / name).write_text(f"[\n{lines}\n]\n", encoding="utf-8", newline="\n")
    print(f"{name}: {len(records)} sessions")


def main():
    sessions = list(make_sessions(random.Random(2026)))
    RAW.mkdir(exist_ok=True)
    write("garmin_activities.json", [to_garmin(s, i) for i, s in enumerate(sessions) if s["start"] < FIRST_SUUNTO_DAY])
    write("suunto_workouts.json", [to_suunto(s, i) for i, s in enumerate(sessions) if s["start"] >= FIRST_SUUNTO_DAY])


if __name__ == "__main__":
    main()
