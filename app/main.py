from datetime import datetime
from fastapi import FastAPI

app = FastAPI(
    title="Mini Projet API",
    description="Petite API réalisée avec FastAPI pour manipuler GCS et Vertex AI",
    version="1.0.0"
)

@app.get("/hello")
def hello():
    return {"message": "API du mini projet hands-on-ds-tools"}

@app.get("/status")
def status():
    return {"server_time": datetime.now().isoformat()}