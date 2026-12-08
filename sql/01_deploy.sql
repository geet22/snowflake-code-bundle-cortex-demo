-- Deploys the Code Bundle from the Git repository clone.
-- Run with:
--   ALTER GIT REPOSITORY <db>.<schema>.CB_DEMO_REPO FETCH;
--   EXECUTE IMMEDIATE FROM @<db>.<schema>.CB_DEMO_REPO/branches/main/sql/01_deploy.sql
--     USING (db => '<db>', schema => '<schema>');

CREATE STAGE IF NOT EXISTS {{ db }}.{{ schema }}.CB_DEMO_STAGE;

COPY FILES
  INTO @{{ db }}.{{ schema }}.CB_DEMO_STAGE/bundle/
  FROM @{{ db }}.{{ schema }}.CB_DEMO_REPO/branches/main/bundle/;

-- IF NOT EXISTS keeps existing grants. CREATE OR REPLACE would drop them.
CREATE CODE BUNDLE IF NOT EXISTS {{ db }}.{{ schema }}.CB_DEMO_BUNDLE
  FROM '@{{ db }}.{{ schema }}.CB_DEMO_STAGE/bundle'
  COMMENT = 'Code Bundle deployed from a Git repository clone';

-- Each deploy adds an immutable version. Runs use the last version added.
ALTER CODE BUNDLE {{ db }}.{{ schema }}.CB_DEMO_BUNDLE
  ADD VERSION FROM '@{{ db }}.{{ schema }}.CB_DEMO_STAGE/bundle';
