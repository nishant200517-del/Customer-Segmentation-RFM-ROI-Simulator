--NOTE :- READ THIS FILE FIRST '02_sql_thinking_and_notes' FOR BETTER UNDERSTANDING..
/*============================================================================
Step 01: Database & Base Table Setup
Project: Customer Segmentation & Marketing ROI (Python -> SQL Server -> Power BI)
Database: RetailRFM_DB
Base Table: dbo.customer_rfm
============================================================================ */

IF DB_ID('RetailRFM_DB') IS NULL
    CREATE DATABASE RetailRFM_DB;  -- THIS WILL CREATE THE DATABASE FOR THE PROJECT IF NOT AVAILABLE
GO

USE RetailRFM_DB
GO
-- IMPORTED THE customer_rfm_segment.csv via IMPORT FLAT FILE 
-- Select * from customer_rfm (FOR TESTING)

/* ============================================================================
Step 02: Scalar Function for Marketing Action Priority
Object: dbo.fn_get_action_priority
Purpose: Maps each RFM segment to a clear business action tier for Power BI
============================================================================ */

CREATE OR ALTER FUNCTION dbo.fn_get_action_priority (@Segment VARCHAR(50))
RETURNS VARCHAR(100)
AS
BEGIN
 RETURN (
   CASE @Segment
     WHEN 'Champions' THEN 'P1 - VIP Loyalty & Early Access'
     WHEN 'Loyal Customers' THEN 'P2 - Upsell & Referral Program'
     WHEN 'Can''t Lose Them' THEN 'P1 - High-Touch Win-Back Offer'
     WHEN 'At Risk' THEN 'P2 - Retention Reminder & Coupon'
     WHEN 'New / Promising' THEN 'P3 - 2nd Order Onboarding Nudge'
     WHEN 'Need Attention' THEN 'P3 - Targeted Seasonal Promo'
     ELSE 'P4 - Low-Cost Automated Email Only'
   END
   );
END;
GO

/* ============================================================================
Step 03: Segment Summary Reporting View
Object: dbo.vw_segment_summary
Purpose: Aggregates customer count, revenue share %, and average RFM metrics
============================================================================ */

CREATE OR ALTER VIEW dbo.vw_segment_summary
AS
WITH SegAgg AS (
  SELECT Segment, dbo.fn_get_action_priority(Segment) AS Action_Priority,
  COUNT(*) AS Customer_Count, SUM(Monetary) AS Total_Revenue, AVG(CAST(Recency AS FLOAT)) AS Avg_Recency_Days,
  AVG(CAST(Frequency AS FLOAT)) AS Avg_Frequency, AVG(Monetary) AS Avg_Monetary
  FROM dbo.customer_rfm
  GROUP BY Segment
)

SELECT Segment, Action_Priority, Customer_Count,
    CAST(100.0 * Customer_Count / NULLIF(SUM(Customer_Count) OVER (), 0) AS DECIMAL(6, 2)) AS Customer_Share_Pct,
    CAST(Total_Revenue AS DECIMAL(18, 2)) AS Total_Revenue,
    CAST(100.0 * Total_Revenue / NULLIF(SUM(Total_Revenue) OVER (), 0) AS DECIMAL(6, 2)) AS Revenue_Share_Pct,
    CAST(Avg_Recency_Days AS DECIMAL(8, 1)) AS Avg_Recency_Days,
    CAST(Avg_Frequency AS DECIMAL(8, 2)) AS Avg_Frequency,
    CAST(Avg_Monetary AS DECIMAL(18, 2)) AS Avg_Monetary
FROM SegAgg;
GO

-- SELECT * FROM dbo.vw_segment_summary (FOR TESTING)

/*============================================================================
Step 04: High-Priority Target Customers View
Object: dbo.vw_priority_targets
Purpose: Ranks key segments by Monetary, Frequency, and Recency for outreach
============================================================================ */

CREATE OR ALTER VIEW dbo.vw_priority_targets
AS
SELECT CustomerID, LastPurchaseDate, Segment, RFM_Score,
dbo.fn_get_action_priority(Segment) AS Action_Priority,
Recency, Frequency, Monetary,
RFM_Rank = DENSE_RANK() OVER (PARTITION BY Segment ORDER BY Monetary DESC, Frequency DESC, Recency ASC)
FROM dbo.customer_rfm
WHERE Segment IN ('Champions', 'Can''t Lose Them', 'At Risk', 'Loyal Customers');
GO

