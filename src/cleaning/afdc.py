from pathlib import Path

import pandas as pd


LEADING_ZERO_STATES = {
    "MA", "NJ", "CT", "ME", "VT", "RI", "NH"
}


def normalize_zip_value(value):
    """Convert a source ZIP value into a clean textual representation."""
    if pd.isna(value):
        return pd.NA

    if isinstance(value, (int, float)):
        if float(value).is_integer():
            return str(int(value))

    return str(value).strip()


def standardize_zip_code(df):
    """Create normalized ZIP and ZIP quality classification."""
    result = df.copy()

    zip_text = result["ZIP"].map(normalize_zip_value).astype("string")
    state = result["State"].astype("string").str.strip().str.upper()

    zip_code = pd.Series(pd.NA, index=result.index, dtype="string")
    quality = pd.Series("review_nonstandard", index=result.index, dtype="string")

    missing = zip_text.isna() | zip_text.eq("")
    placeholder = zip_text.str.upper().isin({"0", "00000", "TEST"})

    five_digit = zip_text.str.fullmatch(r"\d{5}", na=False)
    four_digit = zip_text.str.fullmatch(r"\d{4}", na=False)
    three_digit = zip_text.str.fullmatch(r"\d{3}", na=False)
    zip_plus_4 = zip_text.str.fullmatch(r"\d{5}-\d{4}", na=False)

    valid_five_digit = five_digit & ~placeholder

    leading_zero_four = (
        four_digit & state.isin(LEADING_ZERO_STATES)
    ).fillna(False)

    leading_zero_three = (
        three_digit & state.eq("PR").fillna(False)
    ).fillna(False)

    review_four = four_digit & ~leading_zero_four
    review_three = three_digit & ~leading_zero_three

    canadian_format = zip_text.str.fullmatch(
        r"[A-Za-z]\d[A-Za-z][ -]?\d[A-Za-z]\d",
        na=False
    )

    # Valid or normalized ZIP values
    zip_code.loc[valid_five_digit] = zip_text.loc[valid_five_digit]
    zip_code.loc[zip_plus_4] = zip_text.loc[zip_plus_4]

    zip_code.loc[leading_zero_four] = (
        zip_text.loc[leading_zero_four].str.zfill(5)
    )

    zip_code.loc[leading_zero_three] = (
        zip_text.loc[leading_zero_three].str.zfill(5)
    )

    # Quality classifications
    quality.loc[valid_five_digit] = "valid_5_digit"
    quality.loc[zip_plus_4] = "valid_zip_plus_4"

    quality.loc[leading_zero_four | leading_zero_three] = (
        "leading_zero_restored"
    )

    quality.loc[review_four] = "review_four_digit"
    quality.loc[review_three] = "review_three_digit"

    quality.loc[canadian_format] = "non_us_postal_format"
    quality.loc[placeholder] = "placeholder_or_invalid"
    quality.loc[missing] = "missing"

    result["zip_raw_text"] = zip_text
    result["zip_code"] = zip_code
    result["zip_quality_flag"] = quality

    return result


def standardize_date_fields(df):
    """Parse AFDC date fields and flag dates after their snapshot date."""
    result = df.copy()

    date_columns = {
        "Open Date": "open_date",
        "Expected Date": "expected_date",
        "Date Last Confirmed": "date_last_confirmed",
    }

    for source_col, target_col in date_columns.items():
        result[target_col] = pd.to_datetime(
            result[source_col],
            errors="coerce"
        )

    result["updated_at"] = pd.to_datetime(
        result["Updated At"],
        errors="coerce",
        utc=True
    )

    snapshot_date = pd.to_datetime(
        result["snapshot_year"].astype("string") + "-01-20"
    )

    result["open_date_quality_flag"] = "valid"

    result.loc[
        result["open_date"].isna(),
        "open_date_quality_flag"
    ] = "missing"

    result.loc[
        result["open_date"].notna()
        & (result["open_date"] > snapshot_date),
        "open_date_quality_flag"
    ] = "after_snapshot_date"

    return result


def standardize_boolean_fields(df):
    """Convert AFDC Boolean fields to nullable Boolean dtype."""
    result = df.copy()

    boolean_columns = [
        "Restricted Access",
        "EV Workplace Charging",
    ]

    for col in boolean_columns:
        invalid_values = result[col].dropna().map(
            lambda value: not isinstance(value, bool)
        )

        if invalid_values.any():
            raise ValueError(
                f"Unexpected non-Boolean values in {col}: "
                f"{result.loc[invalid_values.index[invalid_values], col].unique()}"
            )

        result[col] = result[col].astype("boolean")

    return result


