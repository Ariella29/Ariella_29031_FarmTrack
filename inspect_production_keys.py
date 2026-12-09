
import pandas as pd
from pathlib import Path

# 1. Load the original dataset
raw_folder = Path("data/raw")
file_path = list(raw_folder.glob("*.dta"))[0]

df = pd.read_stata(
    file_path,
    convert_categoricals=False
)

# 2. Check whether a crop-entry identifier exists
print("\n========== DATASET IDENTIFIER CHECK ==========")

possible_ids = [
    col for col in df.columns
    if "id" in col.lower()
]

print("Possible ID columns:")
print(possible_ids)

# 3. Check the plot key
plot_key = ["hhid", "Season", "s2q1"]

print("\n========== PLOT KEY CHECK ==========")
print(
    "Duplicate plot combinations:",
    df.duplicated(subset=plot_key).sum()
)

# 4. Inspect crop codes and repeated entries
print("\n========== CROP ENTRY KEY EXAMPLES ==========")

for i in range(1, 8):
    crop_col = f"s3_q4_{i}"

    if crop_col in df.columns:
        print(
            f"{crop_col}:",
            df[crop_col].notna().sum(),
            "non-missing entries"
        )

# 5. Display household, plot and crop examples
columns = [
    "hhid", "Season", "s2q1",
    "s3_q4_1", "s3_q4_2", "s3_q4_3"
]

print("\n========== FIRST FIVE EXAMPLES ==========")
print(df[columns].head(5).to_string(index=False))

print("\nInspection completed.")
