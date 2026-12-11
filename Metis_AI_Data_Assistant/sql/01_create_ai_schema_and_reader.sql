/* ===========================================================================
   Metis AI Assistant - Step 1: schema + read-only user  (Azure SQL Database)
   In SSMS Object Explorer, right-click FinanceDW > New Query.
   Azure SQL does not allow USE, so the query window must already be on
   FinanceDW. Password: 16+ characters, letters + numbers + ! # % - _,
   must not contain the user name, no quotes or backslashes.
   =========================================================================== */
CREATE SCHEMA ai AUTHORIZATION dbo;
GO

CREATE USER ai_reader
    WITH PASSWORD = 'PUT-A-LONG-RANDOM-PASSWORD-HERE',
         DEFAULT_SCHEMA = ai;
GO

-- Read the ai schema and nothing else. Views are owned by dbo, like the base
-- tables, so ownership chaining lets ai_reader read THROUGH the views only.
GRANT SELECT ON SCHEMA::ai TO ai_reader;
GRANT VIEW DEFINITION ON SCHEMA::ai TO ai_reader;
DENY  SELECT ON SCHEMA::dbo TO ai_reader;
DENY  INSERT, UPDATE, DELETE, EXECUTE, ALTER TO ai_reader;
GO

-- Check: should return one row (SQL_USER, DATABASE)
SELECT name, type_desc, authentication_type_desc
FROM sys.database_principals WHERE name = 'ai_reader';
