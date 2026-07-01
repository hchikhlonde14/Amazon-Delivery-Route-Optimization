SELECT * 
FROM orders;

-- Calculate delivery delay (in days) for each order

SELECT 
	Order_ID,
    Order_Date,
    Actual_Delivery_Date,
    Expected_Delivery_Date,
    Delivery_Status,
    DATEDIFF(Actual_Delivery_Date, Expected_Delivery_Date) AS Delivery_Delay_Days,
    CASE 
		WHEN DATEDIFF(Actual_Delivery_Date, Expected_Delivery_Date) > 0 THEN 'Delayed'
		WHEN DATEDIFF(Actual_Delivery_Date, Expected_Delivery_Date) = 0 THEN 'On Time'
		ELSE 'Early'
    END Delivery_Performance
FROM Orders
ORDER BY Delivery_Delay_Days DESC;

-- find top 10 delayed routes based on average delay days routes
SELECT 
	o.Route_ID,
	r.start_location AS start_location,
    r.end_location AS end_location,
    COUNT(o.Order_ID) AS Total_Orders,
    SUM(CASE 
		WHEN o.Delivery_Status = 'Delayed' THEN 1 
        ELSE 0 
        END) Delayed_Orders,
    ROUND(AVG(CASE 
			WHEN o.Delivery_Status = 'Delayed' THEN DATEDIFF(Actual_Delivery_Date, Expected_Delivery_Date) 
            END),2) AS Avg_Delayed_Days,
	ROUND(SUM(CASE 
		WHEN o.Delivery_Status = 'Delayed' THEN 1 
        ELSE 0 
        END) * 100.0 /COUNT(o.Order_ID),2) Delayed_Orders_Percent
FROM Orders o
INNER JOIN Routes r
ON o.Route_ID = r.Route_ID
GROUP BY o.Route_ID , r.start_location , r.end_location
ORDER BY Avg_Delayed_Days DESC
LIMIT 10;

-- Use window function to rank all orders by delay within each warehouse
SELECT
	o.Order_ID,
    o.Customer_ID,
	o.Warehouse_ID,
	w.location AS Warehouse_location,
	DATEDIFF(o.Actual_Delivery_Date, o.Expected_Delivery_Date) AS Delivery_Delay_Days,
	DENSE_RANK() OVER (PARTITION BY o.Warehouse_ID 
				ORDER BY DATEDIFF(o.Actual_Delivery_Date, o.Expected_Delivery_Date) DESC) AS Delay_Rank
FROM Orders o
INNER JOIN Warehouses w
ON o.Warehouse_ID = w.Warehouse_ID
ORDER BY o.warehouse_ID;


