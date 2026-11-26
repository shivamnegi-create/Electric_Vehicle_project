-- What are the quarterly trends based on sales volume for the top 5 EV makers (4-wheelers) from 2022 to 2024? 
WITH quarterly_sales AS (
	SELECT
		sm.maker ,
		dd.fiscal_year,
		dd.quarter,
		sum(sm.electric_vehicles_sold) AS electric_vehicle_sold
	FROM
		sales_by_makers sm
	JOIN dim_date dd ON
		dd.date = sm.date
	WHERE
		dd.fiscal_year IN (
			2022, 2023, 2024
		)
		AND sm.vehicle_category = '4-Wheelers'
	GROUP BY
		dd.fiscal_year,
		dd.quarter ,
		sm.maker
),
makers_sales AS (
	SELECT
		*,
		sum(electric_vehicle_sold) OVER(PARTITION BY maker) AS vehicle_sold_per_maker
	FROM
		quarterly_sales
) ,
rank_analysis AS (
	SELECT
		*,
		DENSE_RANK() OVER(ORDER BY vehicle_sold_per_maker DESC) AS rnk
	FROM
		makers_sales
)
SELECT
	maker,
	fiscal_year ,
	quarter ,
	electric_vehicle_sold,
	rnk
FROM
	rank_analysis
WHERE
	rnk <= 5
ORDER BY
	rnk,
	fiscal_year,
	quarter
