import pandas as pd
from pathlib import Path

raw_folder = Path("data/raw")
file_path = list(raw_folder.glob("*.dta"))[0]

df = pd.read_stata(
    file_path,
    convert_categoricals=False
)

keys = [
    ["hhid", "Season", "s2q1"],
    ["hhid", "Season", "s2q1", "clust"],
    ["hhid", "Season", "s2q1", "Cluster_ID"]
]

for key in keys:
    duplicates = df.duplicated(subset=key).sum()
    print(f"\nKey: {key}")
    print(f"Duplicate combinations: {duplicates}")