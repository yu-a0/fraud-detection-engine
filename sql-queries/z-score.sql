-- Calculate z-score to find the spending outliers

--DROP VIEW IF EXISTS spending_outliers;

CREATE VIEW spending_outliers AS
WITH rolling_stats AS (
	SELECT
		tx_id
		, user_id
		, amount
		, tx_time
		, AVG(amount) OVER(
			PARTITION BY user_id
			ORDER BY tx_time
			ROWS BETWEEN UNBOUNDED PRECEDING
				AND 1 PRECEDING) 					AS mu
		, AVG(amount * amount) OVER(
			PARTITION BY user_id
			ORDER BY tx_time
			ROWS BETWEEN UNBOUNDED PRECEDING
				AND 1 PRECEDING) 					AS avg_sq
	FROM transactions
),
stdev_calc AS (
	SELECT
		*
		-- Standard Deviation = sqrt(avg(x^2) - avg(x)^2)
		, SQRT(ABS(avg_sq - (mu * mu)))				AS sigma
	FROM rolling_stats
)
SELECT
	*
	, ROUND(amount / mu, 2) 						AS spike_factor -- Percentage comparison
	, CASE
		WHEN sigma = 0 OR sigma IS NULL THEN 0 		-- Avoids 0 in the denominator
		ELSE ROUND((amount - mu) / sigma, 2)		-- '+' mean above average; '-' means below average
	END												AS z_score -- Distance from the mean
FROM stdev_calc
WHERE mu > 0
	AND (spike_factor > 1.5 OR z_score > 1.5)
ORDER BY z_score DESC;