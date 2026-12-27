"""Generate a tiny synthetic Parquet dataset for smoke tests; NOT ERA5."""
from pathlib import Path
import pandas as pd

rows = [
    ("2020-08-01T00:00:00Z", "DEMO-01", "Synthetic Alpha", 12.0, 140.0, 8.0, 6.0, 10.0, 100800.0, 300.0, "SYNTHETIC_DEMO"),
    ("2020-08-01T06:00:00Z", "DEMO-01", "Synthetic Alpha", 12.5, 139.2, 12.0, 9.0, 15.0, 100500.0, 299.8, "SYNTHETIC_DEMO"),
    ("2020-08-01T12:00:00Z", "DEMO-01", "Synthetic Alpha", 13.1, 138.4, 18.0, 12.0, 21.6, 100100.0, 299.5, "SYNTHETIC_DEMO"),
    ("2020-08-01T18:00:00Z", "DEMO-01", "Synthetic Alpha", 13.8, 137.6, 22.0, 15.0, 26.6, 99700.0, 299.2, "SYNTHETIC_DEMO"),
    ("2020-08-02T00:00:00Z", "DEMO-02", "Synthetic Beta", 8.0, 150.0, 7.0, 5.0, 8.6, 100900.0, 301.0, "SYNTHETIC_DEMO"),
]
columns = ["observation_time", "storm_id", "storm_name", "latitude", "longitude", "u10", "v10", "wind_speed", "msl", "sst", "source_dataset"]
df = pd.DataFrame(rows, columns=columns)
df["observation_time"] = pd.to_datetime(df["observation_time"], utc=True).dt.tz_localize(None)
out = Path("data/generated/storm_observations")
out.mkdir(parents=True, exist_ok=True)
df.to_parquet(out / "part-00000.parquet", index=False)
print(f"Wrote {len(df)} synthetic rows to {out}")
