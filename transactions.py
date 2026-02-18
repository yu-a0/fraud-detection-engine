import sqlite3
import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random

# 1. Setup Connection
conn = sqlite3.connect('fraud_detection.db')

# 2. Data Generation Parameters
n_users = 50
n_transactions = 1000
start_date = datetime(2026, 1, 1)

data = []

for i in range(n_transactions):
    user_id = random.randint(100, 100 + n_users)
    # Random normal transaction
    amount = round(random.uniform(5, 200), 2)
    timestamp = start_date + timedelta(minutes=random.randint(1, 43200)) # within 1 month
    lat = random.uniform(34.0, 40.0) # Regional (e.g., US East Coast)
    lon = random.uniform(-80.0, -70.0)
    data.append([i, user_id, timestamp, amount, lat, lon, 'Normal'])

# 3. Inject "Impossible Travel" Fraud (The 'Teleportation' cases)
for i in range(20):
    user_id = random.randint(100, 100 + n_users)
    base_time = start_date + timedelta(minutes=random.randint(1, 43200))
    # Legit transaction in NY
    data.append([1000+i*2, user_id, base_time, 50.0, 40.71, -74.00, 'Normal'])
    # Fraud transaction 10 mins later in London (Impossible velocity!)
    data.append([1001+i*2, user_id, base_time + timedelta(minutes=10), 500.0, 51.50, -0.12, 'Fraud'])

# 4. Create DataFrame and Save to SQL
df = pd.DataFrame(data, columns=['tx_id', 'user_id', 'tx_time', 'amount', 'lat', 'lon', 'true_label'])
df.to_sql('transactions', conn, if_exists='replace', index=False)

print("Created fraud_detection.db with 1000+ transactions and 20 'Teleportation' cases.")
conn.close()