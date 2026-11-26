--How do the EV sales and penetration rates in Delhi compare to Karnataka for 2024?
WITH state_sales AS (
	SELECT
		state,
		ss.date,
		sum(electric_vehicles_sold) AS electric_vehicles_sold,
		sum(total_vehicles_sold) AS total_vehicles
	FROM
		sales_by_state ss
	JOIN dim_date dd ON
		dd.date = ss.date
	WHERE
		(
			state = 'Delhi'
				OR state = 'Karnataka'
		)
		AND (
			dd.fiscal_year IN (2024)
		)
	GROUP BY
		state,
		ss.date
)

SELECT
	state,
	to_char(date,'Mon -YYYY') AS month,
	round((100.0 * electric_vehicles_sold / total_vehicles)::NUMERIC , 2) AS penetration_rate
FROM
	state_sales
