import os
import json
import boto3
from botocore.exceptions import ClientError

def get_db_credentials():
  region=os.environ["AWS_REGION"]
  name=os.environ["DB_SECRET_NAME"]

  client = boto3.client(
    service_name='secretsmanager',
    region_name=region
  )
  
  try:
    response = client.get_secret_value(SecretId=name)
  except ClientError as e:
    raise f"[Error] {e}"

  return json.loads(response['SecretString'])