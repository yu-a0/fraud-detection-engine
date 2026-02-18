import sqlite3
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# Ensure this matches your file in the main folder
DB_NAME = 'your-database-name.db' 

def run_split_viz():
    try:
        conn = sqlite3.connect(DB_NAME)
        
        # 1. Fetch data
        df = pd.read_sql_query("SELECT * FROM fraud_risk WHERE total_risk_points > 0", conn)
        
        if df.empty:
            print("No fraud data found. Check your SQL views!")
            return

        sns.set_theme(style="whitegrid")

        # --- CHART 1: The "Top Offenders" Breakdown ---
        # Purpose: Shows which users are triggering which alerts.
        plt.figure(figsize=(12, 8))
        sns.countplot(
            data=df, 
            x='user_id', 
            hue='alert_reasons', 
            palette='viridis'
        )
        plt.title('Fraud Alert Frequency by User ID', fontsize=16, pad=20)
        plt.xlabel('User ID', fontsize=12)
        plt.ylabel('Number of Flagged Transactions', fontsize=12)
        plt.legend(title='Alert Type', bbox_to_anchor=(1.05, 1), loc='upper left')
        plt.xticks(rotation=45)
        plt.tight_layout()
        plt.savefig('chart_1_user_breakdown.png', dpi=300)
        plt.close()

        # --- CHART 2: The "Risk Scatter Plot" ---
        # Purpose: Shows how transaction amount correlates with risk score.
        plt.figure(figsize=(12, 8))
        sns.scatterplot(
            data=df,
            x='amount',
            y='total_risk_points',
            hue='alert_reasons',
            size='total_risk_points',
            sizes=(50, 400),
            alpha=0.7,
            palette='magma'
        )
        plt.title('Fraud Analysis: Transaction Amount vs. Risk Score', fontsize=16, pad=20)
        plt.xlabel('Transaction Amount ($)', fontsize=12)
        plt.ylabel('Total Risk Points', fontsize=12)
        plt.legend(title='Reason', bbox_to_anchor=(1.05, 1), loc='upper left')
        plt.tight_layout()
        plt.savefig('chart_2_risk_scatter.png', dpi=300)
        plt.close()

        # --- OPTIONAL: The "Risk Gravity" (Gravity Chart) ---
        # (Commented out as requested - uncomment the block below to use)
        """
        plt.figure(figsize=(12, 8))
        sns.stripplot(
            data=df,
            x='total_risk_points',
            y='amount',
            hue='alert_reasons',
            jitter=0.25,
            size=10,
            alpha=0.6,
            palette='magma',
            dodge=True
        )
        plt.title('Risk Gravity: Distribution of Fraudulent Amounts', fontsize=16, pad=20)
        plt.xlabel('Total Risk Points', fontsize=12)
        plt.ylabel('Transaction Amount ($)', fontsize=12)
        plt.legend(title='Reason', bbox_to_anchor=(1.05, 1), loc='upper left')
        plt.tight_layout()
        plt.savefig('chart_2_risk_gravity.png', dpi=300)
        plt.close()
        """

        print("✓ Success! Generated:")
        print("  - chart_1_user_breakdown.png")
        print("  - chart_2_risk_scatter.png")
        
        conn.close()

    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    run_split_viz()