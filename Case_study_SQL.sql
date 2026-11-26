Create Database Dischem;

Use Dischem;

--Create Schema Silver;
--Create Schema Gold;

Select *
From [Dischem].[Gold].[fact_sales_line];

Select *
From [Dischem].[Gold].[dim_product];

Select *
From [Dischem].[Gold].[dim_date];

Select *
From [Dischem].[Gold].[dim_store];

/*Question 1 The Head of Retail asks for net sales by category for each fiscal period of FY2026 and for the
FY2027 periods so far.*/

Select
d.fiscal_year,
d.fiscal_period,
p.category,
Sum(cast(s.net_amount as decimal(10,2))) as total_net_sales
From [Dischem].[Gold].[fact_sales_line] as s
inner join [Dischem].[Gold].[dim_product] as p
	on s.product_key = p.product_key
inner join [Dischem].[Gold].[dim_date] as d
	on s.date_key = d.date_key
where d.fiscal_year in (2026,2027)
	Group by d.fiscal_year,
			 d.fiscal_period,
			 p.category
	Order by d.fiscal_year,
			 d.fiscal_period,
			 p.category;
			
--Sum to calculate the total net sales for that period
--p.categoty to identify the category 
--d.fiscal_year to identify the fiscal year it falls in and separates them into the 2 years
--d.fiscal_period groups it according to the 4-4-5 retail calendar
--where to keep it within the 2027 & 2027 fiscal years
--cast to ensure that the net sales is able to be calculated

/* Question 2 The Wellness Club manager asks how many members we have and what a member spends
with us in a year.*/
Select
d.fiscal_year,
count(Distinct c.customer_key) as purchasing_members,
Sum(cast (s.net_amount as decimal (10,2))) as total_member_sales,
Cast (Sum(cast(s.net_amount as decimal (10,2)))/ Count(Distinct c.customer_key) as decimal (10,2)) as average_annual_spend
From [Dischem].[Gold].[fact_sales_line] as s
inner join [Dischem].[Gold].[dim_customer] as c
	on s.customer_key = c.customer_key
inner join [Dischem].[Gold].[dim_date] as d
	on s.date_key = d.date_key
where c.is_current_tier = 1
	and c.is_active = 1
	and d.fiscal_year = 2026
group by d.fiscal_year;

--Count distinct- to count the customers exactly once instead of counting repeating customer keys
--sum to calculate the total amount that the customers spend
--the division to calculate the average annual spend for the customers
--where to rectrict the calculation to 2026 and whether they are in a tier and are an active member
--group by to group it by the 2026 fiscal year

/* Question 3 The Merchandise director asks where net sales growth has come from over the 18 months of
history, by category and by store, and whether the growth came from price or from volume.*/

With sales_summary as
(
Select
sum(cast(s.net_amount as decimal(10,2))) as net_sales,
sum(cast(s.quantity as int)) as units_sold,
sum(cast(s.net_amount as decimal(10,2))) / sum(cast(s.quantity as int)) as average_selling_price,
d.fiscal_year,
d.fiscal_period,
p.category,
s.store_key
from [Dischem].[Gold].[fact_sales_line] as s
inner join [Dischem].[Gold].[dim_product] as p
	on s.product_key = p.product_key
inner join [Dischem].[Gold].[dim_date] as d
	on s.date_key = d.date_key
where d.fiscal_year in (2026,2027)
Group by d.fiscal_year,
		 d.fiscal_period,
		 p.category,
		 s.store_key
)
Select 
c.fiscal_year,
c.fiscal_period,
c.category,
c.net_sales,
p.net_sales as previous_net_sales,
c.net_sales as current_net_sales,
c.net_sales - p.net_sales as net_sales_growth,
(c.net_sales -p.net_sales)/ p.net_sales * 100 as growth_percentage,
p.units_sold as previous_units_sold,
c.units_sold as current_units_sold,
p.average_selling_price as previous_price,
c.average_selling_price as current_price,
(c.units_sold - p.units_sold) * c.units_sold as volume_contribution,
(c.average_selling_price - p.average_selling_price) * c.average_selling_price as price_contribution
from sales_summary as c 
inner join sales_summary as p
	on c.category = p.category
	and c.store_key = p.store_key
	and c.fiscal_period = p.fiscal_period
	and c.fiscal_year = p.fiscal_year + 1
