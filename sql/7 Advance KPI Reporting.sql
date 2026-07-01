-- Calculate KPIs using SQL queries: 
-- 1. Average Delivery Delay per Region (Start_Location). 
SELECT 
    r.Start_Location AS region, 
    COUNT(o.Order_ID) AS total_orders, 
    SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS 
delayed_orders, 
    ROUND(AVG( 
        CASE WHEN o.Delivery_Status = 'Delayed' 
             THEN DATEDIFF(o.Actual_Delivery_Date, o.Expected_Delivery_Date) 
             ELSE 0 END 
    ), 2) AS avg_delay_days_all, 
    ROUND(AVG( 
        CASE WHEN o.Delivery_Status = 'Delayed' 
             THEN DATEDIFF(o.Actual_Delivery_Date, o.Expected_Delivery_Date) 
        END 
    ), 2) AS avg_delay_days_delayed_only, 
    ROUND(MAX(DATEDIFF(o.Actual_Delivery_Date, o.Expected_Delivery_Date)), 0) AS max_delay_days 
FROM Orders o 
JOIN Routes r ON o.Route_ID = r.Route_ID 
GROUP BY r.Start_Location 
ORDER BY avg_delay_days_delayed_only DESC; 

-- 2. On-Time Delivery % = (Total On-Time Deliveries / Total Deliveries) * 100
SELECT 
	'Order Anaysis' AS Order_Info,
	COUNT(*) AS Total_Orders,
	SUM(CASE WHEN delivery_status = 'Delayed' THEN 1 ELSE 0 END) AS Order_Delayed,
    ROUND(SUM(CASE WHEN delivery_status = 'Delayed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS 'Order_Delayed (%)',
    SUM(CASE WHEN delivery_status = 'On Time' THEN 1 ELSE 0 END) AS Order_On_Time,
    ROUND(SUM(CASE WHEN delivery_status = 'On Time' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS 'Order_On_Time (%)'
FROM orders;

-- 3. Average Traffic Delay per Route.
SELECT 
    r.Route_ID, 
    r.Start_Location, 
    r.End_Location, 
    r.Distance_KM, 
    ROUND(AVG(r.Traffic_Delay_Min), 2) AS avg_traffic_delay_min, 
    ROUND(AVG(r.Traffic_Delay_Min) / 60, 2) AS avg_traffic_delay_hrs, 
	ROUND(AVG(r.Traffic_Delay_Min) / NULLIF(r.Distance_KM, 0), 2) AS delay_per_km, 
	RANK() OVER (ORDER BY AVG(r.Traffic_Delay_Min) DESC) AS traffic_rank 
FROM Routes r 
GROUP BY r.Route_ID, r.Start_Location, r.End_Location, r.Distance_KM 
ORDER BY avg_traffic_delay_min DESC; 

-- Add on API
-- On-Time Delivery % = (Total On-Time Deliveries / Total Deliveries) * 100 per route
SELECT 
    'OVERALL' AS scope, 
    COUNT(*) AS total_deliveries, 
    SUM(CASE WHEN Delivery_Status = 'On Time' THEN 1 ELSE 0 END) AS 
on_time_deliveries, 
    SUM(CASE WHEN Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS 
delayed_deliveries, 
    ROUND( 
        SUM(CASE WHEN Delivery_Status = 'On Time' THEN 1 ELSE 0 END) * 100.0 
        / COUNT(*), 2 
    ) AS on_time_delivery_pct 
FROM Orders 

UNION ALL 
  -- Per-Route On-Time Delivery KPI 
SELECT 
    o.Route_ID AS scope, 
    COUNT(*) AS total_deliveries, 
    SUM(CASE WHEN o.Delivery_Status = 'On Time' THEN 1 ELSE 0 END) AS 
on_time_deliveries, 
    SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS 
delayed_deliveries, 
    ROUND( 
        SUM(CASE WHEN o.Delivery_Status = 'On Time' THEN 1 ELSE 0 END) * 100.0 
        / NULLIF(COUNT(*), 0), 2 
    ) AS on_time_delivery_pct 
FROM Orders o 
GROUP BY o.Route_ID 
ORDER BY on_time_delivery_pct DESC;

