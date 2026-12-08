# Snowflake Code Bundle, deployed from Git

A small demo of the Git-to-Snowflake flow for Code Bundles:

```text
GitHub repo -> Snowflake Git repository clone -> COPY FILES to a stage
            -> CREATE CODE BUNDLE / ALTER CODE BUNDLE ADD VERSION
            -> EXECUTE CODE BUNDLE on a compute pool
```

The bundle writes one row to a table on each run and returns a message.

## Layout

| Path | Purpose |
|---|---|
| `bundle/code_bundle.yml` | Bundle specification. Compute pool and warehouse are set at run time. |
| `bundle/main.py` | Entrypoint (`main.py:main`). Uses the injected Snowpark session. |
| `sql/00_admin_setup.sql` | One-time API integration and Git repository clone. |
| `sql/01_deploy.sql` | Fetches files from the clone and creates or versions the Code Bundle. |
| `sql/02_run.sql` | Runs the bundle on a compute pool. |

## Prerequisites

- A role that can create an API integration (once).
- On the deploy role: `CREATE GIT REPOSITORY`, `CREATE STAGE` and `CREATE CODE BUNDLE` on the target schema.
- `USAGE` on a compute pool and a warehouse for the run.

## Steps

1. Run `sql/00_admin_setup.sql` once.
2. Fetch the repository, then deploy:

   ```sql
   ALTER GIT REPOSITORY <db>.<schema>.CB_DEMO_REPO FETCH;
   EXECUTE IMMEDIATE FROM @<db>.<schema>.CB_DEMO_REPO/branches/main/sql/01_deploy.sql
     USING (db => '<db>', schema => '<schema>');
   ```

3. Run it:

   ```sql
   EXECUTE IMMEDIATE FROM @<db>.<schema>.CB_DEMO_REPO/branches/main/sql/02_run.sql
     USING (db => '<db>', schema => '<schema>', compute_pool => '<pool>', warehouse => '<wh>');
   ```

4. Check the result: `SELECT * FROM <db>.<schema>.CB_DEMO_RUNS;`

## Notes

- The Git clone is read-only and uses the files from the last fetch. Push, fetch, then deploy again.
- Every deploy adds a version. `CREATE OR REPLACE CODE BUNDLE` drops grants, so this demo uses `IF NOT EXISTS` plus `ADD VERSION`.
- Returning a value from a compute pool run needs Container Runtime 3 or later (`V3-CPU-PY3.12`).
- Do not put secrets in `env_vars` or `ARGUMENTS`; they appear in query history. Use Snowflake secrets.

## Cortex Code prompts

- "Create a Git repository clone for https://github.com/geet22/snowflake-code-bundle-cortex-demo in `<db>.<schema>` and fetch it."
- "Deploy the Code Bundle from the clone using `sql/01_deploy.sql`."
- "Run the bundle on compute pool `<pool>` and show the new row in `CB_DEMO_RUNS`."
