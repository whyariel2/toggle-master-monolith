import os
import json
import botocore
from botocore.exceptions import ClientError

AWS_ENVS = {"dev", "qas", "prd"}

def _from_env():
  return {
    "host": os.environ["DB_HOST"],
    "dbname": os.environ["DB_NAME"],
    "user": os.environ["DB_USER"],
    "password": os.environ["DB_PASSWORD"]
  }

def _from_aws():
  region=os.environ["AWS_REGION"]
  name=os.environ["DB_SECRET_NAME"]

  client = botocore.client(
    service_name='secretsmanager',
    region_name=region
  )

  try:
    response = client.get_secret_value(SecretId=name)
  except ClientError as e:
    raise f"[Error] {e}"

  credentials = json.loads(response['SecretString'])
  
  return {
    "host": credentials["host"],
    "dbname": os.environ["DB_NAME"],
    "user": credentials["username"],
    "password": credentials["password"]
  }

# Retorna credenciais de acordo com ambiente indicado
def get_db_credentials():
  app_env = os.environ["APP_ENV"].lower()

  if app_env == "local":
    return _from_env()
  if app_env in AWS_ENVS:
    return _from_aws()