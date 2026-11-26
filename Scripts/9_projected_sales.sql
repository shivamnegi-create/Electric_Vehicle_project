/*What is the projected number of EV sales (including 2-wheelers and 4
wheelers) for the top 10 states by penetration rate in 2030, based on the 
compounded annual growth rate (CAGR) from previous years?*/

WITH state_sales AS (           
	SELECT
		state,
		sum(electric_vehicles_sold) AS total_ev_sold,
		sum(total_vehicles_sold) AS total_vehicles_sold
	FROM
		sales_by_state ss
	JOIN dim_date dd ON
		ss.date = dd.date
	WHERE
		dd.fiscal_year = 2024
	GROUP BY
		state
),
p_rate AS (                  
	SELECT
		state,
		round((100.0 * total_ev_sold / total_vehicles_sold) :: NUMERIC , 2 ) AS penetration_rate
	FROM
		state_sales
	ORDER BY
		penetration_rate DESC
	LIMIT 10
) ,
fiscal_sales AS (               
	SELECT
		p.state,
		dd.fiscal_year,
		sum(ss.electric_vehicles_sold) AS total_ev_sold
	FROM
		sales_by_state ss
	JOIN dim_date dd ON
		ss.date = dd.date
	INNER JOIN p_rate p ON p.state = ss.state 
	GROUP BY
		p.state,
		dd.fiscal_year
		
),
first_last AS (             
	SELECT
		state,
		FIRST_VALUE(total_ev_sold) OVER (
			PARTITION BY state
		ORDER BY
			fiscal_year
		) AS starting_value,
		LAST_VALUE(total_ev_sold) OVER (
			PARTITION BY state
		ORDER BY
			fiscal_year 
	ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
		) AS ending_value
	FROM
		fiscal_sales
) ,
year_stamps AS (
	SELECT
		state,
		min(fiscal_year) AS starting_year,
		max(fiscal_year) AS ending_year
	FROM
		fiscal_sales
	GROUP BY
		state
),
cagr_analysis AS (
	SELECT
		DISTINCT 
	fl.state,
		fl.ending_value,
		ys.ending_year,
		round (
			(
				power(fl.ending_value :: NUMERIC / NULLIF(fl.starting_value, 0 ) , 1.0 / NULLIF ( (ys.ending_year - ys.starting_year ), 0 ) )- 1
			) :: NUMERIC ,
			2
		) AS cagr
	FROM
		first_last fl
	INNER JOIN year_stamps ys ON
		ys.state = fl.state
)
	SELECT 
	p.state,
	p.penetration_rate,
	ca.cagr,
	round((ending_value * power(1 + cagr, 2030 - ending_year )) :: NUMERIC , 2 ) AS projected_sales
FROM
	cagr_analysis ca 
	INNER JOIN p_rate p ON ca.state  = p.state 