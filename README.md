Dis-Chem Retail Analytics Case Study
Project Overview
This project explores the application of SQL in retail analytics, business intelligence, marketing performance measurement, and data reconciliation using a Dis-Chem retail case study.

The objective is to translate business requirements from different organisational stakeholders into actionable data insights using Microsoft SQL Server and a layered data warehouse architecture.

The project also investigates inconsistencies between reporting systems, evaluates marketing campaign performance, and demonstrates the importance of standardised business definitions and reliable data sources in decision-making.
Project Objectives
- Analyse retail sales performance across fiscal periods.
- Evaluate Wellness Club membership spending behaviour.
- Identify drivers of sales growth across product categories and stores.
- Investigate price and volume contributions to revenue growth.
- Reconcile discrepancies between Marketing and Gold layer reporting.
- Evaluate marketing campaign effectiveness and incremental revenue.
- Investigate inconsistencies between legacy reports and standardised reporting definitions.
- Support evidence-based business decision-making.
Technologies Used
Technology	Purpose
Microsoft SQL Server	Database management and querying
SQL Server Management Studio (SSMS)	SQL development and execution
T-SQL	Data analysis and transformation
Data Warehousing	Structured analytical data storage
Dimensional Modelling	Fact and dimension table analysis
GitHub	Project documentation and version control

Data Warehouse Architecture
The analysis uses existing Silver and Gold layers within the Dis-Chem database.

Silver Layer
Contains Marketing reporting data used to investigate discrepancies between departmental reports and the Gold layer.
Table	Description
mkt_category_month	Monthly category sales reported by Marketing

Gold Layer
Contains the structured fact and dimension tables used for business analytics.
Table	Description
fact_sales_line	Transaction-level sales information
fact_campaign_audience	Marketing campaign audience information
dim_product	Product information and categories
dim_customer	Customer and membership information
dim_date	Calendar and fiscal reporting periods
dim_store	Retail store information

Business Questions and Analysis
1. Retail Sales Performance
Stakeholder: Head of Retail

Analyse net sales by product category across FY2026 and the available fiscal periods of FY2027.

The analysis uses the 4-4-5 retail calendar to group transactions into consistent fiscal reporting periods.

Key metrics:
- Total net sales
- Sales by product category
- Sales by fiscal year
- Sales by fiscal period
2. Wellness Club Membership Analysis
Stakeholder: Wellness Club Manager

Evaluate customer purchasing behaviour and determine the average annual expenditure of active Wellness Club members who made purchases during FY2026.

Key metrics:
- Unique purchasing members
- Total member sales
- Average annual spend per purchasing member
Customer records are filtered according to active membership status and current tier status.
3. Sales Growth and Revenue Drivers
Stakeholder: Merchandise Director

Investigate retail sales growth across product categories and stores using 18 months of available transaction history.

Common Table Expressions (CTEs) and self joins are used to compare corresponding fiscal periods across FY2026 and FY2027.

Key metrics:
- Previous year net sales
- Current year net sales
- Net sales growth
- Growth percentage
- Units sold
- Average selling price
- Price contribution
- Volume contribution
The objective is to distinguish revenue growth associated with changes in selling prices from growth associated with changes in sales volumes.
4. Marketing and Gold Layer Reconciliation
Stakeholder: Head of Retail

Compare Marketing's monthly category sales figures against the Gold layer to identify inconsistencies in financial reporting.

Temporary tables and a full outer join are used to retain matching and unmatched records from both reporting sources.

Key metrics:
- Gross sales
- Total discounts
- Dispensing fees
- Net sales
- Marketing-reported sales
- Financial differences
- Percentage differences
Records are classified according to the following reconciliation statuses:
Status	Description
Reconciled	Sales figures match across both sources
Missing from Marketing	Record exists only in the Gold layer
Missing from Sales	Record exists only in Marketing's data
Unresolved difference	Both records exist, but the values differ

