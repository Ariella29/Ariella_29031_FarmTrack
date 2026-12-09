
import pandas as pd
from pathlib import Path

raw_folder = Path("data/raw")
files = list(raw_folder.glob("*.dta"))

if not files:
    print("ERROR: No .dta file found in data/raw/")
else:
    file_path = files[0]
    print("Dataset:", file_path.name)

    df = pd.read_stata(file_path, convert_categoricals=False)

    print("\n--- DATASET INFORMATION ---")
    print("Total records:", len(df))
    print("Total columns:", len(df.columns))

    print("\n--- COLUMN NAMES ---")
    print(df.columns.tolist())

    print("\n--- FIRST 5 RECORDS ---")
    print(df.head().to_string())

    print("\n--- MISSING VALUES ---")
    print(df.isnull().sum().to_string())

    print("\n--- DUPLICATE ROWS ---")
    print(df.duplicated().sum())

    print("\n--- DATA TYPES ---")
    print(df.dtypes.to_string())
