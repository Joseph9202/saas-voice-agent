#!/bin/bash

# Script para deployar n8n en Google Cloud Run
# Asegúrate de ejecutar setup-gcp.sh primero

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Deploy de n8n a Google Cloud Run ===${NC}\n"

# Verificar que existe .env
if [ ! -f .env ]; then
    echo -e "${RED}Error: Archivo .env no encontrado${NC}"
    echo "Ejecuta primero: ./scripts/setup-gcp.sh"
    exit 1
fi

# Cargar variables de entorno
export $(cat .env | grep -v '^#' | xargs)

# Verificar variables requeridas
if [ -z "$GCP_PROJECT_ID" ] || [ -z "$GCP_REGION" ]; then
    echo -e "${RED}Error: Variables GCP_PROJECT_ID y GCP_REGION son requeridas${NC}"
    exit 1
fi

echo -e "${YELLOW}Proyecto: $GCP_PROJECT_ID${NC}"
echo -e "${YELLOW}Región: $GCP_REGION${NC}\n"

# Configurar proyecto
gcloud config set project $GCP_PROJECT_ID

# Build de la imagen
echo -e "${GREEN}Construyendo imagen Docker...${NC}"
IMAGE_NAME="gcr.io/$GCP_PROJECT_ID/n8n:latest"
docker build -t $IMAGE_NAME .

# Push de la imagen
echo -e "\n${GREEN}Subiendo imagen a Container Registry...${NC}"
docker push $IMAGE_NAME

# Deploy a Cloud Run
echo -e "\n${GREEN}Desplegando a Cloud Run...${NC}"
gcloud run deploy n8n-service \
    --image=$IMAGE_NAME \
    --platform=managed \
    --region=$GCP_REGION \
    --allow-unauthenticated \
    --port=8080 \
    --memory=1Gi \
    --cpu=1 \
    --min-instances=1 \
    --max-instances=10 \
    --set-secrets="N8N_BASIC_AUTH_USER=n8n-basic-auth-user:latest,N8N_BASIC_AUTH_PASSWORD=n8n-basic-auth-password:latest,N8N_ENCRYPTION_KEY=n8n-encryption-key:latest" \
    --set-env-vars="N8N_PORT=8080,N8N_PROTOCOL=https,NODE_ENV=production,GENERIC_TIMEZONE=America/Mexico_City"

# Obtener URL del servicio
SERVICE_URL=$(gcloud run services describe n8n-service --platform=managed --region=$GCP_REGION --format='value(status.url)')

# Actualizar WEBHOOK_URL
echo -e "\n${GREEN}Actualizando WEBHOOK_URL...${NC}"
gcloud run services update n8n-service \
    --platform=managed \
    --region=$GCP_REGION \
    --set-env-vars="WEBHOOK_URL=$SERVICE_URL/"

echo -e "\n${GREEN}✓ Deploy completado exitosamente!${NC}"
echo -e "\n${GREEN}Tu instancia de n8n está disponible en:${NC}"
echo -e "${YELLOW}$SERVICE_URL${NC}"
echo -e "\n${GREEN}Credenciales:${NC}"
echo -e "Usuario: ${YELLOW}$N8N_BASIC_AUTH_USER${NC}"
echo -e "Contraseña: ${YELLOW}[configurada en Secret Manager]${NC}"
