
import pandas as pd
from pathlib import Path

# 1. Locate and load the original dataset
file_path = Path(
    "data/raw/AHS2024_Section3_4_CROP GROWN, SEEDS AND PRODUCTION & AGRICULTURAL INPUTS AND PRACTICES.dta"
)

if not file_path.exists():
    print("ERROR: Dataset file was not found.")
    print("Check the file inside data/raw/")
    raise SystemExit

df = pd.read_stata(file_path, convert_categoricals=False)

# 2. Select the columns needed for inspection
columns = [
    "hhid",
    "Season",
    "s2q1",
    "s2q2",
    "clust",
    "Cluster_ID"
]

# 3. Display the first 10 records
print("\n========== FIRST 10 RECORDS ==========")
print(df[columns].head(10).to_string(index=False))

# 4. Check the proposed plot key
key = ["hhid", "Season", "s2q1"]

print("\n========== DUPLICATE CHECK ==========")
print("Duplicate combinations:", df.duplicated(subset=key).sum())

print("\nMissing values in proposed key:")
print(df[key].isna().sum())

# 5. Display records for Plot Number 2
print("\n========== PLOT NUMBER 2 ==========")

plot_two = df[df["s2q1"] == 2]

print(plot_two[columns].head(10).to_string(index=False))

print("\n========== INSPECTION COMPLETED ==========")