-- SELECT * FROM DBO.vw_priority_targets (FOR TESTING)

/* ============================================================================
Step 05: Budget & ROI Simulation Stored Procedure + Scenario Table
Objects: dbo.sp_simulate_segment_budget, dbo.campaign_roi_scenarios
Purpose: Models campaign budget, expected revenue, net gain, and ROI %
============================================================================ */

CREATE OR ALTER PROCEDURE dbo.sp_simulate_segment_budget
(@ScenarioName VARCHAR(30) = 'Base', @CostPerCustomer DECIMAL(10, 2) = 15.00,
@ExpectedConvRate DECIMAL(6, 4)  = 0.0500) --- ASSUMED BASE VALUES 
AS
BEGIN
  SET NOCOUNT ON;

  SELECT @ScenarioName AS Scenario_Name, @CostPerCustomer AS Cost_Per_Customer,
  @ExpectedConvRate AS Expected_Conv_Rate, v.Segment, v.Action_Priority, v.Customer_Count,
  v.Total_Revenue  AS Historical_Revenue, CAST(v.Customer_Count * @CostPerCustomer AS DECIMAL(18, 2)) AS Simulated_Budget,
  CAST(v.Customer_Count * @ExpectedConvRate * v.Avg_Monetary AS DECIMAL(18, 2))  AS Expected_Campaign_Revenue,
  CAST((v.Customer_Count * @ExpectedConvRate * v.Avg_Monetary) - (v.Customer_Count * @CostPerCustomer) AS DECIMAL(18, 2)
   ) AS Expected_Net_Gain,
   CAST((((v.Customer_Count * @ExpectedConvRate * v.Avg_Monetary) - (v.Customer_Count * @CostPerCustomer))
   / --- I.E (EXPECTED_NET_GAIN / SIMULATED BUDGET) * 100 = SIMULATED_ROI_PCT
   NULLIF(v.Customer_Count * @CostPerCustomer, 0)) * 100.0 AS DECIMAL(10, 2)) AS Simulated_ROI_Pct
   FROM DBO.vw_segment_summary V
   ORDER BY Expected_Net_Gain DESC;
END;
GO

IF OBJECT_ID('dbo.campaign_roi_scenarios', 'U') IS NOT NULL
    DROP TABLE dbo.campaign_roi_scenarios;
GO

CREATE TABLE dbo.campaign_roi_scenarios (
    Scenario_Name           VARCHAR(30) NOT NULL,
    Cost_Per_Customer       DECIMAL(10, 2) NOT NULL,
    Expected_Conv_Rate      DECIMAL(6, 4) NOT NULL,
    Segment                 VARCHAR(50) NOT NULL,
    Action_Priority         VARCHAR(100) NOT NULL,
    Customer_Count          INT NOT NULL,
    Historical_Revenue      DECIMAL(18, 2) NOT NULL,
    Simulated_Budget        DECIMAL(18, 2) NOT NULL,
    Expected_Campaign_Revenue DECIMAL(18, 2) NOT NULL,
    Expected_Net_Gain       DECIMAL(18, 2) NOT NULL,
    Simulated_ROI_Pct       DECIMAL(10, 2) NOT NULL
);
GO

INSERT INTO dbo.campaign_roi_scenarios
EXEC dbo.sp_simulate_segment_budget @ScenarioName = 'Conservative', @CostPerCustomer = 20.00, @ExpectedConvRate = 0.0300;

INSERT INTO dbo.campaign_roi_scenarios
EXEC dbo.sp_simulate_segment_budget @ScenarioName = 'Base', @CostPerCustomer = 15.00, @ExpectedConvRate = 0.0500;

INSERT INTO dbo.campaign_roi_scenarios
EXEC dbo.sp_simulate_segment_budget @ScenarioName = 'Aggressive', @CostPerCustomer = 12.00, @ExpectedConvRate = 0.0800;
GO
--- ALL BASE VALUES ARE ASSUMED !
-- SELECT * FROM campaign_roi_scenarios (FOR TESTING)



