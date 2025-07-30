import os
import logging 
from io import BytesIO
from minio import Minio
from minio.error import S3Error
import snowflake.connector
from dotenv import load_dotenv
from datetime import datetime, timezone
from snowflake.connector.pandas_tools import write_pandas
import pandas as pd


# Load environment variables
load_dotenv()


# Set up logging
VSCODE_WORKSPACE_FOLDER = os.getenv('VSCODE_WORKSPACE_FOLDER', os.getcwd())
LOG_DIR = os.path.join(VSCODE_WORKSPACE_FOLDER, 'src/logs')
os.makedirs(LOG_DIR, exist_ok=True)

LOG_FILE = os.path.join(LOG_DIR, 'data_staging.log')

# Clear any existing handlers to avoid duplicates
logging.getLogger("data_staging").handlers.clear()

logger = logging.getLogger("data_staging")
logger.setLevel(logging.INFO)

# Create file handler
#TODO: Set up a rotating file handler to manage log file size
file_handler = logging.FileHandler(LOG_FILE)
file_handler.setLevel(logging.INFO)
formatter = logging.Formatter('%(asctime)s - %(levelname)s - %(message)s')
file_handler.setFormatter(formatter)
logger.addHandler(file_handler)

# Create console handler
console_handler = logging.StreamHandler()
console_handler.setLevel(logging.INFO)
console_handler.setFormatter(formatter)
logger.addHandler(console_handler)

# Test that logging is working
logger.info("Logger initialized successfully")


def strip_all_extensions(filename: str) -> str:
    import os
    base, ext = os.path.splitext(filename)
    while ext:
        base, ext = os.path.splitext(base)
    return base

def process_parquet_object(obj, minio_client, conn, snowflake_db, snowflake_schema):

    logger.info(f"Processing {obj.object_name} from Minio bucket.")
    try:
        minio_response = minio_client.get_object(obj.bucket_name, obj.object_name)
        parquet_bytes_io = BytesIO(minio_response.read())
        minio_response.close()
        minio_response.release_conn()
        logger.info(f"Data from {obj.object_name} read successfully.")
        df_file = pd.read_parquet(parquet_bytes_io)

        df_file['SOURCE_FILE'] = obj.object_name
        df_file['LOAD_TIMESTAMP_UTC'] = datetime.now(timezone.utc)
        df_file.columns = df_file.columns.str.upper()

        table_name = strip_all_extensions(obj.object_name)
        logger.info(f"Writing to Snowflake table: {snowflake_db}.{snowflake_schema}")

        success, nchunks, nrows, _ = write_pandas(
            conn=conn,
            df=df_file,
            table_name=table_name,
            database=snowflake_db,
            schema=snowflake_schema,
            auto_create_table=True,
            overwrite=True,
            quote_identifiers=True,
            use_logical_type=True
        )

        if success:
            logger.info(f"Data successfully written to Snowflake table {snowflake_db}.{snowflake_schema} - {nrows} rows in {nchunks} chunks.")
        else:
            logger.error(f"Failed to write data to Snowflake table with write_pandas to table.")
    except S3Error as e:
        logger.error(f"Minio S3 error: {e}")
    except pd.errors.EmptyDataError as e:
        logger.error(f"Empty data error for {obj.object_name}: {e}")
    except Exception as e:
        logger.error(f"Unexpected error for {obj.object_name}: {e}")


def main(): 
      # Load MinIO and Snowflake credentials from environment variables
    MINIO_EXTERNAL_URL = os.getenv('MINIO_EXTERNAL_URL')
    MINIO_BUCKET_NAME = os.getenv('MINIO_BUCKET_NAME')
    MINIO_ACCESS_KEY = os.getenv('MINIO_ACCESS_KEY')
    MINIO_SECRET_KEY = os.getenv('MINIO_SECRET_KEY')
    SNOWFLAKE_ACCOUNT = os.getenv('SNOWFLAKE_ACCOUNT')
    SNOWFLAKE_USER = os.getenv('SNOWFLAKE_USER')
    SNOWFLAKE_PASSWORD = os.getenv('SNOWFLAKE_PASSWORD')
    SNOWFLAKE_DATABASE = os.getenv('SNOWFLAKE_DATABASE')
    SNOWFLAKE_SCHEMA_BRONZE = os.getenv('SNOWFLAKE_SCHEMA_BRONZE')
    SNOWFLAKE_WAREHOUSE = os.getenv('SNOWFLAKE_WAREHOUSE')
    SNOWFLAKE_ROLE = os.getenv('SNOWFLAKE_ROLE')

    # TARGET_TABLE_NAME = "STARWARS_CREATURES_RAW_PANDAS"


    # Connect to MinIO client
    minio_client = None
    conn = None

    try:
        minio_client = Minio(
            MINIO_EXTERNAL_URL,
            access_key=MINIO_ACCESS_KEY,
            secret_key=MINIO_SECRET_KEY,
            secure=False
        )
        logger.info("Connected to MinIO successfully.")
    except S3Error as e:
        logger.error(f"Error connecting to MinIO: {e}")
        raise


    # Connect to Snowflake
    conn = snowflake.connector.connect(
        user=SNOWFLAKE_USER,
        password=SNOWFLAKE_PASSWORD,
        account=SNOWFLAKE_ACCOUNT,
        database=SNOWFLAKE_DATABASE,
        schema=SNOWFLAKE_SCHEMA_BRONZE,
        warehouse=SNOWFLAKE_WAREHOUSE,
        role=SNOWFLAKE_ROLE
    )
    sf_cursor = conn.cursor()
    logger.info("Connected to Snowflake successfully.")

    
    objects_to_process = minio_client.list_objects(MINIO_BUCKET_NAME, recursive=True)
    for obj in objects_to_process:
            process_parquet_object(obj, minio_client, conn, SNOWFLAKE_DATABASE, SNOWFLAKE_SCHEMA_BRONZE)

    if 'sf_cursor' in locals() and sf_cursor:
        sf_cursor.close()
    if conn:
        conn.close()
    logger.info("Snowflake connection closed.")

if __name__ == "__main__":
    main()



