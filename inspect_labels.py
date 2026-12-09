
import pandas as pd
from pathlib import Path

raw_folder = Path("data/raw")
files = list(raw_folder.glob("*.dta"))

if not files:
    print("ERROR: No .dta file found in data/raw/")
else:
    file_path = files[0]

    reader = pd.io.stata.StataReader(
        file_path,
        convert_categoricals=False
    )

    labels = reader.variable_labels()

    print("--- VARIABLE LABELS ---")

    for column, label in labels.items():
        print(f"{column}: {label}")

    
