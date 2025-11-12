# n8n SaaS Voice Agent - Google Cloud Platform Deployment

[![Deploy to Cloud Run](https://deploy.cloud.run/button.svg)](https://deploy.cloud.run)

Este repositorio contiene la configuración completa para deployar n8n (una herramienta de automatización de workflows) en Google Cloud Platform usando Cloud Run.

## ¿Qué es n8n?

n8n es una herramienta de automatización de workflows de código abierto y extensible. Permite conectar aplicaciones y servicios para automatizar tareas y procesos de negocio.

## Características

- ✅ Deployment completo en GCP Cloud Run
- ✅ HTTPS automático
- ✅ Autenticación básica configurada
- ✅ Gestión segura de secretos con Secret Manager
- ✅ Auto-scaling configurado (1-10 instancias)
- ✅ Health checks y monitoring
- ✅ Scripts automatizados de deployment
- ✅ Soporte para desarrollo local con Docker Compose
- ✅ CI/CD con Cloud Build

## Inicio Rápido

### Requisitos

- Cuenta de Google Cloud Platform
- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install) instalado
- [Docker](https://docs.docker.com/get-docker/) (para desarrollo local)

### Deployment en GCP

1. **Clonar el repositorio**
   ```bash
   git clone <tu-repositorio>
   cd saas-voice-agent
   ```

2. **Configurar GCP**
   ```bash
   ./scripts/setup-gcp.sh
   ```

3. **Deployar a Cloud Run**
   ```bash
   ./scripts/deploy.sh
   ```

¡Listo! Tu instancia de n8n estará disponible en una URL de Cloud Run.

### Desarrollo Local

```bash
# Iniciar n8n localmente
./scripts/local-dev.sh

# Acceder a http://localhost:5678
```

## Estructura del Proyecto

```
.
├── Dockerfile              # Configuración de contenedor para n8n
├── docker-compose.yml      # Configuración para desarrollo local
├── cloudbuild.yaml         # CI/CD con Cloud Build
├── cloudrun.yaml           # Configuración de Cloud Run
├── .env.example            # Variables de entorno de ejemplo
├── scripts/
│   ├── setup-gcp.sh       # Script de configuración inicial de GCP
│   ├── deploy.sh          # Script de deployment
│   ├── local-dev.sh       # Script para desarrollo local
│   ├── logs.sh            # Ver logs de producción
│   └── backup.sh          # Crear backups
├── DEPLOYMENT.md          # Documentación completa de deployment
└── README.md              # Este archivo
```

## Documentación

Para instrucciones detalladas de deployment, configuración y mantenimiento, consulta:

📖 [Guía Completa de Deployment](DEPLOYMENT.md)

La guía incluye:
- Configuración inicial paso a paso
- Múltiples opciones de deployment
- Configuración de base de datos (Cloud SQL)
- Configuración de dominio personalizado
- Troubleshooting
- Mejores prácticas de seguridad

## Scripts Disponibles

| Script | Descripción |
|--------|-------------|
| `./scripts/setup-gcp.sh` | Configuración inicial de GCP (ejecutar una vez) |
| `./scripts/deploy.sh` | Deployar a Cloud Run |
| `./scripts/local-dev.sh` | Iniciar n8n en desarrollo local |
| `./scripts/logs.sh` | Ver logs de producción en tiempo real |
| `./scripts/backup.sh` | Crear backup de workflows |

## Comandos Útiles

### GCP Cloud Run

```bash
# Ver logs
gcloud logging tail "resource.type=cloud_run_revision"

# Describir servicio
gcloud run services describe n8n-service --region=us-central1

# Actualizar variables de entorno
gcloud run services update n8n-service --set-env-vars="KEY=value"

# Escalar servicio
gcloud run services update n8n-service --min-instances=2 --max-instances=20
```

### Docker Local

```bash
# Ver logs
docker-compose logs -f

# Reiniciar
docker-compose restart

# Detener
docker-compose down
```

## Costos Estimados

Para uso moderado:
- **Cloud Run**: ~$10-30/mes (1 instancia mínima, 1GB RAM)
- **Container Registry**: ~$0.10/GB/mes
- **Cloud SQL** (opcional): ~$10-50/mes

Los costos varían según el uso real. Cloud Run cobra por uso (pay-per-request).

## Seguridad

- 🔒 HTTPS habilitado por defecto
- 🔑 Autenticación básica configurada
- 🔐 Secretos gestionados con Secret Manager
- 🛡️ Variables de entorno nunca en el repositorio
- ✅ Encryption key generada automáticamente

## Configuración Opcional

### Base de Datos Persistente (Cloud SQL)

Por defecto, n8n usa almacenamiento local. Para producción, se recomienda Cloud SQL PostgreSQL. Ver [DEPLOYMENT.md](DEPLOYMENT.md#configuración-de-base-de-datos-opcional) para instrucciones.

### Dominio Personalizado

Configura tu propio dominio en lugar de usar la URL de Cloud Run. Ver [DEPLOYMENT.md](DEPLOYMENT.md#configuración-de-dominio-personalizado) para instrucciones.

## Troubleshooting

### El servicio no inicia

```bash
# Ver logs
./scripts/logs.sh

# Verificar estado del servicio
gcloud run services describe n8n-service --region=us-central1
```

### Problemas con permisos

```bash
# Verificar que las APIs estén habilitadas
gcloud services list --enabled

# Habilitar APIs necesarias
gcloud services enable run.googleapis.com cloudbuild.googleapis.com
```

Para más troubleshooting, consulta [DEPLOYMENT.md](DEPLOYMENT.md#troubleshooting).

## Arquitectura

```
┌─────────────────┐
│   User Browser  │
└────────┬────────┘
         │ HTTPS
         ▼
┌─────────────────┐
│   Cloud Run     │
│   (n8n:8080)    │
│   Auto-scaling  │
│   1-10 instances│
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Secret Manager  │
│ - Auth creds    │
│ - Encryption key│
└─────────────────┘
         │
         ▼
┌─────────────────┐
│ Cloud SQL       │
│ (PostgreSQL)    │
│ [Opcional]      │
└─────────────────┘
```

## Contribuir

Las contribuciones son bienvenidas. Por favor:

1. Fork el repositorio
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Recursos

- [Documentación de n8n](https://docs.n8n.io/)
- [n8n Community](https://community.n8n.io/)
- [Google Cloud Run Docs](https://cloud.google.com/run/docs)
- [Google Cloud SQL Docs](https://cloud.google.com/sql/docs)

## Licencia

Este proyecto está bajo la licencia MIT. n8n está bajo [Apache 2.0 con Commons Clause](https://github.com/n8n-io/n8n/blob/master/LICENSE.md).

## Soporte

Para problemas o preguntas:
- 📖 Revisa [DEPLOYMENT.md](DEPLOYMENT.md)
- 🐛 Abre un issue en este repositorio
- 💬 Únete a la [comunidad de n8n](https://community.n8n.io/)

---

**Nota**: Este es un proyecto de deployment. Para issues relacionados con n8n en sí, visita el [repositorio oficial de n8n](https://github.com/n8n-io/n8n).