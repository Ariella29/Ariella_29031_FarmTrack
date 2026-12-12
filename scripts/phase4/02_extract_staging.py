# Student: IRIZA NTAGANDA Ariella
# Student ID: 29031
# Group: B
# Course: INSY 8311
# Project: FarmTrack
# Phase IV - Source data extraction

from pathlib import Path
import pandas as pd
import json
import csv

root = Path.cwd()
source = next((root / "data/raw").glob("*.dta"))
output = root / "data/staging"
output.mkdir(parents=True, exist_ok=True)

columns = [
    "hhid", "Season", "s2q1", "s2q2",
    "s3_q3", "s4_q4", "s4_q5", "s4_q5_o"
]

for i in range(1, 8):
    columns.extend([
        f"s3_q4_{i}",
        f"s3_q7_{i}",
        f"s3_q20_{i}",
        f"s3_q17_{i}"
    ])

print("Reading source dataset...")

df = pd.read_stata(
    source,
    convert_categoricals=False
)

print("Original rows:", len(df))
print("Original columns:", len(df.columns))

column_map = {c.lower(): c for c in df.columns}

missing = [
    c for c in columns
    if c.lower() not in column_map
]

if missing:
    raise ValueError(f"Missing columns: {missing}")

stage = df[
    [column_map[c.lower()] for c in columns]
].copy()

stage.columns = columns

stage.to_csv(
    output / "raw_farmtrack.csv",
    index=False,
    encoding="utf-8",
    quoting=csv.QUOTE_ALL
)

with pd.io.stata.StataReader(
    source,
    convert_categoricals=False
) as reader:
    labels = {str(name): {str(k): str(v) for k, v in mapping.items()} for name, mapping in reader.value_labels().items()}

with open(
    output / "value_labels.json",
    "w",
    encoding="utf-8"
) as f:
    json.dump(labels, f, ensure_ascii=False,
              indent=2, default=str)

print("\nEXTRACTION SUMMARY")
print("Staging rows:", len(stage))
print("Staging columns:", len(stage.columns))
print("Duplicate plot keys:",
      stage.duplicated(
          ["hhid", "Season", "s2q1"]
      ).sum())

print("\nMISSING VALUES")
print(stage.isna().sum().to_string())

print("\nSEASON VALUES")
print(stage["Season"].value_counts(dropna=False))

print("\nFERTILIZER USED VALUES")
print(stage["s4_q4"].value_counts(dropna=False))

print("\nFERTILIZER SOURCE VALUES")
print(stage["s4_q5"].value_counts(dropna=False))

print("\nCROP LABEL KEYS")
print([k for k in labels if "q4" in k.lower()])

print("\nOUTPUT FILES")
for file in output.iterdir():
    print(file.name, file.stat().st_size, "bytes")

print("\nEXTRACTION COMPLETED SUCCESSFULLY")

