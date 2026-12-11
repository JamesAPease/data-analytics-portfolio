/* ===========================================================================
   Metis AI Assistant - curated views for the AI   (Azure SQL Database)
   Database: FinanceDW

   HOW TO RUN
     In SSMS, right-click FinanceDW > New Query, paste this whole
     script into an EMPTY window and press F5. Safe to rerun at any time:
     views are CREATE OR ALTER, descriptions are added or updated.

   WHAT IT CREATES
     ai.vw_gl_actuals_monthly  one row per store x GL account x month, FY2016-2026
     ai.vw_stores              one row per store with DM / DO names
     + descriptions the AI reads before writing queries (section 2)

   CHANGE LOG
     2026-12-08  First version. Revenue sign rule added; zero rows excluded.
     2026-12-09  Store names cleaned of line breaks; concept, company, store_name descriptions.
     2026-12-10  Extended to FY2016-FY2026.
   =========================================================================== */
GO

/* ===========================================================================
   SECTION 1 - VIEWS
   =========================================================================== */
CREATE OR ALTER VIEW ai.vw_gl_actuals_monthly AS
WITH actuals AS (
    -- FY2016
    SELECT 2016 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2016Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2016-01-31' AS date), a.[1/31/2016]),
            ( 2, CAST('2016-02-29' AS date), a.[2/29/2016]),
            ( 3, CAST('2016-03-31' AS date), a.[3/31/2016]),
            ( 4, CAST('2016-04-30' AS date), a.[4/30/2016]),
            ( 5, CAST('2016-05-31' AS date), a.[5/31/2016]),
            ( 6, CAST('2016-06-30' AS date), a.[6/30/2016]),
            ( 7, CAST('2016-07-31' AS date), a.[7/31/2016]),
            ( 8, CAST('2016-08-31' AS date), a.[8/31/2016]),
            ( 9, CAST('2016-09-30' AS date), a.[9/30/2016]),
            (10, CAST('2016-10-31' AS date), a.[10/31/2016]),
            (11, CAST('2016-11-30' AS date), a.[11/30/2016]),
            (12, CAST('2016-12-31' AS date), a.[12/31/2016])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2017
    SELECT 2017 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2017Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2017-01-31' AS date), a.[1/31/2017]),
            ( 2, CAST('2017-02-28' AS date), a.[2/28/2017]),
            ( 3, CAST('2017-03-31' AS date), a.[3/31/2017]),
            ( 4, CAST('2017-04-30' AS date), a.[4/30/2017]),
            ( 5, CAST('2017-05-31' AS date), a.[5/31/2017]),
            ( 6, CAST('2017-06-30' AS date), a.[6/30/2017]),
            ( 7, CAST('2017-07-31' AS date), a.[7/31/2017]),
            ( 8, CAST('2017-08-31' AS date), a.[8/31/2017]),
            ( 9, CAST('2017-09-30' AS date), a.[9/30/2017]),
            (10, CAST('2017-10-31' AS date), a.[10/31/2017]),
            (11, CAST('2017-11-30' AS date), a.[11/30/2017]),
            (12, CAST('2017-12-31' AS date), a.[12/31/2017])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2018
    SELECT 2018 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2018Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2018-01-31' AS date), a.[1/31/2018]),
            ( 2, CAST('2018-02-28' AS date), a.[2/28/2018]),
            ( 3, CAST('2018-03-31' AS date), a.[3/31/2018]),
            ( 4, CAST('2018-04-30' AS date), a.[4/30/2018]),
            ( 5, CAST('2018-05-31' AS date), a.[5/31/2018]),
            ( 6, CAST('2018-06-30' AS date), a.[6/30/2018]),
            ( 7, CAST('2018-07-31' AS date), a.[7/31/2018]),
            ( 8, CAST('2018-08-31' AS date), a.[8/31/2018]),
            ( 9, CAST('2018-09-30' AS date), a.[9/30/2018]),
            (10, CAST('2018-10-31' AS date), a.[10/31/2018]),
            (11, CAST('2018-11-30' AS date), a.[11/30/2018]),
            (12, CAST('2018-12-31' AS date), a.[12/31/2018])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2019
    SELECT 2019 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2019Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2019-01-31' AS date), a.[1/31/2019]),
            ( 2, CAST('2019-02-28' AS date), a.[2/28/2019]),
            ( 3, CAST('2019-03-31' AS date), a.[3/31/2019]),
            ( 4, CAST('2019-04-30' AS date), a.[4/30/2019]),
            ( 5, CAST('2019-05-31' AS date), a.[5/31/2019]),
            ( 6, CAST('2019-06-30' AS date), a.[6/30/2019]),
            ( 7, CAST('2019-07-31' AS date), a.[7/31/2019]),
            ( 8, CAST('2019-08-31' AS date), a.[8/31/2019]),
            ( 9, CAST('2019-09-30' AS date), a.[9/30/2019]),
            (10, CAST('2019-10-31' AS date), a.[10/31/2019]),
            (11, CAST('2019-11-30' AS date), a.[11/30/2019]),
            (12, CAST('2019-12-31' AS date), a.[12/31/2019])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2020
    SELECT 2020 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2020Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2020-01-31' AS date), a.[1/31/2020]),
            ( 2, CAST('2020-02-29' AS date), a.[2/29/2020]),
            ( 3, CAST('2020-03-31' AS date), a.[3/31/2020]),
            ( 4, CAST('2020-04-30' AS date), a.[4/30/2020]),
            ( 5, CAST('2020-05-31' AS date), a.[5/31/2020]),
            ( 6, CAST('2020-06-30' AS date), a.[6/30/2020]),
            ( 7, CAST('2020-07-31' AS date), a.[7/31/2020]),
            ( 8, CAST('2020-08-31' AS date), a.[8/31/2020]),
            ( 9, CAST('2020-09-30' AS date), a.[9/30/2020]),
            (10, CAST('2020-10-31' AS date), a.[10/31/2020]),
            (11, CAST('2020-11-30' AS date), a.[11/30/2020]),
            (12, CAST('2020-12-31' AS date), a.[12/31/2020])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2021
    SELECT 2021 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2021Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2021-01-31' AS date), a.[1/31/2021]),
            ( 2, CAST('2021-02-28' AS date), a.[2/28/2021]),
            ( 3, CAST('2021-03-31' AS date), a.[3/31/2021]),
            ( 4, CAST('2021-04-30' AS date), a.[4/30/2021]),
            ( 5, CAST('2021-05-31' AS date), a.[5/31/2021]),
            ( 6, CAST('2021-06-30' AS date), a.[6/30/2021]),
            ( 7, CAST('2021-07-31' AS date), a.[7/31/2021]),
            ( 8, CAST('2021-08-31' AS date), a.[8/31/2021]),
            ( 9, CAST('2021-09-30' AS date), a.[9/30/2021]),
            (10, CAST('2021-10-31' AS date), a.[10/31/2021]),
            (11, CAST('2021-11-30' AS date), a.[11/30/2021]),
            (12, CAST('2021-12-31' AS date), a.[12/31/2021])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2022
    SELECT 2022 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2022Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2022-01-31' AS date), a.[1/31/2022]),
            ( 2, CAST('2022-02-28' AS date), a.[2/28/2022]),
            ( 3, CAST('2022-03-31' AS date), a.[3/31/2022]),
            ( 4, CAST('2022-04-30' AS date), a.[4/30/2022]),
            ( 5, CAST('2022-05-31' AS date), a.[5/31/2022]),
            ( 6, CAST('2022-06-30' AS date), a.[6/30/2022]),
            ( 7, CAST('2022-07-31' AS date), a.[7/31/2022]),
            ( 8, CAST('2022-08-31' AS date), a.[8/31/2022]),
            ( 9, CAST('2022-09-30' AS date), a.[9/30/2022]),
            (10, CAST('2022-10-31' AS date), a.[10/31/2022]),
            (11, CAST('2022-11-30' AS date), a.[11/30/2022]),
            (12, CAST('2022-12-31' AS date), a.[12/31/2022])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2023
    SELECT 2023 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2023Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2023-01-31' AS date), a.[1/31/2023]),
            ( 2, CAST('2023-02-28' AS date), a.[2/28/2023]),
            ( 3, CAST('2023-03-31' AS date), a.[3/31/2023]),
            ( 4, CAST('2023-04-30' AS date), a.[4/30/2023]),
            ( 5, CAST('2023-05-31' AS date), a.[5/31/2023]),
            ( 6, CAST('2023-06-30' AS date), a.[6/30/2023]),
            ( 7, CAST('2023-07-31' AS date), a.[7/31/2023]),
            ( 8, CAST('2023-08-31' AS date), a.[8/31/2023]),
            ( 9, CAST('2023-09-30' AS date), a.[9/30/2023]),
            (10, CAST('2023-10-31' AS date), a.[10/31/2023]),
            (11, CAST('2023-11-30' AS date), a.[11/30/2023]),
            (12, CAST('2023-12-31' AS date), a.[12/31/2023])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2024
    SELECT 2024 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2024Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2024-01-31' AS date), a.[1/31/2024]),
            ( 2, CAST('2024-02-29' AS date), a.[2/29/2024]),
            ( 3, CAST('2024-03-31' AS date), a.[3/31/2024]),
            ( 4, CAST('2024-04-30' AS date), a.[4/30/2024]),
            ( 5, CAST('2024-05-31' AS date), a.[5/31/2024]),
            ( 6, CAST('2024-06-30' AS date), a.[6/30/2024]),
            ( 7, CAST('2024-07-31' AS date), a.[7/31/2024]),
            ( 8, CAST('2024-08-31' AS date), a.[8/31/2024]),
            ( 9, CAST('2024-09-30' AS date), a.[9/30/2024]),
            (10, CAST('2024-10-31' AS date), a.[10/31/2024]),
            (11, CAST('2024-11-30' AS date), a.[11/30/2024]),
            (12, CAST('2024-12-31' AS date), a.[12/31/2024])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2025
    SELECT 2025 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2025Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2025-01-31' AS date), a.[1/31/2025]),
            ( 2, CAST('2025-02-28' AS date), a.[2/28/2025]),
            ( 3, CAST('2025-03-31' AS date), a.[3/31/2025]),
            ( 4, CAST('2025-04-30' AS date), a.[4/30/2025]),
            ( 5, CAST('2025-05-31' AS date), a.[5/31/2025]),
            ( 6, CAST('2025-06-30' AS date), a.[6/30/2025]),
            ( 7, CAST('2025-07-31' AS date), a.[7/31/2025]),
            ( 8, CAST('2025-08-31' AS date), a.[8/31/2025]),
            ( 9, CAST('2025-09-30' AS date), a.[9/30/2025]),
            (10, CAST('2025-10-31' AS date), a.[10/31/2025]),
            (11, CAST('2025-11-30' AS date), a.[11/30/2025]),
            (12, CAST('2025-12-31' AS date), a.[12/31/2025])
    ) v(month_num, month_end_date, amount)
    UNION ALL
    -- FY2026
    SELECT 2026 AS fiscal_year, a.StoreID, a.AccountID, v.month_num, v.month_end_date, v.amount
    FROM dbo.[2026Actual_Data] a
    CROSS APPLY (VALUES
            ( 1, CAST('2026-01-31' AS date), a.[1/31/2026]),
            ( 2, CAST('2026-02-28' AS date), a.[2/28/2026]),
            ( 3, CAST('2026-03-31' AS date), a.[3/31/2026]),
            ( 4, CAST('2026-04-30' AS date), a.[4/30/2026]),
            ( 5, CAST('2026-05-31' AS date), a.[5/31/2026]),
            ( 6, CAST('2026-06-30' AS date), a.[6/30/2026]),
            ( 7, CAST('2026-07-31' AS date), a.[7/31/2026]),
            ( 8, CAST('2026-08-31' AS date), a.[8/31/2026]),
            ( 9, CAST('2026-09-30' AS date), a.[9/30/2026]),
            (10, CAST('2026-10-31' AS date), a.[10/31/2026]),
            (11, CAST('2026-11-30' AS date), a.[11/30/2026]),
            (12, CAST('2026-12-31' AS date), a.[12/31/2026])
    ) v(month_num, month_end_date, amount)
)
SELECT
    CAST(a.StoreID AS int)        AS store_number,
    TRIM(REPLACE(REPLACE(s.[Store Name], CHAR(13), ''), CHAR(10), '')) AS store_name,
    s.Company                     AS company,
    s.Concept                     AS concept,
    s.Status                      AS store_status,
    s.DMA                         AS dma,
    s.State                       AS state,
    dm.Name                       AS district_manager,
    dop.Name                      AS director_of_ops,
    CAST(a.AccountID AS int)      AS account_number,
    coa.Description               AS gl_description,
    coa.Category                  AS gl_category,
    a.fiscal_year,
    a.month_num,
    a.month_end_date,
    a.amount
