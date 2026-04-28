# mini-projet-api-esme

Mini projet ESME : API FastAPI + frontend HTML/JS, conteneurises et deployes sur Google Cloud Run.

## Fonctionnalites

### API FastAPI

- `GET /hello` : message de bienvenue
- `GET /status` : date/heure serveur
- `GET /data` : lecture des donnees JSON depuis Google Cloud Storage
- `POST /data` : ajout d'une entree dans le JSON sur Google Cloud Storage
- `GET /poem?topic=...` : generation d'un poeme via Vertex AI

### Frontend

- Affiche les donnees (`GET /data`)
- Ajoute une entree (`POST /data`)
- Genere un poeme (`GET /poem`)
- Champ de configuration de l'URL API (utile en local et en Cloud Run)

## Prerequis

- Python 3.12+
- Docker Desktop
- Compte Docker Hub
- Projet GCP actif
- `gcloud` CLI installe et connecte

## Variables d'environnement API

L'API utilise les variables suivantes :

- `BUCKET_NAME` : nom du bucket GCS
- `FILE_NAME` : chemin du fichier JSON (ex: `data.json`)
- `GCP_PROJECT_ID` : id du projet GCP
- `VERTEX_LOCATION` : region Vertex AI (ex: `europe-west1`)
- `VERTEX_MODEL` : modele (ex: `gemini-2.5-flash`)
- `ALLOWED_ORIGINS` : origines CORS separees par des virgules

## Execution locale

1) Installer les dependances :

```bash
pip install -r requirements.txt
```

2) Exporter les variables d'environnement (exemple) :

```bash
export BUCKET_NAME="mini-projet-esme-bucket"
export FILE_NAME="data.json"
export GCP_PROJECT_ID="votre-project-id"
export VERTEX_LOCATION="europe-west1"
export VERTEX_MODEL="gemini-2.5-flash"
export ALLOWED_ORIGINS="http://localhost:8081,http://localhost:8080"
```

3) Lancer l'API :

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload
```

4) Lancer le frontend localement (depuis `frontend/`) :

```bash
docker build -t mini-projet-frontend .
docker run --rm -p 8081:8080 mini-projet-frontend
```

Puis ouvrir `http://localhost:8081` et verifier que l'URL API est `http://localhost:8080`.

## Build Docker

### API

```bash
docker build -t <dockerhub_user>/mini-projet-api:latest .
docker push <dockerhub_user>/mini-projet-api:latest
```

### Frontend

```bash
docker build -t <dockerhub_user>/mini-projet-frontend:latest ./frontend
docker push <dockerhub_user>/mini-projet-frontend:latest
```

## Deploiement GCP (Cloud Run)

### Option A - Manuel (commandes detaillees)

```bash
gcloud projects create <PROJECT_ID> --name="mini-projet-api-esme"
gcloud config set project <PROJECT_ID>
gcloud services enable run.googleapis.com storage.googleapis.com aiplatform.googleapis.com artifactregistry.googleapis.com
```

### 2) Bucket + fichier JSON vide

```bash
gcloud storage buckets create gs://<BUCKET_NAME> --location=europe-west1
printf "[]" > data.json
gcloud storage cp data.json gs://<BUCKET_NAME>/data.json
```

### 3) Service account + roles

```bash
gcloud iam service-accounts create mini-projet-sa --display-name="Mini projet service account"
gcloud projects add-iam-policy-binding <PROJECT_ID> \
  --member="serviceAccount:mini-projet-sa@<PROJECT_ID>.iam.gserviceaccount.com" \
  --role="roles/storage.objectAdmin"
gcloud projects add-iam-policy-binding <PROJECT_ID> \
  --member="serviceAccount:mini-projet-sa@<PROJECT_ID>.iam.gserviceaccount.com" \
  --role="roles/aiplatform.user"
```

### 4) Deploiement API Cloud Run

