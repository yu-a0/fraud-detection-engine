-- Determine which users spent more than their personal average

DROP VIEW IF EXISTS spending_spike;

CREATE VIEW spending_spike AS
WITH rolling_stat AS (
	SELECT
		tx_id
		, user_id
		, amount
		, tx_time
		, AVG(amount) OVER(
			PARTITION BY user_id
			ORDER BY tx_time
			ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING -- starts at first row and includes everything up until the current row
		) 												AS avg_hist_spend
	FROM transactions
)
SELECT
	*
	, ROUND(amount / avg_hist_spend, 2) 				AS spike_factor
FROM rolling_stat
WHERE avg_hist_spend > 0
	AND spike_factor > 5
ORDER BY spike_factor DESC;