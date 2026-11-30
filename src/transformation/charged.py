import pandas as pd


MATRIX_VALUE_COLUMNS = {
    "volume": "volume_kwh",
    "duration": "duration_hours",
    "e_price": "e_price_usd_per_kwh",
    "s_price": "s_price_usd_per_kwh",
}


def reshape_operational_matrices(charged_raw):
    """Convert four aligned operational matrices into site-hour records."""

    long_frames = []

    for source_name, value_name in MATRIX_VALUE_COLUMNS.items():
        df = charged_raw[source_name].copy()

        long_df = df.melt(
            id_vars="time",
            var_name="site_id",
            value_name=value_name
        )

        long_df["timestamp"] = pd.to_datetime(
            long_df.pop("time"),
            errors="raise"
        )

        long_df["site_id"] = pd.to_numeric(
            long_df["site_id"],
            errors="raise"
        ).astype("int64")

        long_frames.append(long_df)

    fact = long_frames[0]

    for next_frame in long_frames[1:]:
        fact = fact.merge(
            next_frame,
            on=["timestamp", "site_id"],
            how="inner",
            validate="one_to_one"
        )

    fact = fact.sort_values(
        ["timestamp", "site_id"]
    ).reset_index(drop=True)

    return fact