FROM actuals a
LEFT JOIN dbo.Store_List         s   ON s.StoreNumber     = CAST(a.StoreID AS int)
LEFT JOIN dbo.Chart_Of_Accounts  coa ON coa.AccountNumber = CAST(a.AccountID AS int)
LEFT JOIN dbo.District_Managers  dm  ON dm.DMID  = s.DMID
LEFT JOIN dbo.Directors_Of_Ops   dop ON dop.DOID = s.DOID
WHERE a.amount IS NOT NULL AND a.amount <> 0;   -- drop empty placeholder rows
GO

CREATE OR ALTER VIEW ai.vw_stores AS
SELECT
    s.StoreNumber    AS store_number,
    TRIM(REPLACE(REPLACE(s.[Store Name], CHAR(13), ''), CHAR(10), '')) AS store_name,
    s.Status         AS store_status,
    s.Company        AS company,
    s.Concept        AS concept,
    s.DMA            AS dma,
    s.City           AS city,
    s.State          AS state,
    s.[Dev Class]    AS dev_class,
    dm.Name          AS district_manager,
    dop.Name         AS director_of_ops
FROM dbo.Store_List s
LEFT JOIN dbo.District_Managers dm  ON dm.DMID  = s.DMID
LEFT JOIN dbo.Directors_Of_Ops  dop ON dop.DOID = s.DOID;
GO

