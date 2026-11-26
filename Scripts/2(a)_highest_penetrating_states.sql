--Identify the top 5 states with the highest penetration rate in 2-wheeler 
-- and 4-wheeler EV sales in FY 2024. 
WITH state_vehicle AS (
	SELECT 
	ss.vehicle_category,
	ss.state,
	round ((100.0 * sum(ss.electric_vehicles_sold)  / NULLIF(sum(ss.total_vehicles_sold), 0 ) )::NUMERIC , 2)  AS penetration_rate
	
	FROM sales_by_state ss
	JOIN dim_date dd ON ss.date = dd.date 
	WHERE dd.fiscal_year = 2024
	GROUP BY vehicle_category, state 
	), rank_analysis AS (
	SELECT 
	*,
	RANK() over(PARTITION BY vehicle_category ORDER BY penetration_rate desc) AS rnk
	
	FROM state_vehicle
	)
	
	SELECT 
	vehicle_category ,
	state,
	penetration_rate,
	rnk
	
	FROM rank_analysis 
	WHERE rnk<=5
