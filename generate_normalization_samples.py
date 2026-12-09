
import pandas as pd
from pathlib import Path

# Locate the original dataset
project = Path(__file__).parent
raw_folder = project / "data" / "raw"

files = list(raw_folder.glob("*.dta"))
if not files:
    raise FileNotFoundError("No .dta dataset found in data/raw")

file_path = files[0]

# Read the original dataset without changing it
df = pd.read_stata(file_path, convert_categoricals=False)

# Read a second copy to obtain the displayed crop labels
df_labels = None

# Check the important columns
required = ["hhid", "Season", "s2q1", "s2q2", "s3_q3"]
missing = [col for col in required if col not in df.columns]

if missing:
    raise ValueError(f"Missing expected columns: {missing}")

# Anonymize household IDs consistently
household_ids = {}
def anonymous_id(value):
    if value not in household_ids:
        household_ids[value] = f"HH{len(household_ids) + 1:03d}"
    return household_ids[value]

# Identify the five first records containing crop information
crop_columns = [f"s3_q4_{i}" for i in range(1, 8)]
crop_columns = [c for c in crop_columns if c in df.columns]

sample = (
    df[df[crop_columns].notna().any(axis=1)]
    .drop_duplicates(subset=["hhid"])
    .head(5)
    .copy()
)

# Add anonymized household IDs
sample["HouseholdID"] = sample["hhid"].apply(anonymous_id)

# Prepare UNF examples
unf_columns = [
    "HouseholdID", "Season", "s2q1", "s2q2", "s3_q3"
]
unf_columns += [
    c for i in range(1, 8)
    for c in [f"s3_q4_{i}", f"s3_q20_{i}"]
    if c in df.columns
]

unf = sample[unf_columns].copy()

# Prepare 1NF crop-entry rows
one_nf_rows = []

for index, row in sample.iterrows():
    for entry in range(1, 8):
        crop_col = f"s3_q4_{entry}"
        harvest_col = f"s3_q20_{entry}"

        if crop_col not in df.columns:
            continue

        crop_code = row[crop_col]

        if pd.isna(crop_code):
            continue

        one_nf_rows.append({
            "HouseholdID": row["HouseholdID"],
            "Season": row["Season"],
            "PlotNumber": row["s2q1"],
            "CropEntryNumber": entry,
            "CropCode": crop_code,
            "TotalHarvestQuantity": (
                row[harvest_col]
                if harvest_col in df.columns else None
            )
        })

one_nf = pd.DataFrame(one_nf_rows).head(5)

# Prepare 2NF tables
households = sample[["HouseholdID"]].drop_duplicates().head(5)

plots = sample[
    ["HouseholdID", "Season", "s2q1", "s2q2", "s3_q3"]
].drop_duplicates().head(5)

plots = plots.rename(columns={
    "s2q1": "PlotNumber",
    "s2q2": "PlotArea",
    "s3_q3": "NumberOfCrops"
})
# Prepare 3NF crop reference table using original Stata value labels
reader = pd.io.stata.StataReader(file_path)
value_labels = reader.value_labels()
reader.close()

crop_label_map = value_labels.get("S3_Q4_1", {})

crop_codes = []

for entry in range(1, 8):
    code_col = f"s3_q4_{entry}"

    if code_col not in df.columns:
        continue

    for code in sample[code_col].dropna().unique():
        code = int(code)
        if code not in crop_codes:
            crop_codes.append(code)

crop_table = pd.DataFrame([
    {
        "CropCode": code,
        "CropName": crop_label_map.get(code, "Label not found")
    }
    for code in crop_codes
]).head(5)
# Build the report
output = []

def add_section(title, table):
    output.append("\n" + "=" * 65)
    output.append(title)
    output.append("=" * 65)
    if table.empty:
        output.append("No matching records found.")
    else:
        output.append(table.to_string(index=False))

add_section("UNF - REAL RAW DATA EXAMPLES", unf)
add_section("1NF - REAL CROP ENTRY ROWS", one_nf)
add_section("2NF - HOUSEHOLD TABLE", households)
add_section("2NF - PLOT TABLE", plots)
add_section("2NF - CROP_PRODUCTION TABLE", one_nf)
add_section("3NF - CROP REFERENCE TABLE", crop_table)
add_section("3NF - CROP_PRODUCTION TABLE", one_nf)

output_path = project / "docs" / "design" / "normalization_samples.txt"
output_path.parent.mkdir(parents=True, exist_ok=True)
output_path.write_text("\n".join(output), encoding="utf-8")

print("Sample generation completed.")
print(f"Output saved to: {output_path}")
print(f"Raw sample records: {len(unf)}")
print(f"Crop entry examples: {len(one_nf)}")
print(f"Crop reference examples: {len(crop_table)}")
