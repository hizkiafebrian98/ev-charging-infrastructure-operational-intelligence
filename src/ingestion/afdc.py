from pathlib import Path
import re

import pandas as pd


RAW_DIR = Path("data/raw/afdc")

EXPECTED_YEARS = list(range(2020, 2027))


def extract_snapshot_year(filename: str) -> int:
    """Extract the four-digit snapshot year from an AFDC filename."""
    match = re.search(r"Jan 20 (\d{4})", filename)

    if not match:
        raise ValueError(
            f"Unable to extract snapshot year from filename: {filename}"
        )

    return int(match.group(1))


def load_afdc_snapshots(raw_dir: Path = RAW_DIR):
    """Load and consolidate AFDC historical snapshots."""

    files = sorted(raw_dir.glob("*.csv"))

    if not files:
        raise FileNotFoundError(
            f"No AFDC CSV files found in {raw_dir}"
        )

    file_years = {
        file: extract_snapshot_year(file.name)
        for file in files
    }

    if sorted(file_years.values()) != EXPECTED_YEARS:
        raise ValueError(
            f"Unexpected snapshot years: {sorted(file_years.values())}"
        )

    reference_columns = pd.read_csv(files[0], nrows=0).columns.tolist()

    snapshots = []
    ingestion_summary = []

    for file in files:
        year = file_years[file]

        df = pd.read_csv(file, low_memory=False)

        if df.columns.tolist() != reference_columns:
            raise ValueError(
                f"Schema mismatch detected in {file.name}"
            )

        df["snapshot_year"] = year

        snapshots.append(df)

        ingestion_summary.append({
            "snapshot_year": year,
            "source_file": file.name,
            "row_count": len(df),
            "column_count": len(df.columns),
        })

    historical = pd.concat(
        snapshots,
        ignore_index=True
    )

    summary = pd.DataFrame(ingestion_summary)

    return historical, summary
