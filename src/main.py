import os
import requests
from minio import Minio
from dotenv import load_dotenv
from io import BytesIO
import logging
import polars as pl
import zipfile
from logging.handlers import RotatingFileHandler


load_dotenv()

MINIO_EXTERNAL_URL = os.getenv('MINIO_EXTERNAL_URL')
MINIO_BUCKET_NAME = os.getenv('MINIO_BUCKET_NAME')
minio_client = Minio(
    MINIO_EXTERNAL_URL,
    access_key=os.getenv('MINIO_ACCESS_KEY'),
    secret_key=os.getenv('MINIO_SECRET_KEY'),
    secure=False
)

CA_COVID_TESTS_URL = os.getenv('CA_COVID_TESTS_ENDPOINT')
CA_ANTIBODY_URL = os.getenv('CA_ANTIBODY_ENDPOINT')
US_ENDPOINT = os.getenv('US_ENDPOINT')

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        RotatingFileHandler(os.path.join('src/logs', 'data_ingestion.log'), maxBytes=10*1024*1024, backupCount=5
        ),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)


def fetch_and_extract_csv(url: str) -> pl.DataFrame:
    logger.info(f"Fetching zipped CSV from {url}")
    response = requests.get(url)
    if response.status_code != 200:
        logger.error(f"Failed to fetch data from {url}, status code: {response.status_code}")
        raise Exception(f"Failed to fetch data from {url}")
    with zipfile.ZipFile(BytesIO(response.content)) as z:
        csv_filename = z.namelist()[0]
        logger.info(f"Extracting {csv_filename} from zip")
        with z.open(csv_filename) as csvfile:
            df = pl.read_csv(csvfile)
    return df

def fetch_csv(url: str) -> pl.DataFrame:
    logger.info(f"Fetching CSV from {url}")
    response = requests.get(url)
    if response.status_code != 200:
        logger.error(f"Failed to fetch data from {url}, status code: {response.status_code}")
        raise Exception(f"Failed to fetch data from {url}")
    df = pl.read_csv(BytesIO(response.content), infer_schema_length=10000)
    return df

def upload_parquet_to_minio(df: pl.DataFrame, filename: str):
    buffer = BytesIO()
    df.write_parquet(buffer)
    buffer.seek(0)
    logger.info(f"Uploading {filename} to MinIO as Parquet")
    minio_client.put_object(
        MINIO_BUCKET_NAME,
        filename,
        buffer,
        buffer.getbuffer().nbytes,
        content_type='application/octet-stream'
    )
    logger.info(f"Successfully uploaded {filename} to MinIO")


def main():
    df=fetch_and_extract_csv(CA_COVID_TESTS_URL)
    upload_parquet_to_minio(df, "CA_COVID_TESTS.parquet")
    df_ca= fetch_and_extract_csv(CA_ANTIBODY_URL)
    upload_parquet_to_minio(df_ca, "CA_ANTIBODY.parquet")
    df_us = fetch_csv(US_ENDPOINT)
    upload_parquet_to_minio(df_us, "US_COVID_TESTS.parquet")


if __name__ == "__main__":
    main()
