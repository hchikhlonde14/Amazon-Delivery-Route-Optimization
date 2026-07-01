-- For each order, list the last checkpoint and time. 
SELECT 
	t.Order_ID,
    t.shipment_id,
    t.Checkpoint,
    t.Checkpoint_Time,
    t.Delay_Reason,
    t.Delivery_Status,
    checkpoints_per_order
FROM(
SELECT 
	st.Order_ID,
    st.shipment_id,
    st.Checkpoint,
    st.Checkpoint_Time,
    st.Delay_Reason,
    o.Delivery_Status,
    COUNT(st.shipment_id) OVER (PARTITION BY o.order_id) checkpoints_per_order,
    ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY st.Checkpoint_Time desc,st.Checkpoint DESC) Rank_checkpoint
FROM shipment_tracking st
JOIN orders o
ON o.Order_ID = st.order_ID) T
WHERE rank_checkpoint = 1;

-- Find the most common delay reasons (excluding None). 
SELECT 
    st.Delay_Reason,
    COUNT(*) AS Frequency,
    ROUND(COUNT(*) * 100.0/ (SELECT COUNT(*) 
							 FROM shipment_tracking
                             WHERE Delay_Reason != 'None'),2) AS Percent_of_Delay
FROM shipment_tracking st
GROUP BY st.Delay_Reason
HAVING st.Delay_Reason != 'None'
ORDER BY frequency DESC;

-- Identify orders with >2 delayed checkpoints  
SELECT 
    st.Order_ID, 
    o.Warehouse_ID, 
    o.Route_ID, 
    o.Delivery_Status, 
    COUNT(*) AS total_delay_checkpoints, 
    GROUP_CONCAT(st.Delay_Reason ORDER BY st.Checkpoint_Time SEPARATOR ', ') AS delay_reasons_sequence 
FROM Shipment_Tracking st 
JOIN Orders o 
ON st.Order_ID = o.Order_ID 
WHERE st.Delay_Reason != 'None' 
GROUP BY st.Order_ID, o.Warehouse_ID, o.Route_ID, o.Delivery_Status 
HAVING COUNT(*) > 2 and o.Delivery_status = 'Delayed'
ORDER BY total_delay_checkpoints DESC;
