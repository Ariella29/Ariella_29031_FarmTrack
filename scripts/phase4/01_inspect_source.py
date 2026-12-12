
# Student Name: IRIZA NTAGANDA Ariella
# Student ID: 29031
# Group: B
# Project Name: FarmTrack

from pathlib import Path
import pandas as pd
import pyreadstat

root = Path(__file__).resolve().parents[1]
files = list((root / "data" / "raw").glob("*.dta"))

if len(files) != 1:
    raise SystemExit("Expected exactly one Stata dataset in data/raw.")

columns = [
    "hhid", "Season", "s2q1", "s2q2", "s3_q3",
    "s4_q4", "s4_q5", "s4_q5_o"
]

for i in range(1, 8):
    columns.extend([
        f"s3_q4_{i}",
        f"s3_q7_{i}",
        f"s3_q20_{i}"
    ])

df, meta = pyreadstat.read_dta(
    str(files[0]),
    usecols=columns,
    apply_value_formats=False
)

print("\nFARMTRACK SOURCE INSPECTION")
print("Source records:", len(df))
print("Selected columns:", len(df.columns))

print("\nCOLUMN PROFILES")

for col in columns:
    s = df[col]
    valid = s.dropna()

    print(f"\n{col}")
    print("Data type:", s.dtype)
    print("Missing:", s.isna().sum())
    print("Distinct:", s.nunique())

    if pd.api.types.is_numeric_dtype(s):
        print("Minimum:", valid.min())
        print("Maximum:", valid.max())
        print("Negative values:", (valid < 0).sum())
        print("Fractional values:", (valid % 1 != 0).sum())
    else:
        print("Maximum text length:",
              valid.astype(str).str.len().max())

print("\nPLOT KEY VALIDATION")

keys = ["hhid", "Season", "s2q1"]

print("Duplicate keys:", df.duplicated(keys).sum())
print("Missing keys:", df[keys].isna().any(axis=1).sum())
print("Unique households:", df["hhid"].nunique())

print("\nFERTILIZER USE COUNTS")
print(df["s4_q4"].value_counts(dropna=False))

print("\nFERTILIZER SOURCE COUNTS")
print(df["s4_q5"].value_counts(dropna=False))

print("\nFERTILIZER USE AND SOURCE COMBINATIONS")
print(pd.crosstab(
    df["s4_q4"].fillna(-999),
    df["s4_q5"].fillna(-999)
))

print("\nOTHER SOURCE VALIDATION")

other = (
    df["s4_q5_o"]
    .fillna("")
    .astype(str)
    .str.strip()
    .ne("")
)

print("Non-empty other source:", other.sum())
print("Other source with code 6:",
      (other & df["s4_q5"].eq(6)).sum())
print("Other source without code 6:",
      (other & ~df["s4_q5"].eq(6)).sum())

print("\nCROP ENTRY VALIDATION")

crop_cols = [f"s3_q4_{i}" for i in range(1, 8)]
entry_counts = df[crop_cols].notna().sum(axis=1)

print("Non-null crop entries:", entry_counts.sum())
print("Plots without crop entries:", entry_counts.eq(0).sum())

reported = df["s3_q3"].notna()

print("Reported crop count mismatches:",
      (reported & entry_counts.ne(df["s3_q3"])).sum())

print("\nSURVEY VALUE LABELS")

for col in ["Season", "s4_q4", "s4_q5",
            "s3_q4_1", "s3_q7_1"]:
    print(f"\n{col}")
    print(meta.variable_value_labels.get(col, {}))

print("\nSOURCE INSPECTION COMPLETED")
