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
), 
year_stamps AS (
	SELECT
		state,
		min(fiscal_year) AS start_year,
		max(fiscal_year) AS end_year
	FROM
		state_sales
	GROUP BY
		state
)
SELECT 
ss.state,
round((power(max(ss.total_vehicles_sold ) FILTER (WHERE ss.fiscal_year = ys.end_year):: NUMERIC/ 
     nullif(max(ss.total_vehicles_sold) filter(WHERE ss.fiscal_year = ys.start_year), 0) ,
      1.0/ NULLIF((ys.end_year - ys.start_year),0) ) - 1) * 100 :: NUMERIC, 2) AS cagr

FROM state_sales ss
INNER JOIN  year_stamps ys ON ss.state  = ys.state
GROUP BY ss.state, ys.start_year , ys.end_year 
ORDER BY cagr DESC NULLS LAST
LIMIT 10
