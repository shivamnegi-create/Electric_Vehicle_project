 -- What are the peak and low season months for EV sales based on the data from 2022 to 2024? 
 
WITH monthly_sales AS (
	SELECT
		date,
		sum(electric_vehicles_sold) AS total_ev_sold
	FROM
		sales_by_makers
	GROUP BY
		date
	ORDER BY
		date
),
avg_analysis AS (
	SELECT
		*,
		avg(total_ev_sold) OVER () AS total_avg
	FROM
		monthly_sales
)
	SELECT 
	to_char(date, 'YYYY - Mon'),
	total_ev_sold,
	CASE
		WHEN total_ev_sold >= 1.5 * total_avg THEN 'High'
		WHEN total_ev_sold <= 0.8 * total_avg THEN 'Low'
		ELSE 'Medium'
	END AS high_low
FROM
	avg_analysis