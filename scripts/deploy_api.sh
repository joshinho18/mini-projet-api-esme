#!/usr/bin/env bash
set -euo pipefail

# Usage:
# PROJECT_ID=... REGION=europe-west1 BUCKET_NAME=... DOCKERHUB_USER=... FRONTEND_URL=... ./scripts/deploy_api.sh

: "${PROJECT_ID:?PROJECT_ID is required}"
: "${BUCKET_NAME:?BUCKET_NAME is required}"
: "${DOCKERHUB_USER:?DOCKERHUB_USER is required}"
: "${FRONTEND_URL:?FRONTEND_URL is required}"

REGION="${REGION:-europe-west1}"
SERVICE_NAME="${SERVICE_NAME:-mini-projet-api}"
SERVICE_ACCOUNT_NAME="${SERVICE_ACCOUNT_NAME:-mini-projet-sa}"
VERTEX_MODEL="${VERTEX_MODEL:-gemini-2.5-flash}"
FILE_NAME="${FILE_NAME:-data.json}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
IMAGE="docker.io/${DOCKERHUB_USER}/mini-projet-api:${IMAGE_TAG}"
SA_EMAIL="${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"

echo ">>> Build + push API image (linux/amd64): ${IMAGE}"
# --platform linux/amd64: necessaire pour Cloud Run depuis Mac Apple Silicon.
# --provenance/--sbom desactives pour eviter un format OCI non accepte par Cloud Run.
docker buildx build \
  --platform linux/amd64 \
  --provenance=false \
  --sbom=false \
  --push \
  -t "${IMAGE}" \
  .

DIGEST="$(docker buildx imagetools inspect "${IMAGE}" | awk '/^Digest:/ {print $2; exit}')"
IMAGE_WITH_DIGEST="docker.io/${DOCKERHUB_USER}/mini-projet-api@${DIGEST}"
echo ">>> Using digest for deployment: ${IMAGE_WITH_DIGEST}"

echo ">>> Deploying API to Cloud Run"
gcloud run deploy "${SERVICE_NAME}" \
  --image "${IMAGE_WITH_DIGEST}" \
  --region "${REGION}" \
  --platform managed \
  --allow-unauthenticated \
  --service-account "${SA_EMAIL}" \
  --set-env-vars "BUCKET_NAME=${BUCKET_NAME},FILE_NAME=${FILE_NAME},GCP_PROJECT_ID=${PROJECT_ID},VERTEX_LOCATION=${REGION},VERTEX_MODEL=${VERTEX_MODEL},ALLOWED_ORIGINS=${FRONTEND_URL}"

API_URL="$(gcloud run services describe "${SERVICE_NAME}" --region "${REGION}" --format='value(status.url)')"
echo ">>> API deployed: ${API_URL}"
