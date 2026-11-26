/*Estimate the revenue growth rate of 4-wheeler and 2-wheelers 
EVs in India for 2022 vs 2024 and 2023 vs 2024, assuming an average 
unit price. 
2-Wheeler - 85000
4-Wheeler - 15,00,000 */

WITH sales_22 AS (  		-- Step 1 - Calculates the 2022 ev sales per category.
	SELECT
		vehicle_category ,
		sum(electric_vehicles_sold) AS total_ev_sold_2022
	FROM
		sales_by_makers sm
	JOIN dim_date dd ON
		dd.date = sm.date
	WHERE
		dd.fiscal_year = 2022
	GROUP BY
		vehicle_category
),
sales_24 AS (				-- Step 2 - Calculates the 2024 ev sales per category. 
	SELECT
		vehicle_category ,
		sum(electric_vehicles_sold) AS total_ev_sold_2024
	FROM
		sales_by_makers sm
	JOIN dim_date dd ON
		dd.date = sm.date
	WHERE
		dd.fiscal_year = 2024
	GROUP BY
		vehicle_category
),
price_add AS (				-- Step 3 - Adds the assumed average price column. 
	SELECT
		s2.vehicle_category,
		s2.total_ev_sold_2022,
		s4.total_ev_sold_2024,
		CASE
			WHEN s2.vehicle_category = '2-Wheelers' THEN 85000
			WHEN s2.vehicle_category = '4-Wheelers' THEN 1500000
		END AS average_price
	FROM
		sales_22 s2
	INNER JOIN sales_24 s4 ON
		s4.vehicle_category = s2.vehicle_category
),
revenue_analysis AS (		-- Step 4 - Calculates the total revenue for 2022 and 2024.
	SELECT
		vehicle_category,
		total_ev_sold_2022 * average_price AS revenue_2022,
		total_ev_sold_2024 * average_price AS revenue_2024
	FROM
		price_add
),
growth_rate AS (		-- Step 5 - Calculates the growth percentage (2022 vs 2024).
	SELECT
		vehicle_category,
		round( (100.0 * (revenue_2024 - revenue_2022) / NULLIF(revenue_2022 , 0 ) ):: NUMERIC , 2 ) AS growth_rate_24_vs_22
	FROM
		revenue_analysis
) ,
sales_23 AS (			-- Step 5 - Calculates the 2023 ev sales per category. 
	SELECT
		vehicle_category ,
		sum(electric_vehicles_sold) AS total_ev_sold_2023
	FROM
		sales_by_makers sm
	JOIN dim_date dd ON
		dd.date = sm.date
	WHERE
		dd.fiscal_year = 2023
	GROUP BY
		vehicle_category
) ,
revenue_analysis_2 AS (  -- Step 6 - Calculates the total revenue for 2023 and 2024.
	SELECT
		s23.vehicle_category ,
		s23.total_ev_sold_2023 * pa.average_price AS revenue_2023 ,
		s24.total_ev_sold_2024 * pa.average_price AS revenue_2024
	FROM
		sales_23 s23
	INNER JOIN sales_24 s24 ON
		s24.vehicle_category = s23.vehicle_category
	INNER JOIN price_add pa ON
		s23.vehicle_category = pa.vehicle_category
),
growth_rate_2 AS (	     -- Step 7 - Calculates the growth percentage (2022 vs 2024) 
	SELECT
		vehicle_category ,
		round( (100.0 * (revenue_2024 - revenue_2023) / NULLIF(revenue_2023 , 0 ) ):: NUMERIC , 2 ) AS growth_rate_24_vs_23
	FROM
		revenue_analysis_2
)
	
	SELECT 
	gr.vehicle_category,
	gr.growth_rate_24_vs_22 ,
	gr2.growth_rate_24_vs_23
FROM
	growth_rate gr
INNER JOIN growth_rate_2 gr2 ON
	gr2.vehicle_category = gr.vehicle_category