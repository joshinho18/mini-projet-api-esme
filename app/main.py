import os
import json
from dotenv import load_dotenv
from google.cloud import storage
from datetime import datetime
from fastapi import FastAPI
import vertexai
from vertexai.generative_models import GenerativeModel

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

def generate_poem():
    vertexai.init(
        project="project-872b8442-97ae-4fad-8ca",
        location="europe-west1"
    )

    model = GenerativeModel("gemini-2.5-flash")
    prompt = "Écris un  petit poème sur les projets en groupe en informatique en étude supérieur."
    response = model.generate_content(prompt)
    return response.text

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

@app.get("/poem")
def get_poem():
    poem = generate_poem()
    return poem.split("\n")