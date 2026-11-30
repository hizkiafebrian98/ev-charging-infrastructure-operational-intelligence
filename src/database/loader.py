
import pandas as pd

from sqlalchemy import (
    MetaData,
    Table,
    func,
    inspect,
    select,
)


def load_dataframe(
    engine,
    dataframe: pd.DataFrame,
    schema: str,
    table_name: str,
    chunksize: int = 5_000,
) -> dict:
    """Append a DataFrame to an existing PostgreSQL table."""

    if not isinstance(dataframe, pd.DataFrame):
        raise TypeError("dataframe must be a pandas DataFrame.")

    if dataframe.columns.duplicated().any():
        raise ValueError("DataFrame contains duplicate column names.")

    if chunksize < 1:
        raise ValueError("chunksize must be greater than zero.")

    with engine.begin() as connection:

        inspector = inspect(connection)

        if not inspector.has_table(table_name, schema=schema):
            raise ValueError(
                f"Target table does not exist: {schema}.{table_name}"
            )

        target = Table(
            table_name,
            MetaData(),
            schema=schema,
            autoload_with=connection,
        )

        target_columns = {
            column.name: column
            for column in target.columns
        }

        dataframe_columns = set(dataframe.columns)
        target_column_names = set(target_columns)

        unexpected_columns = dataframe_columns - target_column_names

        if unexpected_columns:
            raise ValueError(
                f"Unexpected columns for {schema}.{table_name}: "
                f"{sorted(unexpected_columns)}"
            )

        missing_required_columns = [
            column.name
            for column in target.columns
            if (
                column.name not in dataframe_columns
                and not column.nullable
                and column.server_default is None
                and column.identity is None
                and column.computed is None
            )
        ]

        if missing_required_columns:
            raise ValueError(
                f"Missing required columns for {schema}.{table_name}: "
                f"{missing_required_columns}"
            )

        ordered_columns = [
            column.name
            for column in target.columns
            if column.name in dataframe_columns
        ]

        load_df = dataframe.loc[:, ordered_columns]

        count_before = connection.execute(
            select(func.count()).select_from(target)
        ).scalar_one()

        if not load_df.empty:
            load_df.to_sql(
                name=table_name,
                con=connection,
                schema=schema,
                if_exists="append",
                index=False,
                chunksize=chunksize,
                method=None,
            )

        count_after = connection.execute(
            select(func.count()).select_from(target)
        ).scalar_one()

        inserted_rows = count_after - count_before

        if inserted_rows != len(load_df):
            raise RuntimeError(
                f"Row-count mismatch for {schema}.{table_name}: "
                f"expected {len(load_df)}, observed {inserted_rows}."
            )

    return {
        "schema": schema,
        "table": table_name,
        "rows_before": count_before,
        "rows_inserted": inserted_rows,
        "rows_after": count_after,
        "status": "SUCCESS",
    }
