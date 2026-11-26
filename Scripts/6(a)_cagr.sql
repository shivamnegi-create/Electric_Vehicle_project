-- List down the compounded annual growth rate (CAGR) in 4-wheeler units for the top 5 makers from 2022 to 2024.

WITH top_makers AS (
	SELECT 
	sm.maker,
	sum(sm.electric_vehicles_sold ) AS total_ev_sold
	
	
	FROM sales_by_makers sm
	JOIN dim_date dd ON dd.date = sm.date
	WHERE (dd.fiscal_year IN (2022, 2023, 2024))
	AND (sm.vehicle_category = '4-Wheelers')
	GROUP BY maker
	ORDER BY total_ev_sold DESC
	LIMIT 5
	), sales AS (
	SELECT 
	sm.maker,
	dd.fiscal_year,
	sum(sm.electric_vehicles_sold ) AS ev_sold
	
	
	FROM sales_by_makers sm
	JOIN dim_date dd ON dd.date = sm.date 
	WHERE (dd.fiscal_year IN (2022,2023,2024))
	AND (sm.vehicle_category = '4-Wheelers')
	GROUP BY sm.maker,dd.fiscal_year 
	), start_end AS (
	SELECT 
	maker,
	min(s.fiscal_year ) AS start_year,
	max(s.fiscal_year ) AS end_year
	
	FROM sales s
	GROUP BY maker
	)
	SELECT 
	s.maker,
	tm.total_ev_sold,
	round(
			(
			power(max(ev_sold)filter (WHERE s.fiscal_year = se.end_year):: NUMERIC /
	     	nullif( max(ev_sold) filter(WHERE s.fiscal_year = se.start_year ), 0),
	         1.0/(se.end_year - se.start_year) )- 1) * 100 ::NUMERIC , 2) AS cagr
	     
	 
	
	FROM top_makers tm
	JOIN sales s ON s.maker = tm.maker 
	JOIN start_end se ON se.maker = tm.maker
	GROUP BY s.maker, tm.total_ev_sold, se.start_year , se.end_year 
	ORDER BY total_ev_sold DESC 
	
