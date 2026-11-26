-- List down the top 10 states that had the highest compounded annual growth rate (CAGR) 
-- from 2022 to 2024 in total vehicles sold. 

WITH state_sales AS (
	SELECT
		state,
		dd.fiscal_year,
		sum(ss.total_vehicles_sold) AS total_vehicles_sold
	FROM
		sales_by_state ss
	JOIN dim_date dd ON
		dd.date = ss.date
	WHERE
		dd.fiscal_year IN (
			2022, 2023, 2024
		)
	GROUP BY
		state,
		fiscal_year
) ,
first_last AS (
	SELECT
		*,
		FIRST_VALUE(total_vehicles_sold) OVER (
			PARTITION BY state
		ORDER BY
			fiscal_year
		) AS starting_value,
		LAST_VALUE(total_vehicles_sold) OVER (
			PARTITION BY state
		ORDER BY
			fiscal_year ROWS BETWEEN UNBOUNDED
	PRECEDING AND UNBOUNDED FOLLOWING
		) AS ending_value
	FROM
		state_sales
) ,
year_stamps AS (
	SELECT
		state,
		min(fiscal_year) AS starting_year,
		max(fiscal_year) AS ending_year
	FROM
		state_sales
	GROUP BY
		state
) ,
cagr_analysis AS (
	SELECT
		DISTINCT
    fl.state,
		ROUND(
        (
            POWER(
                ending_value::NUMERIC / NULLIF(starting_value, 0),
                1.0 / NULLIF( (ys.ending_year - ys.starting_year), 0 ) 
            ) - 1
        ) * 100 ::NUMERIC,
        2
    ) AS cagr
	FROM
		first_last fl
	INNER JOIN year_stamps ys
    ON
		ys.state = fl.state
),
rank_analysis AS (
	SELECT
		*,
		RANK() OVER(ORDER BY cagr DESC NULLS LAST ) AS rnk
	FROM
		cagr_analysis
)
SELECT
	*
FROM
	rank_analysis
WHERE
	rnk <= 10