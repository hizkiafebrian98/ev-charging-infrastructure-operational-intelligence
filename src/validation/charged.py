import pandas as pd


def validate_charged_data(
    charged_raw,
    charged_hourly,
    charged_weather,
    distance_matrix,
    charger_reconciliation
):
    checks = []

    def add_check(name, condition, detail=""):
        checks.append({
            "check": name,
            "status": "PASS" if condition else "FAIL",
            "detail": detail
        })

    sites = charged_raw["sites"]
    chargers = charged_raw["chargers"]
    poi = charged_raw["poi"]
    info = charged_raw["info"]

    # Source dimensions
    add_check(
        "Site record count",
        len(sites) == 229,
        f"Observed: {len(sites)}"
    )
    add_check(
        "Charger record count",
        len(chargers) == 506,
        f"Observed: {len(chargers)}"
    )
    add_check(
        "POI record count",
        len(poi) == 42782,
        f"Observed: {len(poi)}"
    )
    add_check(
        "Info schema",
        list(info.columns) == [
            "city", "country", "abbreviation",
            "total_chargers", "total_sites", "DBSCAN_eps",
            "total_duration", "total_volume", "avg_power"
        ],
        f"Columns: {len(info.columns)}"
    )

    # Identifiers
    add_check(
        "Unique site IDs",
        sites["site_id"].is_unique
    )
    add_check(
        "Unique charger IDs",
        chargers["charger_id"].is_unique
    )
    add_check(
        "Unique POI IDs",
        poi["poi_id"].is_unique
    )
    add_check(
        "All charger site references valid",
        set(chargers["site"]).issubset(set(sites["site_id"]))
    )

    # Charger reconciliation
    add_check(
        "Site charger counts reconcile",
        charger_reconciliation["count_matches"].all(),
        f"Matching: {charger_reconciliation['count_matches'].sum()}/"
        f"{len(charger_reconciliation)}"
    )

    # Operational fact table
    add_check(
        "Expected fact row count",
        len(charged_hourly) == 1_005_768,
        f"Observed: {len(charged_hourly):,}"
    )
    add_check(
        "Unique site-hour keys",
        not charged_hourly.duplicated(
            ["timestamp", "site_id"]
        ).any()
    )
    add_check(
        "229 unique fact sites",
        charged_hourly["site_id"].nunique() == 229
    )
    add_check(
        "4,392 unique fact timestamps",
        charged_hourly["timestamp"].nunique() == 4392
    )
    add_check(
        "No missing operational measures",
        charged_hourly[
            [
                "volume_kwh",
                "duration_hours",
                "e_price_usd_per_kwh",
                "s_price_usd_per_kwh"
            ]
        ].notna().all().all()
    )

    # Weather
    add_check(
        "Weather timestamp alignment",
        set(charged_weather["timestamp"])
        == set(charged_hourly["timestamp"])
    )
    add_check(
        "No missing merged temperature",
        charged_hourly["temp"].notna().all()
    )
    add_check(
        "Precipitation type missingness preserved",
        charged_hourly["preciptype"].isna().sum()
        == charged_weather["preciptype"].isna().sum() * 229
    )

    # Timezone
    add_check(
        "Fact timestamps localized to Los Angeles",
        str(charged_hourly["timestamp"].dt.tz)
        == "America/Los_Angeles"
    )

    # Distance matrix
    add_check(
        "Distance matrix dimensions",
        distance_matrix.shape == (229, 229)
    )
    add_check(
        "Distance matrix symmetric",
        distance_matrix.equals(distance_matrix.T)
    )
    add_check(
        "Distance matrix diagonal zero",
        (distance_matrix.values.diagonal() == 0).all()
    )
    add_check(
        "Distance matrix contains no missing values",
        not distance_matrix.isna().any().any()
    )

    report = pd.DataFrame(checks)

    return report
