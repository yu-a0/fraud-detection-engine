-- Determine "Top Offenders" and which account to freeze

-- DROP VIEW IF EXISTS top_offender;

CREATE VIEW top_offender AS
	SELECT
		user_id
		, COUNT(tx_id)			AS total_tx
		, SUM(CASE
			WHEN total_risk_points > 0
			THEN 1
			ELSE 0
		END)					AS fraud_flags
		, MAX(total_risk_points) AS highest_single_risk
		, ROUND(AVG(total_risk_points), 2) AS avg_risk_per_tx
		, group_concat(DISTINCT alert_reasons) AS recurring_issues
	FROM fraud_risk
	GROUP BY user_id
	HAVING fraud_flags > 0
	ORDER BY highest_single_risk DESC
		, fraud_flags DESC;