
import pandas as pd
from pandas.api.types import (
    is_bool_dtype,
    is_datetime64_any_dtype,
    is_integer_dtype,
    is_numeric_dtype,
)

EXPECTED_YEARS = set(range(2020, 2027))

REQUIRED_CLEAN_COLUMNS = {
    "snapshot_year",
    "ID",
    "zip_raw_text",
    "zip_code",
    "zip_quality_flag",
    "open_date",
    "expected_date",
    "date_last_confirmed",
    "updated_at",
    "open_date_quality_flag",
    "Restricted Access",
    "EV Workplace Charging",
    "EV Level1 EVSE Num",
    "EV Level2 EVSE Num",
    "EV DC Fast Count",
    "Federal Agency ID",
    "Latitude",
    "Longitude",
    "state_code",
    "state_quality_flag",
    "coordinate_quality_flag",
    "coordinate_duplicate_flag",
}


def validate_afdc_data(raw_df, clean_df):
    checks = []

    def add_check(name, passed, detail):
        checks.append({
            "check": name,
            "status": "PASS" if passed else "FAIL",
            "detail": detail,
        })

    # 1. Record integrity
    add_check(
        "Row count preserved",
        len(raw_df) == len(clean_df),
        f"Raw: {len(raw_df):,}; Clean: {len(clean_df):,}",
    )

    add_check(
        "No missing station IDs",
        clean_df["ID"].notna().all(),
        f"Missing IDs: {clean_df['ID'].isna().sum():,}",
    )

    duplicate_keys = clean_df.duplicated(
        subset=["snapshot_year", "ID"]
    ).sum()

    add_check(
        "Unique station ID within snapshot",
        duplicate_keys == 0,
        f"Duplicate pairs: {duplicate_keys:,}",
    )

    observed_years = set(clean_df["snapshot_year"].dropna().unique())

    add_check(
        "Expected snapshot years",
        observed_years == EXPECTED_YEARS,
        f"Observed: {sorted(observed_years)}",
    )

    # 2. Schema integrity
    missing_columns = REQUIRED_CLEAN_COLUMNS - set(clean_df.columns)

    add_check(
        "Required columns present",
        not missing_columns,
        f"Missing: {sorted(missing_columns) if missing_columns else 'None'}",
    )

    missing_source_columns = set(raw_df.columns) - set(clean_df.columns)

    add_check(
        "All raw columns retained",
        not missing_source_columns,
        f"Missing: {sorted(missing_source_columns) if missing_source_columns else 'None'}",
    )

    # 3. Data types
    dtype_checks = {
        "Level1 EVSE count is integer":
            is_integer_dtype(clean_df["EV Level1 EVSE Num"].dtype),
        "Level2 EVSE count is integer":
            is_integer_dtype(clean_df["EV Level2 EVSE Num"].dtype),
        "DC Fast EVSE count is integer":
            is_integer_dtype(clean_df["EV DC Fast Count"].dtype),
        "Federal Agency ID is integer":
            is_integer_dtype(clean_df["Federal Agency ID"].dtype),
        "Restricted Access is boolean":
            is_bool_dtype(clean_df["Restricted Access"].dtype),
        "Workplace Charging is boolean":
            is_bool_dtype(clean_df["EV Workplace Charging"].dtype),
        "Latitude is numeric":
            is_numeric_dtype(clean_df["Latitude"].dtype),
        "Longitude is numeric":
            is_numeric_dtype(clean_df["Longitude"].dtype),
        "Open Date is datetime":
            is_datetime64_any_dtype(clean_df["open_date"].dtype),
        "Expected Date is datetime":
            is_datetime64_any_dtype(clean_df["expected_date"].dtype),
        "Date Last Confirmed is datetime":
            is_datetime64_any_dtype(clean_df["date_last_confirmed"].dtype),
        "Updated At is datetime":
            is_datetime64_any_dtype(clean_df["updated_at"].dtype),
    }

    for name, passed in dtype_checks.items():
        add_check(name, passed, "Data type inspected")

    # 4. Source-field preservation
    for column in ["ZIP", "State", "Latitude", "Longitude"]:
        unchanged = raw_df[column].reset_index(drop=True).equals(
            clean_df[column].reset_index(drop=True)
        )

        add_check(
            f"Source field preserved: {column}",
            unchanged,
            "Original values unchanged" if unchanged else "Values differ",
        )

    # 5. Quality-flag integrity
    allowed_flags = {
        "zip_quality_flag": {
            "valid_5_digit",
            "leading_zero_restored",
            "review_nonstandard",
            "placeholder_or_invalid",
            "review_four_digit",
            "review_three_digit",
            "missing",
        },
        "open_date_quality_flag": {
            "valid",
            "missing",
            "after_snapshot_date",
        },
        "state_quality_flag": {
            "valid_state_code",
            "missing_state",
            "nonstandard_state_code",
            "standardized_to_PR",
        },
        "coordinate_quality_flag": {
            "within_screening_envelope",
            "placeholder_1_minus_1",
            "placeholder_zero_zero",
            "outside_us_envelope",
            "missing_coordinates",
        },
    }

    for column, allowed in allowed_flags.items():
        observed = set(clean_df[column].dropna().unique())
        unexpected = observed - allowed
        no_missing = clean_df[column].notna().all()

        add_check(
            f"Valid classifications: {column}",
            not unexpected and no_missing,
            f"Unexpected: {sorted(unexpected)}; "
            f"Missing: {clean_df[column].isna().sum():,}",
        )

    add_check(
        "Coordinate duplicate flag is boolean",
        is_bool_dtype(clean_df["coordinate_duplicate_flag"].dtype),
        f"Dtype: {clean_df['coordinate_duplicate_flag'].dtype}",
    )

    report = pd.DataFrame(checks)

    summary = {
        "total_checks": len(report),
        "passed": int(report["status"].eq("PASS").sum()),
        "failed": int(report["status"].eq("FAIL").sum()),
        "overall_status": (
            "PASS" if report["status"].eq("PASS").all() else "FAIL"
        ),
    }

    return report, summary
