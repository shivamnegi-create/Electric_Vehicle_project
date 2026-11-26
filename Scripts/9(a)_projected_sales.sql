/*What is the projected number of EV sales (including 2-wheelers and 4
wheelers) for the top 10 states by penetration rate in 2030, based on the 
compounded annual growth rate (CAGR) from previous years?*/

WITH p_rate AS (
	SELECT 
	state,
	round((100.0 * sum(ss.electric_vehicles_sold )/ NULLIF(sum(ss.total_vehicles_sold ),0))::NUMERIC, 2) AS penetration_rate
	
	FROM sales_by_state ss 
	GROUP BY state
	ORDER BY penetration_rate DESC
	LIMIT 10
	), yearly_sales AS (
	SELECT 
	state,
	dd.fiscal_year,
	sum(ss.electric_vehicles_sold ) AS ev_sold
	
	FROM sales_by_state ss
	JOIN dim_date dd ON dd.date = ss.date
	GROUP BY state, dd.fiscal_year 
	), start_end AS (
	SELECT 
	state,
	min(fiscal_year ) AS start_year,
	max(fiscal_year) AS end_year
	FROM yearly_sales 
	GROUP BY state
	), cagr_analysis AS (
	SELECT 
	p.state,
	p.penetration_rate,
	round((power(
	       max(ys.ev_sold) FILTER (WHERE ys.fiscal_year = se.end_year  )::NUMERIC
	       /nullif( max(ys.ev_sold ) FILTER(WHERE ys.fiscal_year = se.start_year),0),
	 	   1.0 / nullif(se.end_year - se.start_year ,0)
	       ) - 1)::NUMERIC,2) AS cagr
	
	FROM p_rate p
	JOIN yearly_sales ys ON ys.state = p.state 
	JOIN start_end se ON se.state = p.state  
	GROUP BY p.state,p.penetration_rate , se.end_year , se.start_year 
	)
	SELECT 
	ca.state,
	ca.penetration_rate,
	cagr,
	round((max(ys.ev_sold) FILTER (WHERE ys.fiscal_year = end_year  ) * power(1 + cagr, 2030 - end_year )) :: NUMERIC , 2 ) AS projected_sales
	
	
	FROM cagr_analysis ca
	JOIN yearly_sales ys ON ys.state = ca.state 
	JOIN start_end se ON se.state = ca.state
	GROUP BY ca.state, ca.penetration_rate ,cagr,se.end_year , se.start_year 
	