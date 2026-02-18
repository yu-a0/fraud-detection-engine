-- Determine the distance between two transactions. Then, put the time and distance together
-- Calculate Distance and Km per minute between two transactions (>15Km is marked as suspicious) 

--DROP VIEW IF EXISTS movement_staged;
--DROP VIEW IF EXISTS velocity_alerts;

CREATE VIEW velocity_alerts AS
WITH movement_staged AS (
	SELECT
		tx_id						-- tx = transactions
		, user_id
		, lat						AS crnt_lat
		, lon						AS crnt_long
		, tx_time					AS crnt_time
		, LAG(lat) OVER(			-- LAG() provides access to a row at a specified physical offset before the current row
			PARTITION BY user_id	-- PARTITION BY divides the result set into discrete "buckets" or partitions
			ORDER BY tx_time
		) 							AS prev_lat
		, LAG(lon) OVER(
			PARTITION BY user_id
			ORDER BY tx_time
		) 							AS prev_long
		, LAG(tx_time) OVER(
			PARTITION BY user_id
			ORDER BY tx_time
		)							AS prev_time
	FROM transactions
),
velocity_calc AS (
	SELECT
		*
		, CAST((					-- CAST(expression AS type) converts a value from one data type to another
		julianday(crnt_time)		-- julianday() converts a date/time string
		- julianday(prev_time)) 
		* 1440 AS INTEGER)			AS mins_since_last_tx
		, ROUND(
			(SQRT(					-- Simple Euclidean Distance: sqrt((lat2-lat1)^2 + (long2-long1)^2)
				POWER(crnt_lat - prev_lat, 2)
				+ POWER(crnt_long - prev_long, 2)
			) * 111), 2)				AS approx_km -- Multiply by 111 to approximate KM
	FROM movement_staged
	WHERE prev_lat IS NOT NULL
)
SELECT
	*
	, CASE
		WHEN mins_since_last_tx = 0 THEN 999	-- Avoids division by zero
		ELSE ROUND(approx_km / mins_since_last_tx, 2)
	END 							AS km_per_min -- Anything over 15km/min is suspicious
FROM velocity_calc
WHERE km_per_min > 15;