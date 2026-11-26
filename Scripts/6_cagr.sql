-- List down the compounded annual growth rate (CAGR) in 4-wheeler units for the top 5 makers from 2022 to 2024.
WITH top_makers AS (
	SELECT
		sm.maker ,
		sum(sm.electric_vehicles_sold) AS total_electric_vehicle_sold
	FROM
		sales_by_makers sm
	JOIN dim_date dd ON
		dd.date = sm.date
	WHERE
		(
			dd.fiscal_year IN (
				2022, 2023, 2024
			)
		)
		AND (
			sm.vehicle_category = '4-Wheelers'
		)
	GROUP BY
		sm.maker
	ORDER BY
		total_electric_vehicle_sold DESC
	LIMIT 5
) ,
yearly_sales AS (
	SELECT
		maker,
		dd.fiscal_year ,
		SUM(sm.electric_vehicles_sold) AS electric_vehicles_sold
	FROM
		sales_by_makers sm
	JOIN dim_date dd ON
		dd.date = sm.date
	WHERE
		(
			dd.fiscal_year IN (
				2022, 2023, 2024
			)
		)
			AND (
				sm.vehicle_category = '4-Wheelers'
			)
		GROUP BY
			maker,
			dd.fiscal_year
),
combined AS (
	SELECT
		tm.maker,
		ys.fiscal_year ,
		ys.electric_vehicles_sold ,
		tm.total_electric_vehicle_sold
	FROM
		top_makers tm
	INNER JOIN yearly_sales ys ON
		ys.maker = tm.maker
) ,
year_stamps AS (
	SELECT
		min(fiscal_year) AS starting_year,
		max(fiscal_year) AS ending_year
	FROM
		combined
),
start_end AS (
	SELECT
		maker,
		fiscal_year,
		total_electric_vehicle_sold,
		FIRST_VALUE(electric_vehicles_sold) OVER (
			PARTITION BY maker
		ORDER BY
			fiscal_year
		) AS starting_value,
		LAST_VALUE(electric_vehicles_sold) OVER (
			PARTITION BY maker
		ORDER BY
			fiscal_year ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
		) AS ending_value
	FROM
		combined
)

SELECT
	DISTINCT 
maker,
	total_electric_vehicle_sold,
	round (
		(
			power(ending_value ::NUMERIC / NULLIF(starting_value, 0) , 1.0 / (ending_year - starting_year))- 1
		)* 100 :: NUMERIC ,
		2
	)AS cagr
FROM
	start_end
CROSS JOIN year_stamps
ORDER BY
	start_end.total_electric_vehicle_sold DESC
