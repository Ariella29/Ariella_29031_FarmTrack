
import pandas as pd
from pathlib import Path

# 1. Load the original dataset
raw_folder = Path("data/raw")
file_path = list(raw_folder.glob("*.dta"))[0]

df = pd.read_stata(
    file_path,
    convert_categoricals=False
)

# 2. Inspect the seven crop-entry groups
print("\n========== CROP ENTRY INSPECTION ==========")

for i in range(1, 8):
    crop_col = f"s3_q4_{i}"
    harvest_col = f"s3_q20_{i}"

    print(f"\nCrop Entry {i}")

    if crop_col in df.columns:
        print("Crop codes:", df[crop_col].notna().sum())
    else:
        print("Crop code column not found:", crop_col)

    if harvest_col in df.columns:
        print("Harvest quantities:", df[harvest_col].notna().sum())
    else:
        print("Harvest column not found:", harvest_col)

# 3. Display actual crop entries from the first five records
print("\n========== FIRST FIVE RECORDS ==========")

columns = [
    "hhid",
    "Season",
    "s2q1",
    "s3_q4_1",
    "s3_q20_1",
    "s3_q4_2",
    "s3_q20_2",
    "s3_q4_3",
    "s3_q20_3"
]

print(df[columns].head(5).to_string(index=False))

# 4. Check whether each household/plot/crop entry is repeated
print("\n========== CROP ENTRY DUPLICATE CHECK ==========")

print(
    "Total dataset records:",
    len(df)
)

print("\nInspection completed.")
