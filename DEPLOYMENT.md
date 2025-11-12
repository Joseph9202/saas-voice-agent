# Guía de Deployment de n8n en Google Cloud Platform

Esta guía te ayudará a deployar n8n en Google Cloud Platform usando Cloud Run.

## Tabla de Contenidos

- [Requisitos Previos](#requisitos-previos)
- [Configuración Inicial](#configuración-inicial)
- [Deployment](#deployment)
- [Desarrollo Local](#desarrollo-local)
- [Mantenimiento](#mantenimiento)
- [Troubleshooting](#troubleshooting)

## Requisitos Previos

Antes de comenzar, asegúrate de tener:

1. **Cuenta de Google Cloud Platform**
   - Crea una cuenta en [GCP Console](https://console.cloud.google.com)
   - Crea un nuevo proyecto o usa uno existente
   - Habilita la facturación en tu proyecto

2. **Google Cloud SDK (gcloud CLI)**
   ```bash
   # Instalar gcloud CLI
   # https://cloud.google.com/sdk/docs/install

   # Autenticarse
   gcloud auth login

   # Autenticarse con Docker
   gcloud auth configure-docker
   ```

3. **Docker y Docker Compose** (para desarrollo local)
   - [Instalar Docker](https://docs.docker.com/get-docker/)
   - [Instalar Docker Compose](https://docs.docker.com/compose/install/)

## Configuración Inicial

### 1. Clonar el repositorio

```bash
git clone <tu-repositorio>
cd saas-voice-agent
```

### 2. Ejecutar el script de configuración

Este script configurará automáticamente tu proyecto de GCP:

```bash
./scripts/setup-gcp.sh
```

El script te pedirá:
- **Project ID**: Tu ID de proyecto de GCP
- **Región**: Región donde deployar (default: us-central1)
- **Usuario n8n**: Usuario para autenticación básica (default: admin)
- **Contraseña n8n**: Contraseña segura para acceder a n8n

El script automáticamente:
- Habilitará las APIs necesarias de GCP
- Creará secretos en Secret Manager
- Configurará permisos
- Generará un archivo `.env` local

### 3. Verificar configuración

Revisa el archivo `.env` generado y ajusta cualquier configuración según tus necesidades.

## Deployment

### Opción 1: Deployment Manual con Script

```bash
./scripts/deploy.sh
```

Este script:
1. Construye la imagen Docker
2. La sube a Google Container Registry
3. Deploya el servicio en Cloud Run
4. Configura las variables de entorno y secretos

### Opción 2: Deployment con Cloud Build

Para CI/CD automático:

```bash
gcloud builds submit
```

Esto usará el archivo `cloudbuild.yaml` para construir y deployar automáticamente.

### Opción 3: Deployment Manual Paso a Paso

```bash
# 1. Configurar proyecto
gcloud config set project YOUR_PROJECT_ID

# 2. Build de la imagen
docker build -t gcr.io/YOUR_PROJECT_ID/n8n:latest .

# 3. Push a Container Registry
docker push gcr.io/YOUR_PROJECT_ID/n8n:latest

# 4. Deploy a Cloud Run
gcloud run deploy n8n-service \
  --image=gcr.io/YOUR_PROJECT_ID/n8n:latest \
  --platform=managed \
  --region=us-central1 \
  --allow-unauthenticated \
  --port=8080 \
  --memory=1Gi \
  --cpu=1 \
  --min-instances=1 \
  --max-instances=10 \
  --set-secrets="N8N_BASIC_AUTH_USER=n8n-basic-auth-user:latest,N8N_BASIC_AUTH_PASSWORD=n8n-basic-auth-password:latest,N8N_ENCRYPTION_KEY=n8n-encryption-key:latest" \
  --set-env-vars="N8N_PORT=8080,N8N_PROTOCOL=https,NODE_ENV=production"
```

## Desarrollo Local

### Iniciar n8n localmente

```bash
# Opción 1: Usar el script
./scripts/local-dev.sh

# Opción 2: Docker Compose directo
docker-compose up -d
```

Accede a n8n en: http://localhost:5678

### Ver logs locales

```bash
docker-compose logs -f
```

### Detener n8n local

```bash
docker-compose down
```

## Mantenimiento

### Ver logs de producción

```bash
./scripts/logs.sh
```

O directamente:

```bash
gcloud logging tail "resource.type=cloud_run_revision AND resource.labels.service_name=n8n-service" \
  --project=YOUR_PROJECT_ID
```

### Actualizar configuración

Para actualizar variables de entorno:

```bash
gcloud run services update n8n-service \
  --region=us-central1 \
  --set-env-vars="NEW_VAR=value"
```

Para actualizar secretos:

```bash
# Actualizar un secreto
echo -n "new-value" | gcloud secrets versions add SECRET_NAME --data-file=-

# El servicio usará automáticamente la versión 'latest'
```

### Escalar el servicio

```bash
gcloud run services update n8n-service \
  --region=us-central1 \
  --min-instances=2 \
  --max-instances=20 \
  --memory=2Gi \
  --cpu=2
```

### Backup de workflows

```bash
./scripts/backup.sh
```

**Nota**: Para producción, considera configurar un volumen persistente usando Cloud SQL o Cloud Storage.

## Configuración de Base de Datos (Opcional)

Para producción, se recomienda usar Cloud SQL PostgreSQL para persistencia:

### 1. Crear instancia de Cloud SQL

```bash
gcloud sql instances create n8n-db \
  --database-version=POSTGRES_14 \
  --tier=db-f1-micro \
  --region=us-central1
```

### 2. Crear base de datos

```bash
gcloud sql databases create n8n --instance=n8n-db
```

### 3. Crear usuario

```bash
gcloud sql users create n8n-user \
  --instance=n8n-db \
  --password=YOUR_SECURE_PASSWORD
```

### 4. Actualizar Cloud Run para conectar a Cloud SQL

```bash
gcloud run services update n8n-service \
  --region=us-central1 \
  --add-cloudsql-instances=YOUR_PROJECT_ID:us-central1:n8n-db \
  --set-env-vars="DB_TYPE=postgresdb,DB_POSTGRESDB_HOST=/cloudsql/YOUR_PROJECT_ID:us-central1:n8n-db,DB_POSTGRESDB_DATABASE=n8n,DB_POSTGRESDB_USER=n8n-user" \
  --set-secrets="DB_POSTGRESDB_PASSWORD=n8n-db-password:latest"
```

## Configuración de Dominio Personalizado

### 1. Mapear dominio

```bash
gcloud run domain-mappings create \
  --service=n8n-service \
  --domain=n8n.tudominio.com \
  --region=us-central1
```

### 2. Actualizar WEBHOOK_URL

```bash
gcloud run services update n8n-service \
  --region=us-central1 \
  --set-env-vars="WEBHOOK_URL=https://n8n.tudominio.com/"
```

## Costos Estimados

Para un uso moderado (instancia mínima):
- **Cloud Run**: ~$10-30/mes (1 instancia mínima, 1GB RAM)
- **Container Registry**: ~$0.10/GB/mes
- **Cloud SQL** (opcional): ~$10-50/mes (db-f1-micro)
- **Secret Manager**: Primeros 6 secretos gratis

**Nota**: Los costos pueden variar según el uso real.

## Troubleshooting

### Error: "Permission denied"

Verifica que las APIs estén habilitadas:

```bash
gcloud services list --enabled
```

Habilita las APIs necesarias:

```bash
gcloud services enable run.googleapis.com cloudbuild.googleapis.com
```

### Error: "Failed to pull image"

Verifica autenticación con Docker:

```bash
gcloud auth configure-docker
```

### El servicio no inicia

Revisa los logs:

```bash
./scripts/logs.sh
```

### Problemas con secretos

Verifica que el servicio tenga permisos:

```bash
gcloud secrets get-iam-policy SECRET_NAME
```

Otorga permisos si es necesario:

```bash
PROJECT_NUMBER=$(gcloud projects describe YOUR_PROJECT_ID --format="value(projectNumber)")
gcloud secrets add-iam-policy-binding SECRET_NAME \
  --member="serviceAccount:$PROJECT_NUMBER-compute@developer.gserviceaccount.com" \
  --role="roles/secretmanager.secretAccessor"
```

## Seguridad

### Mejores prácticas

1. **Autenticación**: Mantén siempre habilitada la autenticación básica
2. **HTTPS**: Cloud Run proporciona HTTPS automáticamente
3. **Secretos**: Nunca commites secretos en el repositorio
4. **Firewall**: Considera restringir el acceso con Cloud Armor
5. **Actualizaciones**: Mantén n8n actualizado regularmente

### Restringir acceso por IP (Cloud Armor)

```bash
# Crear política de seguridad
gcloud compute security-policies create n8n-policy

# Agregar regla para permitir solo IPs específicas
gcloud compute security-policies rules create 1000 \
  --security-policy=n8n-policy \
  --expression="inIpRange(origin.ip, '203.0.113.0/24')" \
  --action=allow
```

## Recursos Adicionales

- [Documentación de n8n](https://docs.n8n.io/)
- [Cloud Run Documentation](https://cloud.google.com/run/docs)
- [Cloud SQL Documentation](https://cloud.google.com/sql/docs)
- [Secret Manager Documentation](https://cloud.google.com/secret-manager/docs)

## Soporte

Para problemas o preguntas:
- Issues de n8n: https://github.com/n8n-io/n8n/issues
- Documentación de GCP: https://cloud.google.com/docs
