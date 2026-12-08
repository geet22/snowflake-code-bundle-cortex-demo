-- Runs the deployed bundle on a compute pool.
-- Run with:
--   EXECUTE IMMEDIATE FROM @<db>.<schema>.CB_DEMO_REPO/branches/main/sql/02_run.sql
--     USING (db => '<db>', schema => '<schema>', compute_pool => '<pool>', warehouse => '<wh>');

EXECUTE CODE BUNDLE {{ db }}.{{ schema }}.CB_DEMO_BUNDLE
  ENTRYPOINT = 'main.py:main'
  EXECUTION_NAME = 'git_demo_run'
  WITH SPECIFICATION
$$
bundle:
  compute_options:
    compute_pool: {{ compute_pool }}
    query_warehouse: {{ warehouse }}
  env_vars:
    - DEMO_DB: {{ db }}
    - DEMO_SCHEMA: {{ schema }}
$$;
