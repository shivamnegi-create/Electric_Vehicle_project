 -- List the states with negative penetration (decline) in EV sales from 2022 to 2024?
 WITH state_vehicle AS (
	SELECT
		dd.fiscal_year ,
		ss.state,
		sum(ss.electric_vehicles_sold) AS ev_sold,
		sum(ss.total_vehicles_sold) AS vehicle_sold
	FROM
		sales_by_state ss
	JOIN dim_date dd ON
		dd.date = ss.date
	GROUP BY
		fiscal_year,
		state
),
p_rate AS (
	SELECT
		*,
		
		round (
			(
				100.0 * ev_sold / NULLIF(vehicle_sold, 0 )
			)::NUMERIC ,
			2
		) AS penetration_rate
	FROM
		state_vehicle
),
p_comparison AS (
	SELECT
		state,
		max(CASE WHEN fiscal_year = 2022 THEN penetration_rate END ) AS p2022,
		max(CASE WHEN fiscal_year = 2024 THEN penetration_rate END ) AS p2024
	FROM
		p_rate
	GROUP BY
		state
)
	SELECT 
	
	*
FROM
	p_comparison
WHERE
	p2022 > p2024