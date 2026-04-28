#!/usr/bin/env bash
set -euo pipefail

# Usage:
# PROJECT_ID=... REGION=europe-west1 DOCKERHUB_USER=... ./scripts/deploy_frontend.sh

: "${PROJECT_ID:?PROJECT_ID is required}"
: "${DOCKERHUB_USER:?DOCKERHUB_USER is required}"

REGION="${REGION:-europe-west1}"
SERVICE_NAME="${SERVICE_NAME:-mini-projet-frontend}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
IMAGE="docker.io/${DOCKERHUB_USER}/mini-projet-frontend:${IMAGE_TAG}"

echo ">>> Build + push frontend image (linux/amd64): ${IMAGE}"
# --platform linux/amd64: necessaire pour Cloud Run depuis Mac Apple Silicon.
# --provenance/--sbom desactives pour eviter un format OCI non accepte par Cloud Run.
docker buildx build \
  --platform linux/amd64 \
  --provenance=false \
  --sbom=false \
  --push \
  -t "${IMAGE}" \
  ./frontend

DIGEST="$(docker buildx imagetools inspect "${IMAGE}" | awk '/^Digest:/ {print $2; exit}')"
IMAGE_WITH_DIGEST="docker.io/${DOCKERHUB_USER}/mini-projet-frontend@${DIGEST}"
echo ">>> Using digest for deployment: ${IMAGE_WITH_DIGEST}"

echo ">>> Deploying frontend to Cloud Run"
gcloud run deploy "${SERVICE_NAME}" \
  --image "${IMAGE_WITH_DIGEST}" \
  --region "${REGION}" \
  --platform managed \
  --allow-unauthenticated

FRONTEND_URL="$(gcloud run services describe "${SERVICE_NAME}" --region "${REGION}" --format='value(status.url)')"
echo ">>> Frontend deployed: ${FRONTEND_URL}"
echo ">>> In the UI, set URL API to your API Cloud Run URL."