/* ===========================================================================
   SECTION 2 - DESCRIPTIONS THE AI READS
   Edit the text and rerun the script; existing descriptions are updated.
   To describe a new column, copy one block and change the column name.
   =========================================================================== */
-- ai.vw_gl_actuals_monthly
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = 0 AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'GL actuals from the yearly Actual_Data tables, FY2016-FY2026. One row per store, GL account and month; zero and empty months are excluded. Amounts in USD. Revenue (GL 400) is stored as a negative number. Never add all categories together as a total: group by gl_category.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'GL actuals from the yearly Actual_Data tables, FY2016-FY2026. One row per store, GL account and month; zero and empty months are excluded. Amounts in USD. Revenue (GL 400) is stored as a negative number. Never add all categories together as a total: group by gl_category.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly';

-- ai.vw_gl_actuals_monthly.store_number
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'store_number', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Store number. Matches ai.vw_stores.store_number.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'store_number';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Store number. Matches ai.vw_stores.store_number.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'store_number';

-- ai.vw_gl_actuals_monthly.company
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'company', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Operating company, e.g. Example Foods West, Inc. (Burgers) or Example Foods Corporation (Tacos). Use concept for the brand.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'company';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Operating company, e.g. Example Foods West, Inc. (Burgers) or Example Foods Corporation (Tacos). Use concept for the brand.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'company';

