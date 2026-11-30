from pathlib import Path
import csv
import pandas as pd

RAW_DIR = Path("data/raw/charged")

EXPECTED_FILES = {
    "chargers": "chargers.csv",
    "distance": "distance.csv",
    "duration": "duration.csv",
    "e_price": "e_price.csv",
    "info": "info.csv",
    "poi": "poi.csv",
    "s_price": "s_price.csv",
    "sites": "sites.csv",
    "volume": "volume.csv",
    "weather": "weather.csv",
}

INFO_COLUMNS = [
    "city",
    "country",
    "abbreviation",
    "total_chargers",
    "total_sites",
    "DBSCAN_eps",
    "total_duration",
    "total_volume",
    "avg_power",
]


def load_info_file(file_path):
    """Load info.csv using its corrected nine-field schema."""

    with open(file_path, "r", encoding="utf-8-sig", newline="") as file:
        rows = list(csv.reader(file))

    if len(rows) != 2:
        raise ValueError(
            f"Expected 2 rows in info.csv, found {len(rows)}"
        )

    if len(rows[0]) != 8 or len(rows[1]) != 9:
        raise ValueError(
            "Unexpected info.csv structure: "
            f"{len(rows[0])} header fields, "
            f"{len(rows[1])} data fields"
        )

    return pd.DataFrame([rows[1]], columns=INFO_COLUMNS)


def load_charged_data(raw_dir=RAW_DIR):
    """Load all ten CHARGED source files."""

    raw_dir = Path(raw_dir)

    missing_files = [
        filename
        for filename in EXPECTED_FILES.values()
        if not (raw_dir / filename).is_file()
    ]

    if missing_files:
        raise FileNotFoundError(
            f"Missing CHARGED files: {missing_files}"
        )

    data = {}

    for name, filename in EXPECTED_FILES.items():
        file_path = raw_dir / filename

        if name == "info":
            df = load_info_file(file_path)

        else:
            df = pd.read_csv(file_path, low_memory=False)

        # Standardize unnamed identifier columns without changing values
        if name in {"volume", "duration"}:
            if df.columns[0] != "Unnamed: 0":
                raise ValueError(
                    f"Unexpected first column in {filename}: "
                    f"{df.columns[0]}"
                )
            df = df.rename(columns={"Unnamed: 0": "time"})

        elif name == "distance":
            if df.columns[0] != "Unnamed: 0":
                raise ValueError(
                    f"Unexpected first column in {filename}: "
                    f"{df.columns[0]}"
                )
            df = df.rename(columns={"Unnamed: 0": "site_id"})

        elif name == "poi":
            if df.columns[0] != "Unnamed: 0":
                raise ValueError(
                    f"Unexpected first column in {filename}: "
                    f"{df.columns[0]}"
                )
            df = df.rename(columns={"Unnamed: 0": "poi_id"})

        data[name] = df

    return data
