WITH monthly_sales AS (
    SELECT
  
        TO_CHAR(date, 'Mon') AS month_name,
        EXTRACT(YEAR FROM date) AS year,
        SUM(electric_vehicles_sold) AS ev_sold
    FROM sales_by_makers
    GROUP BY
        month_name,
        year
       
),

seasonal_avg AS (
    SELECT
        month_name,
        round(AVG(ev_sold),2) AS avg_ev_sold
    FROM monthly_sales
    GROUP BY  month_name
)

SELECT *
FROM seasonal_avg
ORDER BY avg_ev_sold desc;