-- ai.vw_gl_actuals_monthly.concept
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'concept', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Restaurant brand: Burgers, Tacos, Pizza or Coffee. Break results out by concept.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'concept';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Restaurant brand: Burgers, Tacos, Pizza or Coffee. Break results out by concept.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'concept';

-- ai.vw_gl_actuals_monthly.store_name
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'store_name', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Informal store alias; often NULL, especially for closed stores. Identify stores by store_number, never by name.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'store_name';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Informal store alias; often NULL, especially for closed stores. Identify stores by store_number, never by name.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'store_name';

-- ai.vw_gl_actuals_monthly.store_status
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'store_status', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Store status from Store_List (e.g. open or closed). Include closed stores in history unless the user says otherwise.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'store_status';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Store status from Store_List (e.g. open or closed). Include closed stores in history unless the user says otherwise.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'store_status';

-- ai.vw_gl_actuals_monthly.district_manager
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'district_manager', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Name of the district manager currently assigned to the store (current assignment, not historical).',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'district_manager';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Name of the district manager currently assigned to the store (current assignment, not historical).',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'district_manager';

-- ai.vw_gl_actuals_monthly.director_of_ops
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'director_of_ops', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Name of the director of operations currently assigned to the store (current assignment, not historical).',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'director_of_ops';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Name of the director of operations currently assigned to the store (current assignment, not historical).',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'director_of_ops';

