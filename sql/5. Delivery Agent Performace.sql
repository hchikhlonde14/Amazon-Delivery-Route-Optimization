-- Rank agents (per route) by on-time delivery percentage  
SELECT 
	da.Agent_ID,
    da.Route_ID,
    da.Shift_Hours,
    r.Start_Location,
    r.End_Location,
    da.On_Time_Percentage,
    RANK() OVER (PARTITION BY Route_ID ORDER BY On_Time_Percentage DESC) rank_within_route,
    DENSE_RANK() OVER (ORDER BY On_Time_Percentage DESC) Overall_route_rank
FROM delivery_agents da
INNER JOIN routes r
ON da.Route_ID = r.Route_ID;

-- Find agents with on-time % < 80%. 
SELECT 
    da.Agent_ID, 
    da.Route_ID, 
    r.Start_Location, 
    r.End_Location, 
    da.Shift_Hours, 
    da.Avg_Speed_KM_HR, 
    da.On_Time_Percentage, 
    CASE 
        WHEN da.On_Time_Percentage < 60 THEN 'CRITICAL - Immediate Review' 
        WHEN da.On_Time_Percentage < 70 THEN 'POOR - Action Required' 
        WHEN da.On_Time_Percentage < 80 THEN 'BELOW TARGET - Monitor Closely' 
    END AS performance_flag,
    COUNT(*) OVER () AS agents_below_80_pct
FROM Delivery_Agents da 
JOIN Routes r ON da.Route_ID = r.Route_ID 
WHERE da.On_Time_Percentage < 80 
ORDER BY da.On_Time_Percentage ASC; 

-- Compare average speed of top 5 vs bottom 5 agents using subqueries.

-- Top 5 Agents
SELECT 'Top 5 Agents' AS agent_group, 
       ROUND(AVG(Avg_Speed_KM_HR), 2) AS avg_speed_kmh, 
       ROUND(AVG(On_Time_Percentage), 2) AS avg_on_time_pct, 
       MIN(Avg_Speed_KM_HR) AS min_speed, 
       MAX(Avg_Speed_KM_HR) AS max_speed 
FROM ( 
    SELECT Agent_ID, Avg_Speed_KM_HR, On_Time_Percentage 
    FROM Delivery_Agents 
    ORDER BY On_Time_Percentage DESC 
    LIMIT 5 
) AS top_agents 
  
UNION ALL 
-- Bottom 5 Agents
SELECT 'Bottom 5 Agents' AS agent_group, 
       ROUND(AVG(Avg_Speed_KM_HR), 2) AS avg_speed_kmh, 
       ROUND(AVG(On_Time_Percentage), 2) AS avg_on_time_pct, 
MIN(Avg_Speed_KM_HR) AS min_speed, 
MAX(Avg_Speed_KM_HR) AS max_speed 
FROM ( 
SELECT Agent_ID, Avg_Speed_KM_HR, On_Time_Percentage 
FROM Delivery_Agents 
ORDER BY On_Time_Percentage ASC 
LIMIT 5 
) AS bottom_agents; 