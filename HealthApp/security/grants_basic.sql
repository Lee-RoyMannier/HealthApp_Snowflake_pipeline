CREATE OR REPLACE WAREHOUSE my_wh WITH WAREHOUSE_SIZE='X-SMALL' 
INITIALLY_SUSPENDED=TRUE;

CREATE OR ALTER ROLE dev_ops_role;
CREATE OR ALTER ROLE engineer_role;
CREATE OR ALTER ROLE app_role;

-- ============================================================
-- WAREHOUSE
-- ============================================================

GRANT USAGE ON WAREHOUSE my_wh TO ROLE dev_ops_role;
GRANT OPERATE ON WAREHOUSE my_wh TO ROLE dev_ops_role;

GRANT USAGE ON WAREHOUSE my_wh TO ROLE app_role;
GRANT OPERATE ON WAREHOUSE my_wh TO ROLE app_role;

GRANT USAGE ON WAREHOUSE my_wh TO ROLE engineer_role;


