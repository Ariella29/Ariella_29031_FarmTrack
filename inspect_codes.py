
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

    value_labels = reader.value_labels()

    print("--- DATASET VALUE LABELS ---")

    for label_name, labels in value_labels.items():
        print(f"\n{label_name}:")
        for code, meaning in labels.items():
            print(f"  {code}: {meaning}")