Order by c.fiscal_period,
		 c.category,
		 c.store_key

--CTE summarizes the 18 month period, but the end result compares only the fiscal periods that match across the 2 years
--Where the fiscal year is only 2026 and 2027
--Sum To calculate the total net_sales, total quantity
--division to calculate the total quantity sold
--used a self join(inner join) to compare the fiscal periods in 2026 and 2027
--calculated the net sales growth by  sutracting the previus sales from the current sales
--calculated the growth percentage between the 2 years
--calculated the volume contribution by multiplying the change in quantity sold by the previous quantity sold
--calculated the price contribution by multiplying the change in average selling price by the previous selling price

/* Question 4 The Head of Retail asks which categories earn us the most, and says Marketing’s summary
already answers it. Give them your answer and say how much of it you would defend. Account
for every rand of the difference between their summary and the gold layer, and say which of the
two you would report. Where the data cannot answer the question, write down your
assumption and who you would ask about it.*/
Drop Table If Exists #Sales;
Drop Table If Exists #Marketing;

Select
    Left(Cast(s.date_key as varchar(30)), 7) as sales_month,
    p.category,
    Sum(Cast(s.gross_amount as decimal(10,2)))
        as gross_sales,
    Sum(Cast(s.discount_amount as decimal(10,2)))
        as total_discounts,
    Sum(Cast(s.dispensing_fee as decimal(10,2)))
        as total_dispensing_fees,
    Sum(Cast(s.net_amount as decimal(10,2)))
        as net_sales
Into #Sales
From [Dischem].[Gold].[fact_sales_line] as s
Inner Join [Dischem].[Gold].[dim_product] as p
    on s.product_key = p.product_key
Group By
    Left(Cast(s.date_key as varchar(30)), 7),
    p.category;
Select
    Left(Cast(month as varchar(30)), 7) as sales_month,
    category,
    Sum(Cast(sales_value as decimal(10,2)))
        as marketing_net_sales
Into #Marketing
From [Dischem].[Silver].[mkt_category_month]
Group By
    Left(Cast(month as varchar(30)), 7),
    category;
Select
    Coalesce(g.sales_month, m.sales_month) as sales_month,
    Coalesce(g.category, m.category) as category,
    g.gross_sales,
    g.total_discounts,
    g.total_dispensing_fees,
    IsNull(g.net_sales, 0) as net_sales,
    IsNull(m.marketing_net_sales, 0) as marketing_net_sales,
    IsNull(g.net_sales, 0)
        - IsNull(m.marketing_net_sales, 0)
        as sales_differences,
    (g.net_sales - m.marketing_net_sales) * 100
        / NullIf(g.net_sales, 0)
        as difference_percentage,
    Case
        When m.sales_month is null
            Then 'Missing from Marketing'
        When g.sales_month is null
            Then 'Missing from Sales'
        When g.net_sales = m.marketing_net_sales
            Then 'Reconciled'
        Else 'Unresolved difference'
    End as reconciliation_status
From #Sales as g
Full Outer Join #Marketing as m
    on g.sales_month = m.sales_month
    and g.category = m.category