-- ai.vw_gl_actuals_monthly.account_number
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'account_number', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'GL account number from Chart_Of_Accounts. GL 400 is revenue.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'account_number';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'GL account number from Chart_Of_Accounts. GL 400 is revenue.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'account_number';

-- ai.vw_gl_actuals_monthly.gl_category
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'gl_category', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'GL category from Chart_Of_Accounts, e.g. sales, food cost, labor. Group accounts into P&L lines with this column, not by guessing from account numbers.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'gl_category';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'GL category from Chart_Of_Accounts, e.g. sales, food cost, labor. Group accounts into P&L lines with this column, not by guessing from account numbers.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'gl_category';

-- ai.vw_gl_actuals_monthly.fiscal_year
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'fiscal_year', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Calendar year of the month.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'fiscal_year';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Calendar year of the month.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'fiscal_year';

-- ai.vw_gl_actuals_monthly.month_num
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'month_num', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Month number 1-12 of the calendar month whose last day is month_end_date.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'month_num';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Month number 1-12 of the calendar month whose last day is month_end_date.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'month_num';

-- ai.vw_gl_actuals_monthly.amount
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_gl_actuals_monthly') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_gl_actuals_monthly'), 'amount', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Dollar amount for the store, account and month. Revenue (GL 400) is negative: multiply by -1 when reporting sales. Other accounts are normally positive; a negative amount on another account is a reconciling entry, not an error.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'amount';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Dollar amount for the store, account and month. Revenue (GL 400) is negative: multiply by -1 when reporting sales. Other accounts are normally positive; a negative amount on another account is a reconciling entry, not an error.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_gl_actuals_monthly', @level2type = N'COLUMN', @level2name = N'amount';

-- ai.vw_stores
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_stores') AND minor_id = 0 AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'One row per store in Store_List, open and closed, with its company and its current district manager and director of operations.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_stores';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'One row per store in Store_List, open and closed, with its company and its current district manager and director of operations.',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_stores';

-- ai.vw_stores.store_status
IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE major_id = OBJECT_ID('ai.vw_stores') AND minor_id = COLUMNPROPERTY(OBJECT_ID('ai.vw_stores'), 'store_status', 'ColumnId') AND name = 'MS_Description')
    EXEC sys.sp_updateextendedproperty @name = N'MS_Description', @value = N'Store status from Store_List (e.g. open or closed).',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_stores', @level2type = N'COLUMN', @level2name = N'store_status';
ELSE
    EXEC sys.sp_addextendedproperty    @name = N'MS_Description', @value = N'Store status from Store_List (e.g. open or closed).',
         @level0type = N'SCHEMA', @level0name = N'ai', @level1type = N'VIEW', @level1name = N'vw_stores', @level2type = N'COLUMN', @level2name = N'store_status';
GO

