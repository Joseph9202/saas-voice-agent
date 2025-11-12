#!/bin/bash

# Script para ver logs de Cloud Run

set -e

# Cargar variables de entorno
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

GCP_PROJECT_ID=${GCP_PROJECT_ID:-$(gcloud config get-value project)}
GCP_REGION=${GCP_REGION:-us-central1}
SERVICE_NAME=${CLOUD_RUN_SERVICE_NAME:-n8n-service}

echo "Obteniendo logs de $SERVICE_NAME en $GCP_PROJECT_ID..."
echo "Presiona Ctrl+C para salir"
echo ""

gcloud logging tail "resource.type=cloud_run_revision AND resource.labels.service_name=$SERVICE_NAME" \
    --project=$GCP_PROJECT_ID \
    --format="table(timestamp, severity, textPayload)"
