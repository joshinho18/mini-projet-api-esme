import os
import json
from dotenv import load_dotenv
from google.cloud import storage
from datetime import datetime
from fastapi import FastAPI

load_dotenv()

app = FastAPI(
    title="Mini Projet API",
    description="Petite API réalisée avec FastAPI pour manipuler GCS et Vertex AI",
    version="1.0.0"
)
def read_data():
    client = storage.Client()
    bucket = client.bucket(os.getenv("BUCKET_NAME"))
    blob = bucket.blob(os.getenv("FILE_NAME"))

    if not blob.exists():
        return []

    content = blob.download_as_text()

    if not content.strip():
        return []

    return json.loads(content)


def write_data(data):
    client = storage.Client()
    bucket = client.bucket(os.getenv("BUCKET_NAME"))
    blob = bucket.blob(os.getenv("FILE_NAME"))

    blob.upload_from_string(
        json.dumps(data, indent=2, ensure_ascii=False),
        content_type="application/json"
    )

@app.get("/data")
def get_data():
    return {"data": read_data()}


@app.post("/data")
def add_data(item: dict):
    data = read_data()
    data.append(item)
    write_data(data)
    return {"message": "Entrée ajoutée", "data": item}
 
@app.get("/hello")
def hello():
    return {"message": "API du mini projet hands-on-ds-tools"}

@app.get("/status")
def status():
    return {"server_time": datetime.now().isoformat()}