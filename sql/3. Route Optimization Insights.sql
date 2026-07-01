-- For each route, calculate: 
-- 1. Average delivery time (in days). 
-- 2. Average traffic delay. 
-- 3. Distance-to-time efficiency ratio: Distance_KM / Average_Travel_Time_Min.

SELECT 
	r.Route_ID,
    r.Start_Location,
    r.End_Location,
    ROUND(AVG(DATEDIFF(o.Actual_Delivery_Date, o.Expected_Delivery_Date)),2) Avg_Delay_Days,
    ROUND(AVG(Traffic_Delay_Min),2) Avg_Traffic_Delay_Min,
    ROUND(Distance_KM/Average_Travel_Time_Min, 2) AS Distance_Time_Efficency
FROM routes r
JOIN orders o
ON r.Route_ID = o.Route_ID
GROUP BY r.Route_ID
ORDER BY Avg_Traffic_Delay_Min DESC;

-- Identify 3 routes with the worst efficiency ratio.
SELECT 
	r.Route_ID,
    r.Start_Location,
    r.End_Location,
    ROUND(Distance_KM/Average_Travel_Time_Min, 2) AS Distance_Time_Efficency
FROM routes r
JOIN orders o
ON r.Route_ID = o.Route_ID
GROUP BY r.Route_ID
ORDER BY Distance_Time_Efficency
LIMIT 3;

-- Find routes with >20% delayed shipments.
SELECT 
	r.Route_ID,
    r.Start_Location,
    r.End_Location,
    ROUND(AVG(Traffic_Delay_Min),2) Avg_Traffic_Delay_Min,
    ROUND(Distance_KM/Average_Travel_Time_Min, 2) AS Distance_Time_Efficency,
    COUNT(o.Order_ID) as Total_Order,
    SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Orders, 
    ROUND(SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) * 100 /COUNT(o.Order_ID), 2) AS Delayed_Percent
FROM routes r
JOIN orders o
ON r.Route_ID = o.Route_ID
GROUP BY r.Route_ID
HAVING Delayed_Percent >20
ORDER BY Delayed_Percent DESC;

-- Recommendation
SELECT 
	r.Route_ID,
    r.Start_Location,
    r.End_Location,
    ROUND(AVG(Traffic_Delay_Min),2) Avg_Traffic_Delay_Min,
    ROUND(Distance_KM/Average_Travel_Time_Min, 2) AS Distance_Time_Efficency,
    COUNT(o.Order_ID) as Total_Order,
    SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Orders, 
    ROUND(SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) * 100 /COUNT(o.Order_ID), 2) AS Delayed_Percent,
    CASE 
		WHEN ROUND(SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) * 100 /COUNT(o.Order_ID), 2) > 50 AND 
			 ROUND(Distance_KM/Average_Travel_Time_Min, 2) < 1
             THEN 'HIGH PRIORITY - Reroute Immediately'
		WHEN ROUND(SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) * 100 /COUNT(o.Order_ID), 2) > 20 AND 
			 ROUND(Distance_KM/Average_Travel_Time_Min, 2) < 2
             THEN 'MEDIUM PRIORITY - Review and Optimize'
		ELSE 
			'Monitor'
		END AS Recommendation
FROM routes r
JOIN orders o
ON r.Route_ID = o.Route_ID
GROUP BY r.Route_ID
HAVING Delayed_Percent >20
ORDER BY Delayed_Percent DESC;
