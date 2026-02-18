-- Give a plain answer to which transactions are fraud and why
-- JOIN transactions, spending_outliers, and velocity_alerts into one table

--DROP VIEW IF EXISTS fraud_risk;

CREATE VIEW fraud_risk AS
WITH combined_flag AS (
	SELECT
		tx_id
		, user_id
		, 50						AS risk_points -- Weight for far distance between transactions
		, 'Impossible Travel'		AS alert_type  -- Reason for flag
	FROM velocity_alerts
	UNION ALL
	SELECT
		tx_id
		, user_id
		, CASE
			WHEN z_score > 3
			THEN 40					-- Weight for spending spike from average
			ELSE 20
		END							AS risk_points
		, 'Spending Outlier'		As alert_type -- Reason for flag
	FROM spending_outliers
)
SELECT
	t.tx_id
	, t.user_id
	, t.tx_time
	, t.amount
	, TOTAL(f.risk_points) 			AS total_risk_points
	, IFNULL(group_concat(f.alert_type, ' | '), 'Clean') AS alert_reasons
FROM transactions t
LEFT JOIN combined_flag f ON t.tx_id = f.tx_id
GROUP BY t.tx_id
HAVING total_risk_points >= 0
ORDER BY total_risk_points DESC;