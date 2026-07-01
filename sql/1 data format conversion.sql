-- Checking for duplicate rows in all table
SELECT 
	Order_ID,
    COUNT(*) 
FROM Orders
GROUP BY Order_ID
HAVING COUNT(*) > 1;

SELECT 
	AGENT_ID,
    COUNT(*) 
FROM delivery_agents
GROUP BY Agent_ID
HAVING COUNT(*) > 1;

SELECT 
	ROUTE_ID,
    COUNT(*) 
FROM routes
GROUP BY Route_ID
HAVING COUNT(*) > 1;

SELECT 
	Shipment_id,
    COUNT(*) 
FROM shipment_tracking
GROUP BY shipment_id
HAVING COUNT(*) > 1;

SELECT 
	Warehouse_id,
    COUNT(*) 
FROM warehouses
GROUP BY Warehouse_ID
HAVING COUNT(*) > 1;

-- checking for date formats
SELECT
	order_id,
	Order_Date,
    expected_delivery_date,
    actual_delivery_date
from orders;

SELECT 
	Shipment_ID,
    checkpoint_time
FROM shipment_tracking;


-- checking for nulls and modifying data types for columns
SELECT * 
FROM Orders;


ALTER TABLE Orders
	MODIFY COLUMN Order_ID 					VARCHAR(20) UNIQUE NOT NULL PRIMARY KEY,
	MODIFY COLUMN Customer_ID 				VARCHAR(20) NOT NULL,
	MODIFY COLUMN Warehouse_ID 				VARCHAR(20) NOT NULL,
	MODIFY COLUMN Route_ID 					VARCHAR(20) NOT NULL,
	MODIFY COLUMN Order_Date 				DATE NOT NULL,
	MODIFY COLUMN Expected_Delivery_Date 	DATE NOT NULL,
	MODIFY COLUMN Actual_Delivery_Date 		DATE ,
	MODIFY COLUMN Delivery_Status 			VARCHAR(20);

SELECT * FROM delivery_agents;

ALTER TABLE delivery_agents
MODIFY COLUMN Agent_ID VARCHAR(20) NOT NULL PRIMARY KEY,
MODIFY COLUMN Route_ID VARCHAR(20) NOT NULL,
MODIFY COLUMN Shift_Hours INT NOT NULL,
MODIFY COLUMN Avg_Speed_KM_HR DECIMAL(10,2) NOT NULL,
MODIFY COLUMN On_Time_Percentage DECIMAL(10,2) NOT NULL;

SELECT * FROM routes
where Traffic_Delay_Min is null;

ALTER TABLE routes
MODIFY COLUMN Route_ID VARCHAR(20) NOT NULL PRIMARY KEY,
MODIFY COLUMN Start_Location VARCHAR(100) NOT NULL,
MODIFY COLUMN End_Location VARCHAR(100) NOT NULL,
MODIFY COLUMN Distance_KM DECIMAL(10,2) NOT NULL,
MODIFY COLUMN Average_Travel_Time_Min DECIMAL(10,2),
MODIFY COLUMN Traffic_Delay_Min DECIMAL(10,2);

SELECT * FROM shipment_tracking
where Delay_Reason is null;


ALTER TABLE shipment_tracking
MODIFY COLUMN shipment_id VARCHAR(20) NOT NULL PRIMARY KEY,
MODIFY COLUMN order_ID VARCHAR(20) NOT NULL ,
MODIFY COLUMN Checkpoint VARCHAR(50) NOT NULL,
MODIFY COLUMN Checkpoint_Time DATETIME NOT NULL,
MODIFY COLUMN Delay_Reason VARCHAR(50) NOT NULL; 

SELECT * FROM warehouses
WHERE Dispatch_Time IS NULL;

ALTER TABLE warehouses
MODIFY COLUMN Warehouse_ID VARCHAR(20) NOT NULL PRIMARY KEY,
MODIFY COLUMN Location VARCHAR(100) NOT NULL,
MODIFY COLUMN Processing_Time_Min INT NOT NULL,
MODIFY COLUMN Dispatch_Time TIME NOT NULL;

-- flag records with where actual_delivery_date is before order_date
SELECT *
FROM (
SELECT
	order_id,
	Order_Date,
    expected_delivery_date,
    actual_delivery_date,
    CASE
		WHEN Actual_Delivery_Date < Order_Date THEN 'Invalid'
        ELSE 'Valid'
	END flag_date
from orders) T
where flag_date = 'Invalid';

-- ADDING Foreign keys to tables
ALTER TABLE Orders
ADD CONSTRAINT fk_orders_routes
FOREIGN KEY (Route_ID) REFERENCES Routes(Route_ID);

ALTER TABLE Orders
ADD CONSTRAINT fk_orders_warehouses
FOREIGN KEY (Warehouse_ID) REFERENCES warehouses(warehouse_ID);

ALTER TABLE delivery_agents
ADD CONSTRAINT fk_agents_routes
FOREIGN KEY (Route_ID) REFERENCES Routes(Route_ID);

ALTER TABLE shipment_tracking
ADD CONSTRAINT fk_shipment_orders
FOREIGN KEY (Order_ID) REFERENCES orders(Order_ID);