Net sales are used as the measure of category earnings because product cost information is not available to calculate profitability.
5. Wellness Club Campaign Effectiveness
Stakeholder: Marketing

Evaluate the effectiveness of the March 2026 Wellness Club activation campaign, identified as WC-2026-03.

The analysis investigates Marketing's claim that members who received the campaign spent more than 180% more than members who did not receive it.

Treatment and holdout groups are compared using equivalent pre-campaign and post-campaign measurement periods.
Measurement	Period
Pre-campaign	2 February – 1 March 2026
Post-campaign	2 March – 29 March 2026

Key metrics:
- Treatment and holdout audience sizes
- Total sales by audience group
- Average spending per member
- Observed percentage uplift
- Estimated incremental revenue
- Baseline-adjusted incremental revenue
A difference-in-differences approach is used to account for differences in spending behaviour before the campaign.

This analysis provides a foundation for evaluating whether the observed campaign performance supports increasing future campaign investment.
6. Legacy Report Reconciliation
Stakeholder: Analytics Chapter Lead

Investigate discrepancies between legacy report R01 and the Gold layer's standardised financial reporting definitions.

The reconciliation considers two fundamental reporting differences:
- Calendar months versus fiscal reporting periods.
- Gross sales versus net sales.
The reconciliation follows the following calculation:
Legacy March Gross Sales
- March Sales Outside the Fiscal Period
+ February Sales Within the Fiscal Period
- Fiscal Period Discounts
+ Fiscal Period Dispensing Fees
= Calculated Fiscal Net Sales


The calculated fiscal net sales are then compared against the recorded Gold layer net sales to identify any remaining unexplained differences.
SQL Concepts and Techniques Demonstrated
- Common Table Expressions (CTEs)
- Temporary tables
- Inner joins
- Left joins
- Full outer joins
- Cross joins
- Self joins
- Conditional aggregation
- CASE statements
- Data type conversions
- Aggregate functions
- DISTINCT counts
- NULL handling
- Division-by-zero prevention
- Fiscal period analysis
- Year-on-year comparisons
- Financial reconciliation
- Difference-in-differences analysis
- Standard deviation calculations
Business Intelligence and Data Governance
Beyond technical SQL development, this project demonstrates the importance of aligning analytical outputs with business requirements.

Key considerations include the standardisation of financial definitions, consistency between reporting departments, appropriate campaign measurement, data quality, reporting transparency, and the identification of unresolved discrepancies.

The Gold layer is used as the reference point for reconciliation, while differences that cannot be explained using the available data require further investigation with the relevant business stakeholders.
Repository Structure
Dischem-Retail-Analytics/
│
├── Case_study_SQL.sql
└── README.md


Getting Started
1. Clone or download this repository.
2. Open SQL Server Management Studio.
3. Connect to a Microsoft SQL Server instance.
4. Ensure the Dischem database and the required Silver and Gold tables are available.
5. Open Case_study_SQL.sql.
6. Execute the individual SQL queries to investigate each business question.
The SQL script contains explanatory comments documenting the analytical approach and purpose of the SQL operations.
Limitations and Future Improvements
- Validate price and volume contribution formulas to ensure they reconcile with total revenue growth.
- Include non-purchasing active members when calculating overall membership numbers.
- Calculate campaign holdout sample requirements to detect a 5% uplift.
- Conduct statistical significance testing of campaign performance.
- Evaluate campaign profitability using campaign costs and product margins.
- Complete the assessment and retirement recommendations for all twelve legacy reports.
- Investigate unresolved discrepancies with Marketing and Finance stakeholders.
- Develop interactive Power BI dashboards for business stakeholders.
- Introduce automated data quality and financial reconciliation checks.
Conclusion
This project demonstrates how SQL and dimensional data modelling can be applied to practical retail business challenges.

By combining sales analysis, customer behaviour analysis, marketing campaign evaluation, and financial reconciliation, the project illustrates the role of data analytics in improving reporting reliability and supporting informed commercial decisions.
