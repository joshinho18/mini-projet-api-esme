import os
import json
from dotenv import load_dotenv
from google.cloud import storage
from datetime import datetime
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import vertexai
from vertexai.generative_models import GenerativeModel

load_dotenv()

app = FastAPI(
    title="Mini Projet API",
    description="Petite API réalisée avec FastAPI pour manipuler GCS et Vertex AI",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=os.getenv("ALLOWED_ORIGINS", "*").split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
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

def generate_poem(topic: str):
    vertexai.init(
        project=os.getenv("GCP_PROJECT_ID"),
        location=os.getenv("VERTEX_LOCATION", "europe-west1")
    )

    model = GenerativeModel(os.getenv("VERTEX_MODEL", "gemini-2.5-flash"))
    prompt = f"Ecris un petit poeme en francais sur le theme suivant: {topic}"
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
def get_poem(topic: str = "les projets en groupe en informatique"):
    poem = generate_poem(topic)
    return {"topic": topic, "poem": poem}