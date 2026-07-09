

-- ============================================================
-- DATABASE
-- ============================================================

GRANT USAGE ON DATABASE HealthApp TO ROLE dev_ops_role;
GRANT USAGE ON DATABASE HealthApp TO ROLE engineer_role;
GRANT USAGE ON DATABASE HealthApp TO ROLE app_role;

-- ============================================================
-- SCHEMAS
-- ============================================================

-- DEV OPS : gestion complète des schemas
GRANT ALL ON SCHEMA HealthApp.raw TO ROLE dev_ops_role;
GRANT ALL ON SCHEMA HealthApp.staging TO ROLE dev_ops_role;
GRANT ALL ON SCHEMA HealthApp.common TO ROLE dev_ops_role;


-- ENGINEER : lecture
GRANT USAGE ON SCHEMA HealthApp.raw TO ROLE engineer_role;
GRANT USAGE ON SCHEMA HealthApp.staging TO ROLE engineer_role;
GRANT USAGE ON SCHEMA HealthApp.common TO ROLE engineer_role;


-- APP : execution pipeline
GRANT USAGE ON SCHEMA HealthApp.raw TO ROLE app_role;
GRANT USAGE ON SCHEMA HealthApp.staging TO ROLE app_role;
GRANT USAGE ON SCHEMA HealthApp.common TO ROLE app_role;
GRANT USAGE ON WAREHOUSE my_wh TO ROLE app_role;

GRANT OPERATE ON WAREHOUSE my_wh TO ROLE app_role;

GRANT CREATE TASK ON SCHEMA HealthApp.common
TO ROLE app_role;

GRANT EXECUTE TASK ON ACCOUNT
TO ROLE app_role;


-- ============================================================
-- TABLES - DEV OPS
-- ============================================================

GRANT ALL ON ALL TABLES IN SCHEMA HealthApp.raw 
TO ROLE dev_ops_role;

GRANT ALL ON ALL TABLES IN SCHEMA HealthApp.staging 
TO ROLE dev_ops_role;

GRANT ALL ON ALL TABLES IN SCHEMA HealthApp.common 
TO ROLE dev_ops_role;


GRANT ALL ON FUTURE TABLES IN SCHEMA HealthApp.raw 
TO ROLE dev_ops_role;

GRANT ALL ON FUTURE TABLES IN SCHEMA HealthApp.staging 
TO ROLE dev_ops_role;

GRANT ALL ON FUTURE TABLES IN SCHEMA HealthApp.common 
TO ROLE dev_ops_role;



-- ============================================================
-- TABLES - ENGINEER
-- ============================================================

GRANT SELECT ON ALL TABLES IN SCHEMA HealthApp.raw
TO ROLE engineer_role;

GRANT SELECT ON ALL TABLES IN SCHEMA HealthApp.staging
TO ROLE engineer_role;

GRANT SELECT ON ALL TABLES IN SCHEMA HealthApp.common
TO ROLE engineer_role;


GRANT SELECT ON FUTURE TABLES IN SCHEMA HealthApp.raw
TO ROLE engineer_role;

GRANT SELECT ON FUTURE TABLES IN SCHEMA HealthApp.staging
TO ROLE engineer_role;

GRANT SELECT ON FUTURE TABLES IN SCHEMA HealthApp.common
TO ROLE engineer_role;



-- ============================================================
-- TABLES - APP
-- ============================================================

GRANT SELECT, INSERT, UPDATE, DELETE 
ON ALL TABLES IN SCHEMA HealthApp.raw
TO ROLE app_role;

GRANT SELECT, INSERT, UPDATE, DELETE,truncate 
ON ALL TABLES IN SCHEMA HealthApp.staging
TO ROLE app_role;

GRANT SELECT, INSERT, UPDATE, DELETE,truncate 
ON ALL TABLES IN SCHEMA HealthApp.common
TO ROLE app_role;


GRANT SELECT, INSERT, UPDATE, DELETE,truncate
ON FUTURE TABLES IN SCHEMA HealthApp.raw
TO ROLE app_role;

GRANT SELECT, INSERT, UPDATE, DELETE,truncate
ON FUTURE TABLES IN SCHEMA HealthApp.staging
TO ROLE app_role;

GRANT SELECT, INSERT, UPDATE, DELETE,truncate
ON FUTURE TABLES IN SCHEMA HealthApp.common
TO ROLE app_role;



-- ============================================================
-- STAGES
-- ============================================================

-- DEV OPS
GRANT ALL ON ALL STAGES IN SCHEMA HealthApp.raw 
TO ROLE dev_ops_role;

GRANT ALL ON FUTURE STAGES IN SCHEMA HealthApp.raw 
TO ROLE dev_ops_role;


-- APP (pour exécution COPY/PIPE)
GRANT USAGE ON ALL STAGES IN SCHEMA HealthApp.raw
TO ROLE app_role;

GRANT USAGE ON FUTURE STAGES IN SCHEMA HealthApp.raw
TO ROLE app_role;


-- ============================================================
-- FILE FORMATS
-- ============================================================

GRANT ALL ON ALL FILE FORMATS IN SCHEMA HealthApp.raw
TO ROLE dev_ops_role;

GRANT ALL ON FUTURE FILE FORMATS IN SCHEMA HealthApp.raw
TO ROLE dev_ops_role;



-- ============================================================
-- STREAMS
-- ============================================================

GRANT SELECT ON ALL STREAMS IN SCHEMA HealthApp.raw
TO ROLE app_role;

GRANT SELECT ON FUTURE STREAMS IN SCHEMA HealthApp.raw
TO ROLE app_role;

GRANT SELECT ON STREAM HealthApp.raw.event_stream
TO ROLE app_role;



-- ============================================================
-- PROCEDURES / FUNCTIONS
-- ============================================================

GRANT USAGE ON ALL PROCEDURES IN SCHEMA HealthApp.common
TO ROLE app_role;

GRANT USAGE ON FUTURE PROCEDURES IN SCHEMA HealthApp.common
TO ROLE app_role;


GRANT USAGE ON ALL FUNCTIONS IN SCHEMA HealthApp.common
TO ROLE app_role;

GRANT USAGE ON FUTURE FUNCTIONS IN SCHEMA HealthApp.common
TO ROLE app_role;



-- ============================================================
-- TASKS
-- ============================================================

GRANT CREATE TASK ON ALL SCHEMAS IN DATABASE HealthApp
TO ROLE dev_ops_role;

GRANT CREATE TASK ON FUTURE SCHEMAS IN DATABASE HealthApp
TO ROLE dev_ops_role;


GRANT CREATE TASK ON ALL SCHEMAS IN DATABASE HealthApp
TO ROLE app_role;

GRANT EXECUTE TASK ON ACCOUNT 
TO ROLE app_role;


GRANT USAGE ON DATABASE HealthApp
TO ROLE engineer_role;
GRANT SELECT ON ALL TABLES IN SCHEMA HealthApp.raw
TO ROLE engineer_role;


-- ============================================================
-- USER ROLE ASSIGNMENT
-- ============================================================

GRANT ROLE dev_ops_role TO USER deployment_user;
GRANT ROLE engineer_role TO USER deployment_user;
GRANT ROLE app_role TO USER deployment_user;

