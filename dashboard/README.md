# Superset dashboard guide

## 1. Connect Superset to Trino

Use the Docker-internal hostname from the Superset container:

```text
trino://superset@trino:8080/hive/climate_analytics
```

The custom Superset image installs the official Trino Python client with its SQLAlchemy extra. The connection URL follows the Trino SQLAlchemy dialect format: `trino://user@host:port/catalog/schema`.

In Superset:
1. Open **Settings → Data → Database Connections**.
2. Click **+ DATABASE**.
3. Select Trino or enter the SQLAlchemy URI.
4. Click **Test Connection**, then save.
5. Open SQL Lab and run `SELECT 1` to confirm a query can execute.

If the connection fails, inspect Superset logs and confirm Trino is reachable at `http://trino:8080/v1/info` from the Docker network.

## 2. Create the dataset

1. Open **Data → Datasets → + Dataset**.
2. Select the Trino database connection.
3. Select catalog `hive`, schema `climate_analytics`, and table `storm_observations`.
4. Save the dataset.
5. In dataset settings, confirm numeric columns are numeric and `observation_time` is recognized as the temporal column.
6. If the actual Task 2 output uses different column names, adapt the dataset and SQL rather than renaming fields blindly.

## 3. Recommended dashboard layout

| Chart | Visualization | Configuration |
|---|---|---|
| Storm track | Deck.gl Path / GeoJSON or scatter map | Longitude, latitude, time, storm_id; sort observations by time |
| Wind intensity | Time-series line | Time = observation_time; metric = AVG(wind_speed); series = storm_id |
| Peak wind by storm | Bar chart | Group by storm_id; metric = MAX(wind_speed) |
| Sea-surface temperature | Time-series line or map | Time = observation_time; metric = AVG(sst); unit = Kelvin or convert to Celsius |
| Observation volume | Big Number / time series | COUNT(*) grouped by observation_time |
| Pressure evolution | Time-series line | Time = observation_time; metric = AVG(msl) |

Visualization plugins and control names vary by Superset release. If a path layer is unavailable, use a scatter/map chart with storm and time filters or prepare ordered GeoJSON/track data upstream.

## 4. Build each chart

### Wind intensity over time
1. Choose the `storm_observations` dataset.
2. Select a time-series line chart.
3. Set `observation_time` as the time column.
4. Set metric to `AVG(wind_speed)`.
5. Add `storm_id` as a series/group-by field if comparing storms.
6. Set the y-axis label to **Wind speed (m/s)**.

### Peak wind by storm
1. Choose a bar chart.
2. Set `storm_id` as the category.
3. Set metric to `MAX(wind_speed)`.
4. Sort descending by the metric.
5. Label the y-axis **Maximum wind speed (m/s)**.

### Sea-surface temperature
1. Choose a time-series line chart or map if the coordinate data is appropriate.
2. Set `observation_time` as the time column and `AVG(sst)` as the metric.
3. Label the unit explicitly. If converting Kelvin to Celsius, use `sst - 273.15` in SQL.
4. Do not call an SST chart an ocean-current chart.

### Storm position / track
1. Use a map visualization that accepts latitude and longitude.
2. Set longitude and latitude as spatial fields.
3. Use `storm_id` as a grouping/color field.
4. If the chart supports paths, ensure points are ordered by `observation_time`.
5. A plotted coordinate is only a track center if the upstream processing team has explicitly calculated and validated it as the cyclone center. Otherwise label it as an observation position.

## 5. Suggested dashboard filters

- Storm identifier/name
- Time range
- Year/month (if available as columns or temporal filters)
- Geographic region (only if the schema has a reliable region field or spatial filtering is configured)

## 6. Interpretation and data quality cautions

- A map point is an observation location, not automatically the cyclone eye/center.
- A storm track requires ordered, quality-controlled center coordinates.
- Wind-speed thresholds and storm categories must follow the project's agreed scientific definition.
- Sea-surface temperature is not ocean current velocity.
- If actual ocean-current vector components are not present in the processed data, do not fabricate a current-direction/current-speed dashboard.
- Label synthetic demo data clearly and exclude it from scientific conclusions.
