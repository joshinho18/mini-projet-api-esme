#!/usr/bin/env bash
set -euo pipefail

# Usage:
# PROJECT_ID=my-project BUCKET_NAME=my-bucket REGION=europe-west1 ./scripts/setup_gcp.sh

: "${PROJECT_ID:?PROJECT_ID is required}"
: "${BUCKET_NAME:?BUCKET_NAME is required}"
REGION="${REGION:-europe-west1}"
SERVICE_ACCOUNT_NAME="${SERVICE_ACCOUNT_NAME:-mini-projet-sa}"
FILE_NAME="${FILE_NAME:-data.json}"

echo ">>> Configuring gcloud project: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

echo ">>> Enabling required services"
gcloud services enable \
  run.googleapis.com \
  storage.googleapis.com \
  aiplatform.googleapis.com

echo ">>> Creating bucket if needed: gs://${BUCKET_NAME}"
if ! gcloud storage buckets describe "gs://${BUCKET_NAME}" >/dev/null 2>&1; then
  gcloud storage buckets create "gs://${BUCKET_NAME}" --location="${REGION}"
else
  echo "Bucket already exists, skipping creation"
fi

echo ">>> Uploading empty JSON file if needed: ${FILE_NAME}"
tmp_file="$(mktemp)"
printf "[]" > "${tmp_file}"
gcloud storage cp "${tmp_file}" "gs://${BUCKET_NAME}/${FILE_NAME}"
rm -f "${tmp_file}"

SA_EMAIL="${SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
echo ">>> Creating service account if needed: ${SA_EMAIL}"
if ! gcloud iam service-accounts describe "${SA_EMAIL}" >/dev/null 2>&1; then
  gcloud iam service-accounts create "${SERVICE_ACCOUNT_NAME}" \
    --display-name="Mini projet service account"
else
  echo "Service account already exists, skipping creation"
fi

echo ">>> Granting IAM roles to ${SA_EMAIL}"
gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${SA_EMAIL}" \
  --role="roles/storage.objectAdmin"

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${SA_EMAIL}" \
  --role="roles/aiplatform.user"

echo ">>> Setup complete"
echo "SERVICE_ACCOUNT_EMAIL=${SA_EMAIL}"
