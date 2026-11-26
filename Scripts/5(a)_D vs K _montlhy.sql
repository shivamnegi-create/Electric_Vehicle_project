--How do the EV sales and penetration rates in Delhi compare to Karnataka for 2024?

	SELECT
		state,
		to_char(ss.date,'Mon-YYYY'),
		round((100.0 * sum(electric_vehicles_sold) / sum(total_vehicles_sold))::NUMERIC, 2) AS penetration_rate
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

