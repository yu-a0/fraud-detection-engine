-- Check if fraud transactions are present in dummy data

SELECT
	crnt_time
	, prev_time
	, mins_since_last_tx
	, approx_km
	, km_per_min
FROM velocity_alerts_NO_FILTER
ORDER BY approx_km DESC LIMIT 10;