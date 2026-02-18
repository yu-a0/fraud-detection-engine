-- Use LAG() to view current and previous locations in one table

SELECT
	user_id
	, tx_time	-- tx = transactions
	, lat		AS current_lat
	, lon		AS current_long
	, LAG(lat) OVER(
		PARTITION BY user_id
		ORDER BY tx_time
	) AS prev_lat
	, LAG(lon) OVER(
		PARTITION BY user_id
		ORDER BY tx_time
	) AS prev_long
FROM transactions;