Order By sales_month, category;
--Used temporary tables instead of CTEs because I was getting a date conversion error when joining the two CTEs.
--Used Drop Table If Exists so that I can run the query multiple times without getting an error if the temporary tables already exist.
--Created #Sales to store the Gold layer sales data.
--Created #Marketing to store Marketing's sales data.
--Used Cast() and Left() to extract the year and month from the date column.
--Converted the financial amounts to decimal(10,2) so that I could perform calculations.
--Used Sum() to calculate gross sales, total discounts, dispensing fees, and net sales.
--Joined the product dimension to the sales fact table to get the product categories.
--Grouped the sales by month and category.
--Changed the month format to match the format used in the sales data.
--Calculated Marketing's total sales using Sum().
--Grouped the data by month and category so that both datasets could be compared.
--Used a Full Outer Join because I wanted to see all records from both datasets, even if there was no matching record.
--Joined the tables on sales month and category.
--Used Coalesce() to display the month and category from whichever table has a value.
--Used IsNull() to replace missing sales values with zero so that I could calculate the differences.
--Subtracted Marketing's sales from the Gold layer's net sales to calculate the difference.
--Calculated the percentage difference to see how far Marketing's figures differ from the Gold layer.
--Used NullIf() to prevent division by zero.
--Used a Case statement to identify matching figures, missing records, and unresolved differences.
--Ordered the results by month and category to make them easier to compare.
--Used calendar months instead of fiscal periods because this is how Marketing's data is structured.
--Assumed that earnings refer to net sales because there is no cost information available to calculate profit.
--Used the Gold layer as the reference when calculating differences.
--Although I can identify how much the figures differ, I cannot explain every difference without knowing how Marketing calculated its sales figures.

/* Question 5 Marketing mailed a Wellness Club activation to members in March 2026. They say the members
who received it spent over 180% more than members who did not, and they want to repeat it at
a larger scale and budget. Tell them what the campaign was worth and whether the evidence
supports scaling it up. Then work out the holdout the next campaign needs to detect a 5%
uplift. */
With MemberSpend as
(Select
        c.customer_key,
        c.audience_group,
        Sum(case when s.date_key >= '2026-02-02'
            and s.date_key < '2026-03-02'
            then Cast(s.net_amount as decimal(10,2))
            else 0
        end) as before_campaign,
        Sum(case when s.date_key >= '2026-03-02'
            and s.date_key < '2026-03-30'
            then Cast(s.net_amount as decimal(10,2))
            else 0
        end) as after_campaign
    From
 (Select distinct customer_key,
            audience_group
        From [Dischem].[Gold].[fact_campaign_audience]
        Where campaign_id = 'WC-2026-03'
    ) as c
    Left Join [Dischem].[Gold].[fact_sales_line] as s
        on c.customer_key = s.customer_key
        and s.date_key >= '2026-02-02'
        and s.date_key < '2026-03-30'
    Group By
        c.customer_key,
        c.audience_group),

CampaignResults as
(Select
        audience_group,
        Count(*) as total_members,
        Sum(before_campaign) as total_spend_before,
        Sum(after_campaign) as total_spend_after,
        Avg(before_campaign) as avg_spend_before,
        Avg(after_campaign) as avg_spend_after,
        Stdev(after_campaign) as standard_deviation
    From MemberSpend
    Group By audience_group
)
Select
    t.total_members as treatment_members,
    h.total_members as holdout_members,
    t.total_spend_after as treatment_sales,
    h.total_spend_after as holdout_sales,

    (t.total_spend_after - h.total_spend_after)
        / NullIf(h.total_spend_after,0) * 100
        as total_sales_difference_percentage,

    t.avg_spend_before as treatment_average_before,
    h.avg_spend_before as holdout_average_before,
    t.avg_spend_after as treatment_average_after,
    h.avg_spend_after as holdout_average_after,

    (t.avg_spend_after - h.avg_spend_after)
        / NullIf(h.avg_spend_after,0) * 100
        as uplift_percentage,

    (t.avg_spend_after - h.avg_spend_after)
        * t.total_members as incremental_revenue,

    ((t.avg_spend_after - t.avg_spend_before)
        - (h.avg_spend_after - h.avg_spend_before))
        * t.total_members
        as adjusted_incremental_revenue

From CampaignResults as t
Cross Join CampaignResults as h
Where t.audience_group = 'treatment'
    and h.audience_group = 'holdout';

