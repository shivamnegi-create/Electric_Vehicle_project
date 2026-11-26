-- List the top 3 and bottom 3 makers for the fiscal years 2023 and 2024 in 
-- terms of the number of 2-wheelers sold. 
WITH total_vehicles AS (
	SELECT
		dd.fiscal_year,
		sm.maker,
		sum(sm.electric_vehicles_sold) AS  total_vehicles_sold
	FROM
		sales_by_makers sm
	JOIN dim_date dd ON
		sm.date = dd.date
	WHERE
		dd.fiscal_year IN (
			2023, 2024
		)
		AND sm.vehicle_category = '2-Wheelers'
	GROUP BY
		dd.fiscal_year,
		sm.maker
),
rank_analysis AS (
	SELECT
		*,
		RANK() OVER (
			PARTITION BY fiscal_year
		ORDER BY
			total_vehicles_sold DESC
		) AS top_rnk ,
		RANK() OVER (
			PARTITION BY fiscal_year
		ORDER BY
			total_vehicles_sold
		) AS bottom_rnk
	FROM
		total_vehicles
)
	SELECT 
	fiscal_year,
	maker,
	total_vehicles_sold,
	top_rnk
FROM
	rank_analysis
WHERE
	top_rnk <= 3
	OR bottom_rnk <= 3
ORDER BY
	fiscal_year ,
	top_rnk