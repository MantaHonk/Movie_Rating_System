# Assignment query-test sample

This sample matches the table names and columns in the assignment's root `init.sql`: `Studio`, `Movie`, `Workers`, `CastMember`, `Role`, `User`, `WorksOn`, and `Rates`. It contains 30 movies and 750 sampled ratings, plus related rows needed for joins.

Import order: `Studio`, `Movie`, `Workers`, `CastMember`, `Role`, `User`, `WorksOn`, `Rates`.

Create a fresh test database and run the assignment's `init.sql` first, then `load_sample.sql` from the repository root. The project's root `init.sql` is the only schema file to use. Do not use the separate live-schema definitions from the existing database. Load into empty tables; no rows are loaded by preparing this sample.

`Movie.imdb_rating`, `Studio.studio_location`, and user name/password are blank because the data source does not provide those values. `Rates.rating` is doubled half-star units (divide by 2 for stars); `Rates.csv` stores `rates_timestamp` as Unix seconds; `load_sample.sql` converts it to a UTC `DATETIME` with `FROM_UNIXTIME`. Movies with revenue over signed `INT` range are excluded.

Row counts: Studio=23, Movie=30, Workers=1248, CastMember=587, Role=607, User=739, WorksOn=685, Rates=750.

Timestamp check (printed after the row counts): total=750, bad=0, earliest=1996-02-23 12:55:57, latest=2017-07-23 00:17:32.