--Used the first CTE to calculate how much each member spent before and after the campaign.
--Used a Left Join to include members who did not make any purchases.
--Used the second CTE to group members into treatment and holdout groups.
--Counted the members in each group.
--Calculated total and average spending before and after the campaign.
--Compared the total sales of both groups to investigate Marketing's 180% claim.
--Compared the average spending per member to account for the different audience sizes.
--Calculated the actual observed percentage uplift.
--Calculated the estimated additional revenue generated by the campaign.
--Adjusted the incremental revenue to account for differences in spending before the campaign.

/*Question 6 The analytics chapter lead asks you to look at the twelve reports in legacy_reports, name the
three you would retire first, and name the ones whose definitions conflict with the gold layer.
Then take R01. Its owner says the March 2026 figure is right and the gold number for the fiscal
period is wrong. Explain the difference to them line by line, in business terms.*/

With Reconciliation as
(Select
 Sum(Case When s.date_key >= '2026-03-01'
          and s.date_key < '2026-04-01'
     Then Cast(s.gross_amount as decimal(10,2))
     Else 0
End) as legacy_march_sales,
Sum(Case When s.date_key >= '2026-03-23'
         and s.date_key < '2026-04-01'
    Then Cast(s.gross_amount as decimal(10,2))
    Else 0
End) as march_sales_to_remove,
Sum(Case When s.date_key >= '2026-02-23'
          and s.date_key < '2026-03-01'
    Then Cast(s.gross_amount as decimal(10,2))
    Else 0
End) as february_sales_to_add,
Sum(Case When d.fiscal_year = 2027
         and d.fiscal_period = 1
    Then Cast(s.gross_amount as decimal(10,2))
    Else 0
End) as fiscal_gross_sales,
Sum(Case When d.fiscal_year = 2027
         and d.fiscal_period = 1
    Then Cast(s.discount_amount as decimal(10,2))
    Else 0
End) as fiscal_discounts,
Sum(Case When d.fiscal_year = 2027
         and d.fiscal_period = 1
    Then Cast(s.dispensing_fee as decimal(10,2))
    Else 0
End) as fiscal_dispensing_fees,
Sum(Case When d.fiscal_year = 2027
         and d.fiscal_period = 1
    Then Cast(s.net_amount as decimal(10,2))
    Else 0
End) as fiscal_net_sales
From [Dischem].[Gold].[fact_sales_line] as s
Inner Join [Dischem].[Gold].[dim_date] as d
        on s.date_key = d.date_key
Where s.date_key >= '2026-02-23'
        and s.date_key < '2026-04-01'
)

Select
legacy_march_sales,
march_sales_to_remove,
february_sales_to_add,
fiscal_gross_sales,
fiscal_discounts,
fiscal_dispensing_fees,
legacy_march_sales
  - march_sales_to_remove
  + february_sales_to_add
  - fiscal_discounts
  + fiscal_dispensing_fees
as calculated_net_sales,
fiscal_net_sales,
legacy_march_sales - fiscal_net_sales
as total_difference,
(legacy_march_sales
  - march_sales_to_remove
  + february_sales_to_add
  - fiscal_discounts
  + fiscal_dispensing_fees)
  - fiscal_net_sales
as unexplained_difference

From Reconciliation;

--Used a CTE to calculate all the amounts needed for the reconciliation.
--Joined the sales fact table to the date dimension to get the fiscal year and period.
--Used Case statements to separate the sales into the relevant reporting periods.
--Calculated March gross sales using R01's definition.
--Calculated the March sales that fall outside the first fiscal period.
--Calculated the February sales that need to be included in the fiscal period.
--Calculated gross sales, discounts, dispensing fees, and net sales for FY2027 Period 1.
--Removed the additional March sales and added the missing February sales.
--Deducted discounts and added dispensing fees to match the Gold layer's definition.
--Compared the calculated net sales against the recorded net sales to check whether the entire difference could be explained.