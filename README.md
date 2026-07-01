# Logistics Optimization for Delivery Routes – Amazon

SQL-driven analytics project that investigates delivery delays across Amazon's logistics network — warehouses, routes, delivery agents, and shipment checkpoints — to identify inefficiencies and recommend data-backed optimizations.

**Author:** Himanshu Chikhlonde

## Project Overview

Amazon's logistics network handles millions of daily shipments through warehouses, fulfillment centers, and last-mile delivery partners. This project uses SQL to analyze relational logistics data and answer key operational questions:

- Where are delays happening, and what's causing them (route congestion, warehouse processing, agent performance)?
- Which routes and warehouses are the biggest bottlenecks?
- Are delivery agents contributing to delays, and how do top performers differ from bottom performers?
- What concrete actions would reduce delay rates?

## Dataset

Five relational tables make up the dataset:

| Table | Description |
|---|---|
| **Orders** | Order-level records with order/expected/actual delivery dates and delivery status |
| **Routes** | Route distance, average travel time, and traffic delay between locations |
| **Warehouses** | Warehouse processing time, dispatch time, and location |
| **Delivery Agents** | Agent shift hours, average speed, and on-time delivery percentage |
| **Shipment Tracking** | Checkpoint-level tracking with timestamps and delay reasons |

## Repository Contents

| File | Description |
|---|---|
| `All_tasks_by_Himanshu_Chikhlonde.sql` | Full SQL script covering all 7 analysis tasks |
| `Logistics_Optimization_for_Delivery_Routes_Amazon.pptx` | Presentation of queries, results, and insights |

## Analysis Approach

The SQL script is organized into the following stages:

### 1. Data Cleaning & Preparation
- Checked all five tables for duplicate primary-key records
- Standardized data types and enforced `NOT NULL` / `PRIMARY KEY` constraints via `ALTER TABLE`
- Flagged invalid records where `Actual_Delivery_Date` preceded `Order_Date`
- Added foreign key constraints to enforce referential integrity between Orders, Routes, Warehouses, Delivery Agents, and Shipment Tracking

### 2. Delivery Delay Analysis
- Calculated per-order delivery delay in days using `DATEDIFF`, classifying each order as Delayed / On Time / Early
- Identified the top 10 most delayed routes by average delay days
- Used `DENSE_RANK()` window functions to rank every order by delay within its warehouse

### 3. Route Optimization Insights
- Computed average delay days, average traffic delay, and a distance-to-time efficiency ratio (`Distance_KM / Average_Travel_Time_Min`) per route
- Identified the 3 least efficient routes
- Flagged routes with more than 20% delayed shipments
- Built a rule-based recommendation query (`HIGH PRIORITY` / `MEDIUM PRIORITY` / `Monitor`) combining delay rate and efficiency ratio

### 4. Warehouse Performance
- Ranked the top 3 warehouses by average processing time
- Compared total vs. delayed shipments per warehouse
- Used a CTE to identify "bottleneck" warehouses whose processing time exceeds the global average
- Ranked all warehouses by on-time delivery percentage using `RANK()`

### 5. Delivery Agent Performance
- Ranked agents within each route and overall by on-time delivery percentage (`RANK()` / `DENSE_RANK()`)
- Flagged agents below 80% on-time performance with severity tiers (Critical / Poor / Below Target)
- Compared average speed of the top 5 vs. bottom 5 agents using subqueries

### 6. Shipment Tracking Analytics
- Used `ROW_NUMBER()` to surface the last checkpoint and timestamp for each order
- Aggregated the most common delay reasons (excluding "None") with percentage share
- Identified orders with more than 2 delayed checkpoints using `GROUP_CONCAT` to show the delay sequence

### 7. Advanced KPI Reporting
- Average delivery delay per region (route start location)
- Overall and per-route on-time delivery percentage
- Average traffic delay per route, including delay-per-km and a traffic ranking

## Key Findings

- **Roughly 45% of orders were delivered late**, indicating a systemic delay problem rather than isolated incidents.
- A large share of routes exceed a 20% delay rate, and several combine high delay percentages with poor distance-to-time efficiency — these are the top candidates for immediate rerouting.
- Certain warehouses show processing times well above the network average, pointing to internal process bottlenecks rather than external (traffic) causes.
- The gap in average speed between the top 5 and bottom 5 delivery agents is small (~4 km/hr), yet it corresponds to a much larger difference in on-time performance — suggesting route assignment, not just agent speed, drives delay.
- Sorting delay is the most frequent reason for checkpoint-level delays, and orders with multiple delayed checkpoints correlate strongly with overall delivery failure.

## Recommendations

1. **Reroute immediately** — routes with >50% delayed orders and efficiency below 1 km/min.
2. **Warehouse process review** — for warehouses with processing time above the network average, benchmark against best-performing warehouses and apply their processing patterns.
3. **Agent reallocation & training** — retrain or reassign agents below 80% on-time performance; rebalance agent-to-route assignments to close the speed/delay gap.
4. **Reduce sorting delay** — standardize sorting procedures at checkpoints and cut unnecessary checkpoints to shorten the shipment path.
5. **Ongoing monitoring** — track on-time %, traffic delay, and warehouse processing time as recurring KPIs to catch regressions early.

## Tools & Techniques Used

- SQL (MySQL syntax): `JOIN`s, aggregations, `CASE` logic, subqueries
- Window functions: `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, `COUNT() OVER()`
- CTEs (`WITH` clauses) for bottleneck detection
- Data cleaning: duplicate detection, constraint enforcement, date validation
- PowerPoint for presenting query results and visual insights

## How to Use

1. Load the five source tables (Orders, Routes, Warehouses, Delivery Agents, Shipment Tracking) into a MySQL-compatible database.
2. Run `All_tasks_by_Himanshu_Chikhlonde.sql` sequentially — the script cleans the data first, then runs each analysis task in order.
3. Refer to the accompanying `.pptx` for formatted results, charts, and the full write-up of insights.
