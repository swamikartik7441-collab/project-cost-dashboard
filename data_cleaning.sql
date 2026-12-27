-- Project cost data: quality checks and clean view (SQL Server)

-- 1. Total rows
SELECT COUNT(*) AS total_rows FROM dbo.cmr_report;

-- 2. Possible duplicates
SELECT Document_Number, Unique_Id, WBS4, COUNT(*) AS row_count
FROM dbo.cmr_report
GROUP BY Document_Number, Unique_Id, WBS4
HAVING COUNT(*) > 1;
GO

-- 3. Clean view with data quality flag
CREATE OR ALTER VIEW dbo.vw_cmr_clean AS
SELECT
  Document_Number, Unique_Id, Project_Name, WBS1, WBS2, WBS3,
  ISNULL(NULLIF(LTRIM(RTRIM(WBS4)), ''), 'Unassigned') AS WBS4,
  Total_Budgeted_amount, Amount_Spent,
  CASE
    WHEN Total_Budgeted_amount < 0 OR Amount_Spent < 0 THEN 'Negative value'
    WHEN Total_Budgeted_amount = 0 AND Amount_Spent > 0 THEN 'Spend without budget'
    ELSE 'OK'
  END AS Data_Flag
FROM dbo.cmr_report;
GO

-- 4. Summary by flag
SELECT Data_Flag, COUNT(*) AS row_count, SUM(Amount_Spent) AS spent
FROM dbo.vw_cmr_clean
GROUP BY Data_Flag;
