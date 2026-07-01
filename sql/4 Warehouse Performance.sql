-- Find the top 3 warehouses with the highest average processing time. 
SELECT
	o.Warehouse_ID,
    w.Location,
	ROUND(AVG(Processing_Time_Min),2) AS Avg_Processing_Time
FROM warehouses w
JOIN orders o
ON o.Warehouse_ID = w.Warehouse_ID
GROUP BY o.Warehouse_ID
ORDER BY Avg_Processing_Time DESC, w.Location
LIMIT 3;

-- Calculate total vs. delayed shipments for each warehouse. 
SELECT 
	w.Warehouse_ID,
    w.Location,
    COUNT(o.Order_ID) as Total_Order,
    SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Orders, 
    ROUND(SUM(CASE WHEN o.Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) * 100 /COUNT(o.Order_ID), 2) AS Delayed_Percent
FROM warehouses w
JOIN orders o
ON w.Warehouse_ID = o.Warehouse_ID
GROUP BY w.Warehouse_ID
ORDER BY Delayed_Percent desc;

-- Use CTEs to find bottleneck warehouses where processing time > global average. 

-- CTE Query
WITH GlobalAverage AS ( 
    SELECT AVG(Processing_Time_Min) AS global_avg_processing_time 
    FROM Warehouses 
), 
WarehouseStats AS ( 
    SELECT 
        w.Warehouse_ID, 
        w.Location, 
        ROUND(AVG(w.Processing_Time_Min), 2) AS avg_processing_time
    FROM Warehouses w 
    LEFT JOIN Orders o ON w.Warehouse_ID = o.Warehouse_ID 
    GROUP BY w.Warehouse_ID, w.Location 
) 
-- Main Query
SELECT 
    ws.Warehouse_ID, 
    ws.Location, 
    ws.avg_processing_time, 
    ROUND(ga.global_avg_processing_time, 2) AS global_avg, 
    ROUND(ws.avg_processing_time - ga.global_avg_processing_time, 2) AS 
above_avg_by, 
    'BOTTLENECK' AS status 
FROM WarehouseStats ws 
CROSS JOIN GlobalAverage ga 
WHERE ws.avg_processing_time > ga.global_avg_processing_time 
ORDER BY ws.avg_processing_time DESC; 

-- Rank warehouses based on on-time delivery percentage.
SELECT 
    o.Warehouse_ID, 
    w.Location, 
    COUNT(o.Order_ID) AS total_shipments, 
    SUM(CASE WHEN o.Delivery_Status = 'On Time' THEN 1 ELSE 0 END) AS 
on_time_count, 
    ROUND( 
        SUM(CASE WHEN o.Delivery_Status = 'On Time' THEN 1 ELSE 0 END) * 100.0 
        / NULLIF(COUNT(o.Order_ID), 0), 2 
    ) AS on_time_pct, 
    RANK() OVER ( 
        ORDER BY 
            SUM(CASE WHEN o.Delivery_Status = 'On Time' THEN 1 ELSE 0 END) * 100.0 
            / NULLIF(COUNT(o.Order_ID), 0) DESC 
    ) AS performance_rank 
FROM Orders o 
JOIN Warehouses w ON o.Warehouse_ID = w.Warehouse_ID 
GROUP BY o.Warehouse_ID, w.Location 
ORDER BY performance_rank; 
