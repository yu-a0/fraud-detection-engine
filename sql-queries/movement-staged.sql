-- Determine the minutes between two transactions
-- Calculate minutes since last transaction using previous and current transactions

-- DROP VIEW IF EXISTS movement_staged;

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
)
SELECT
	*
	, CAST((						-- CAST(expression AS type) converts a value from one data type to another
		julianday(crnt_time)		-- julianday() converts a date/time string
		- julianday(prev_time)) 
		* 1440 AS INTEGER)			AS mins_since_last_tx
FROM movement_staged
WHERE prev_lat IS NOT NULL;