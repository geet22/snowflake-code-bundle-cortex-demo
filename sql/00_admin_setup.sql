-- Run once, by a role that can create integrations.
-- Replace <deploy_role>, <db>, <schema> with your values.

CREATE API INTEGRATION IF NOT EXISTS cb_demo_git_integration
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/geet22')
  ENABLED = TRUE;

GRANT USAGE ON INTEGRATION cb_demo_git_integration TO ROLE <deploy_role>;

-- Run as <deploy_role>. The repository is public, so no secret is needed.
CREATE GIT REPOSITORY IF NOT EXISTS <db>.<schema>.CB_DEMO_REPO
  API_INTEGRATION = cb_demo_git_integration
  ORIGIN = 'https://github.com/geet22/snowflake-code-bundle-cortex-demo.git';