/* ===========================================================================
   SECTION 3 - CHECKS  (highlight one query, without the --, and press F5)
   =========================================================================== */
-- 1. Rows and net total by year
-- SELECT fiscal_year, COUNT(*) AS row_count, SUM(amount) AS net_total FROM ai.vw_gl_actuals_monthly GROUP BY fiscal_year ORDER BY fiscal_year;

-- 2. Orphans: stores or accounts missing from the lookup tables (expect 0 rows each)
-- SELECT DISTINCT store_number   FROM ai.vw_gl_actuals_monthly WHERE store_name    IS NULL;
-- SELECT DISTINCT account_number FROM ai.vw_gl_actuals_monthly WHERE gl_description IS NULL;

-- 3. Accounts with money but no category (expect 0 rows)
-- SELECT account_number, gl_description, SUM(amount) AS total FROM ai.vw_gl_actuals_monthly WHERE gl_category IS NULL GROUP BY account_number, gl_description ORDER BY ABS(SUM(amount)) DESC;

-- 4. Tie-out to Power BI: one store, one month, by category (change the store and month)
-- SELECT gl_category, SUM(amount) AS total FROM ai.vw_gl_actuals_monthly WHERE store_number = 1234 AND fiscal_year = 2026 AND month_num = 10 GROUP BY gl_category ORDER BY gl_category;

-- 5. Permissions: first query returns rows, second fails. ALWAYS run REVERT.
-- EXECUTE AS USER = 'ai_reader';
-- SELECT TOP 5 * FROM ai.vw_gl_actuals_monthly;
-- SELECT TOP 5 * FROM dbo.[2026Actual_Data];
-- REVERT;

-- 6. Descriptions in place (expect 13 for the GL view, 2 for stores)
-- SELECT OBJECT_NAME(major_id) AS view_name, COLUMN_NAME = COL_NAME(major_id, minor_id), CAST(value AS nvarchar(300)) AS description FROM sys.extended_properties WHERE major_id IN (OBJECT_ID('ai.vw_gl_actuals_monthly'), OBJECT_ID('ai.vw_stores')) ORDER BY 1, minor_id;

/* ===========================================================================
   SECTION 4 - MAINTENANCE
   ---------------------------------------------------------------------------
   ADD A NEW YEAR (e.g. when dbo.[2027Actual_Data] is created)
     (the dictionary does not list years, so only this script changes)
     1. In SECTION 1, copy the whole "-- FY2026" block (SELECT ... ) v(...)).
     2. Paste it after that block, with "UNION ALL" on the line between them.
     3. In the copy, change 2026 to 2027 everywhere: the year, the table name,
        the 12 CAST dates and the 12 column names. February is [2/28/2027];
        leap years (2028, 2032) use [2/29/YYYY].
     4. Update the view description in SECTION 2 (FY2023-FY2027), add a line to
        the CHANGE LOG, rerun the script, then run checks 1, 2 and 4.
     Tip: check the real column names first:
        SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = '2027Actual_Data';

   DROP AN OLD YEAR
     Delete its "-- FYyyyy" block and the UNION ALL next to it, then rerun.

   NEW GL ACCOUNT OR CATEGORY
     Nothing to change here: update dbo.Chart_Of_Accounts and the view picks
     it up immediately. Then update the GL section of data_dictionary.md and
     publish it (setup\build_dictionary_sql.py, then sql\03_publish_dictionary.sql).

   NEW STORE, DM OR DO
     Nothing to change here: the views read Store_List, District_Managers and
     Directors_Of_Ops live.

   ADD A COLUMN TO A VIEW
     Add it to the SELECT in SECTION 1, add a description block in SECTION 2,
     rerun. ai_reader can see it straight away (schema-level grant).

   ADD A NEW VIEW
     Create it in the ai schema (CREATE OR ALTER VIEW ai.vw_...). ai_reader can
     read it automatically. Add descriptions, then a section to the dictionary,
     and publish the dictionary.
     Only add views for questions people actually ask.
   =========================================================================== */
