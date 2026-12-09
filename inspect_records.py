
import pandas as pd
from pathlib import Path

raw_folder = Path("data/raw")
files = list(raw_folder.glob("*.dta"))

if not files:
    print("ERROR: No .dta file found in data/raw/")
else:
    file_path = files[0]

    df = pd.read_stata(
        file_path,
        convert_categoricals=False
    )

    print("TOTAL RECORDS:", len(df))
    print("\n--- FIRST 5 RECORDS ---")

    print(df.head(5).to_string())

    print("\n--- SELECTED CROP AND HARVEST COLUMNS ---")

    selected_columns = [
        col for col in df.columns
        if col in ["hhid", "s2q1", "s2q2"]
        or col.startswith(("s3_q4_", "s3_q7_", "s3_q20_"))
    ]

    print(df[selected_columns].head(5).to_string(index=False))
