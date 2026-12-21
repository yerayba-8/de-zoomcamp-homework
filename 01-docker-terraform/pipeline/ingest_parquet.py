#!/usr/bin/env python
# coding: utf-8

import click
import pandas as pd
from sqlalchemy import create_engine



@click.command()
@click.option('--pg-user', default='root', help='PostgreSQL user')
@click.option('--pg-pass', default='root', help='PostgreSQL password')
@click.option('--pg-host', default='localhost', help='PostgreSQL host')
@click.option('--pg-port', default=5433, type=int, help='PostgreSQL port')
@click.option('--pg-db', default='ny_taxi', help='PostgreSQL database name')
@click.option('--target-table', default='green_taxi_trips', help='Target table name')
@click.option('--file', default='green_tripdata_2025-11.parquet',  help='Parquet file name')
def run(pg_user, pg_pass, pg_host, pg_port, pg_db, target_table,file):
    df_green = pd.read_parquet(file)
    engine = create_engine(f'postgresql+psycopg://{pg_user}:{pg_pass}@{pg_host}:{pg_port}/{pg_db}')
    
    df_green.to_sql(
        name=target_table, 
        con=engine, 
        if_exists='replace', 
        index=False,
        chunksize=100000)
    print("Inserted:", len(df_green))


if __name__ == '__main__':
    run()