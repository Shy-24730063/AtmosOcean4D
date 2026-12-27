# Superset dashboard guide

## Connect to Trino
Use the Docker-internal hostname from the Superset container:

```text
trino://superset@trino:8080/hive/climate_analytics
```

The Trino SQLAlchemy driver is installed in the custom Superset image. In Superset, open **Settings → Data → Database Connections**, click **+ DATABASE**, select Trino or enter the URI, test, and save. If the connection fails, inspect Superset logs and confirm Trino is reachable at `http://trino:8080/v1/info` from the Docker network.

## Dataset
Select `hive.climate_analytics.storm_observations`. Confirm column types and set `observation_time` as the temporal column. Use production data only after reconciling the actual Task 2 schema with the data contract.

## Recommended dashboard
| Chart | Visualization | Fields |
|---|---|---|
| Storm track | Deck.gl Path / GeoJSON or scatter map | longitude, latitude, observation_time, storm_id |
| Wind intensity | Time-series line | observation_time, wind_speed, storm_id |
| Peak wind | Bar chart | storm_id, MAX(wind_speed) |
| Sea-surface temperature | Time series / map | observation_time, sst, latitude, longitude |
| Observation volume | Big Number / time series | COUNT(*) by observation_time |
| Pressure evolution | Time-series line | observation_time, msl |

Chart plugins vary by Superset version. If a path layer is unavailable, use a scatter/map chart with storm/time filters or prepare ordered GeoJSON/track data upstream.

## Filters
Storm identifier/name; time range; year/month; geographic region if the schema supports it.

## Interpretation cautions
- A plotted coordinate is an observation location, not automatically the cyclone eye/center.
- A storm track requires ordered, quality-controlled center coordinates.
- SST is not ocean current velocity. Do not label SST charts as current-speed charts.
- Label synthetic demo data and exclude it from scientific conclusions.