```bash
gcloud run deploy mini-projet-api \
  --image docker.io/<dockerhub_user>/mini-projet-api:latest \
  --region europe-west1 \
  --platform managed \
  --allow-unauthenticated \
  --service-account mini-projet-sa@<PROJECT_ID>.iam.gserviceaccount.com \
  --set-env-vars BUCKET_NAME=<BUCKET_NAME>,FILE_NAME=data.json,GCP_PROJECT_ID=<PROJECT_ID>,VERTEX_LOCATION=europe-west1,VERTEX_MODEL=gemini-2.5-flash,ALLOWED_ORIGINS=<FRONTEND_URL>
```

### 5) Deploiement Frontend Cloud Run

```bash
gcloud run deploy mini-projet-frontend \
  --image docker.io/<dockerhub_user>/mini-projet-frontend:latest \
  --region europe-west1 \
  --platform managed \
  --allow-unauthenticated
```

Configurer ensuite l'URL API dans l'interface frontend (champ "URL API") avec l'URL publique de `mini-projet-api`.

### Option B - Rapide avec scripts (recommande pour Harold)

Depuis la racine du projet :

1) Setup GCP (services, bucket, IAM, fichier JSON) :

```bash
PROJECT_ID="<PROJECT_ID>" \
BUCKET_NAME="<BUCKET_NAME>" \
REGION="europe-west1" \
./scripts/setup_gcp.sh
```

2) Deployer le frontend d'abord (pour recuperer son URL) :

```bash
PROJECT_ID="<PROJECT_ID>" \
DOCKERHUB_USER="<dockerhub_user>" \
REGION="europe-west1" \
./scripts/deploy_frontend.sh
```

3) Deployer l'API avec l'URL frontend autorisee en CORS :

```bash
PROJECT_ID="<PROJECT_ID>" \
BUCKET_NAME="<BUCKET_NAME>" \
DOCKERHUB_USER="<dockerhub_user>" \
FRONTEND_URL="<FRONTEND_URL>" \
REGION="europe-west1" \
./scripts/deploy_api.sh
```

4) Verifier l'API :

```bash
API_URL="<API_URL>" ./scripts/smoke_test.sh
```

## URLs finales (a completer avant rendu)

- URL API Cloud Run : `https://mini-projet-api-mxaxuzrp6a-ew.a.run.app`
- URL Frontend Cloud Run : `https://mini-projet-frontend-mxaxuzrp6a-ew.a.run.app`
- Image Docker Hub API : `https://hub.docker.com/r/haroldmalherbe/mini-projet-api`
- Image Docker Hub Frontend : `https://hub.docker.com/r/haroldmalherbe/mini-projet-frontend`

## Repartition des roles

- Jade : developpement de l'API FastAPI (`/hello`, `/status`, `/data`, `/poem`), Dockerfile API, requirements
- Josh : creation du repo GitHub, frontend `index.html`, Dockerfile frontend, PR/merge
- Harold : infrastructure GCP (projet, APIs, bucket, IAM), publication Docker Hub, deploiement Cloud Run (API + frontend), completion README et liens finaux

## Verification rapide

- `GET /hello` repond correctement
- `GET /status` renvoie un timestamp ISO
- `POST /data` ajoute une entree dans GCS
- `GET /data` affiche les donnees mises a jour
- `GET /poem?topic=cloud` renvoie un poeme
- Frontend en Cloud Run appelle bien l'API Cloud Run

## Checklist rendu final (Harold)

- [ ] `setup_gcp.sh` execute sans erreur
- [ ] API deployee sur Cloud Run et accessible publiquement
- [ ] Frontend deploye sur Cloud Run et accessible publiquement
- [ ] Images API + frontend poussees sur Docker Hub
- [ ] `smoke_test.sh` passe en succes
- [ ] URLs Cloud Run + Docker Hub renseignees ci-dessus
- [ ] Commit sur branche `feature/harold-deployment`
- [ ] Pull Request ouverte vers `main`