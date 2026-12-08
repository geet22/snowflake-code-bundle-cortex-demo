import os
from datetime import datetime, timezone

from snowflake.snowpark import Session


def main():
    session = Session.builder.getOrCreate()
    db = os.environ["DEMO_DB"]
    schema = os.environ["DEMO_SCHEMA"]
    table = f"{db}.{schema}.CB_DEMO_RUNS"

    session.sql(
        f"CREATE TABLE IF NOT EXISTS {table} (RUN_AT STRING, NOTE STRING)"
    ).collect()
    session.sql(
        f"INSERT INTO {table} VALUES (?, ?)",
        params=[datetime.now(timezone.utc).isoformat(), "run from a Code Bundle deployed from Git"],
    ).collect()
    count = session.sql(f"SELECT COUNT(*) FROM {table}").collect()[0][0]
    return f"recorded run {count} in {table}"
