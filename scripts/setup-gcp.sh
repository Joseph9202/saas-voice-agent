#!/bin/bash

# Script para configurar el proyecto de GCP para n8n
# Ejecutar este script después de crear un proyecto en GCP

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Configuración de GCP para n8n ===${NC}\n"

# Verificar que gcloud esté instalado
if ! command -v gcloud &> /dev/null; then
    echo -e "${RED}Error: gcloud CLI no está instalado${NC}"
    echo "Instala gcloud desde: https://cloud.google.com/sdk/docs/install"
    exit 1
fi

# Solicitar información del proyecto
read -p "Ingresa tu GCP Project ID: " PROJECT_ID
read -p "Ingresa la región (default: us-central1): " REGION
REGION=${REGION:-us-central1}

echo -e "\n${YELLOW}Configurando proyecto: $PROJECT_ID en región: $REGION${NC}\n"

# Configurar el proyecto
gcloud config set project $PROJECT_ID

# Habilitar APIs necesarias
echo -e "${GREEN}Habilitando APIs necesarias...${NC}"
gcloud services enable \
    run.googleapis.com \
    cloudbuild.googleapis.com \
    containerregistry.googleapis.com \
    secretmanager.googleapis.com \
    sqladmin.googleapis.com

# Crear secretos en Secret Manager
echo -e "\n${GREEN}Configurando secretos en Secret Manager...${NC}"

read -p "Ingresa usuario para n8n (default: admin): " N8N_USER
N8N_USER=${N8N_USER:-admin}

read -sp "Ingresa contraseña para n8n: " N8N_PASSWORD
echo

# Generar encryption key
N8N_ENCRYPTION_KEY=$(openssl rand -base64 32)

# Crear secretos
echo -n "$N8N_USER" | gcloud secrets create n8n-basic-auth-user \
    --data-file=- \
    --replication-policy="automatic" || echo "Secret n8n-basic-auth-user ya existe"

echo -n "$N8N_PASSWORD" | gcloud secrets create n8n-basic-auth-password \
    --data-file=- \
    --replication-policy="automatic" || echo "Secret n8n-basic-auth-password ya existe"

echo -n "$N8N_ENCRYPTION_KEY" | gcloud secrets create n8n-encryption-key \
    --data-file=- \
    --replication-policy="automatic" || echo "Secret n8n-encryption-key ya existe"

# Otorgar permisos a Cloud Run para acceder a los secretos
echo -e "\n${GREEN}Configurando permisos...${NC}"
PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format="value(projectNumber)")
SERVICE_ACCOUNT="$PROJECT_NUMBER-compute@developer.gserviceaccount.com"

for secret in n8n-basic-auth-user n8n-basic-auth-password n8n-encryption-key; do
    gcloud secrets add-iam-policy-binding $secret \
        --member="serviceAccount:$SERVICE_ACCOUNT" \
        --role="roles/secretmanager.secretAccessor"
done

# Crear archivo .env local
echo -e "\n${GREEN}Creando archivo .env local...${NC}"
cat > .env << EOF
N8N_BASIC_AUTH_USER=$N8N_USER
N8N_BASIC_AUTH_PASSWORD=$N8N_PASSWORD
N8N_HOST=localhost
N8N_PROTOCOL=http
WEBHOOK_URL=http://localhost:5678/
GENERIC_TIMEZONE=America/Mexico_City
GCP_PROJECT_ID=$PROJECT_ID
GCP_REGION=$REGION
CLOUD_RUN_SERVICE_NAME=n8n-service
N8N_ENCRYPTION_KEY=$N8N_ENCRYPTION_KEY
EOF

echo -e "\n${GREEN}✓ Configuración completada!${NC}"
echo -e "\nPuedes deployar ahora usando: ${YELLOW}./scripts/deploy.sh${NC}"
echo -e "O usar Cloud Build: ${YELLOW}gcloud builds submit${NC}"