def standardize_numeric_fields(df):
    """Validate and standardize AFDC numeric fields."""
    result = df.copy()

    count_columns = [
        "EV Level1 EVSE Num",
        "EV Level2 EVSE Num",
        "EV DC Fast Count",
    ]

    identifier_columns = [
        "Federal Agency ID",
    ]

    # Validate equipment counts before integer conversion.
    for col in count_columns:
        values = result[col].dropna()

        if (values < 0).any():
            raise ValueError(f"Negative values found in {col}")

        if not values.mod(1).eq(0).all():
            raise ValueError(f"Non-integer values found in {col}")

        result[col] = result[col].astype("Int64")

    # Validate numeric identifier codes.
    for col in identifier_columns:
        values = result[col].dropna()

        if not values.mod(1).eq(0).all():
            raise ValueError(f"Non-integer values found in {col}")

        result[col] = result[col].astype("Int64")

    # Validate geographic coordinates.
    if not result["Latitude"].dropna().between(-90, 90).all():
        raise ValueError("Latitude outside valid geographic range")

    if not result["Longitude"].dropna().between(-180, 180).all():
        raise ValueError("Longitude outside valid geographic range")

    return result


VALID_STATE_CODES = {
    "AL", "AK", "AZ", "AR", "CA", "CO", "CT", "DE",
    "FL", "GA", "HI", "ID", "IL", "IN", "IA", "KS",
    "KY", "LA", "ME", "MD", "MA", "MI", "MN", "MS",
    "MO", "MT", "NE", "NV", "NH", "NJ", "NM", "NY",
    "NC", "ND", "OH", "OK", "OR", "PA", "RI", "SC",
    "SD", "TN", "TX", "UT", "VT", "VA", "WA", "WV",
    "WI", "WY", "DC", "PR"
}


def standardize_geographic_fields(df):
    """Standardize state representation and flag geographic anomalies."""
    result = df.copy()

    # Preserve the original State field.
    state = result["State"].astype("string").str.strip()
    state_upper = state.str.upper()

    # Standardized state representation.
    result["state_code"] = state_upper.mask(
        state_upper.eq("PUERTO RICO").fillna(False),
        "PR"
    )

    # State quality classification.
    result["state_quality_flag"] = "nonstandard_state_code"

    valid_state = result["state_code"].isin(VALID_STATE_CODES)

    result.loc[valid_state, "state_quality_flag"] = "valid_state_code"

    result.loc[
        state_upper.eq("PUERTO RICO").fillna(False),
        "state_quality_flag"
    ] = "standardized_to_PR"

    result.loc[
        state.isna() | state.eq("").fillna(False),
        "state_quality_flag"
    ] = "missing_state"

    # Coordinate quality classification.
    latitude = result["Latitude"]
    longitude = result["Longitude"]

    placeholder_1_minus_1 = (
        latitude.eq(1) & longitude.eq(-1)
    ).fillna(False)

    placeholder_zero_zero = (
        latitude.eq(0) & longitude.eq(0)
    ).fillna(False)

    missing_coordinates = (
        latitude.isna() | longitude.isna()
    )

    within_envelope = (
        latitude.between(17, 72)
        & longitude.between(-180, -60)
    ).fillna(False)

    result["coordinate_quality_flag"] = "outside_us_envelope"

    result.loc[
        within_envelope,
        "coordinate_quality_flag"
    ] = "within_screening_envelope"

    result.loc[
        placeholder_1_minus_1,
        "coordinate_quality_flag"
    ] = "placeholder_1_minus_1"

    result.loc[
        placeholder_zero_zero,
        "coordinate_quality_flag"
    ] = "placeholder_zero_zero"

    result.loc[
        missing_coordinates,
        "coordinate_quality_flag"
    ] = "missing_coordinates"

    # Duplicate coordinates within the same annual snapshot.
    result["coordinate_duplicate_flag"] = (
        result.groupby(
            ["snapshot_year", "Latitude", "Longitude"],
            dropna=False
        )["ID"]
        .transform("size")
        .gt(1)
    )

    return result


def clean_afdc_data(df):
    """Apply initial AFDC cleaning and standardization."""
    result = df.copy()

    result = standardize_zip_code(result)
    result = standardize_date_fields(result)
    result = standardize_boolean_fields(result)
    result = standardize_numeric_fields(result)
    result = standardize_geographic_fields(result)

    return result