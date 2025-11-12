.PHONY: help setup deploy local logs backup clean test

# Variables
PROJECT_ID ?= $(shell cat .env 2>/dev/null | grep GCP_PROJECT_ID | cut -d '=' -f2)
REGION ?= us-central1
SERVICE_NAME ?= n8n-service

help: ## Muestra esta ayuda
	@echo "Comandos disponibles:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

setup: ## Configura el proyecto de GCP
	@echo "Configurando GCP..."
	@./scripts/setup-gcp.sh

deploy: ## Deploya a Cloud Run
	@echo "Desplegando a Cloud Run..."
	@./scripts/deploy.sh

build: ## Construye la imagen Docker localmente
	@echo "Construyendo imagen Docker..."
	@docker build -t n8n:local .

local: ## Inicia n8n en desarrollo local
	@echo "Iniciando n8n localmente..."
	@./scripts/local-dev.sh

stop: ## Detiene n8n local
	@echo "Deteniendo n8n..."
	@docker-compose down

logs: ## Muestra logs de producción
	@./scripts/logs.sh

logs-local: ## Muestra logs locales
	@docker-compose logs -f

backup: ## Crea backup de workflows
	@./scripts/backup.sh

shell: ## Abre shell en contenedor local
	@docker-compose exec n8n sh

clean: ## Limpia contenedores e imágenes locales
	@echo "Limpiando contenedores e imágenes..."
	@docker-compose down -v
	@docker rmi n8n:local 2>/dev/null || true

gcp-status: ## Muestra estado del servicio en GCP
	@echo "Estado del servicio en GCP:"
	@gcloud run services describe $(SERVICE_NAME) --region=$(REGION) --project=$(PROJECT_ID)

gcp-logs: ## Ver logs en GCP Console (abre navegador)
	@echo "Abriendo logs en GCP Console..."
	@gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=$(SERVICE_NAME)" --limit 50 --project=$(PROJECT_ID)

update-secrets: ## Actualiza secretos en Secret Manager
	@echo "Actualizando secretos..."
	@read -p "Nombre del secreto: " SECRET_NAME; \
	read -sp "Valor del secreto: " SECRET_VALUE; \
	echo; \
	echo -n "$$SECRET_VALUE" | gcloud secrets versions add $$SECRET_NAME --data-file=-

scale: ## Escala el servicio (usage: make scale MIN=2 MAX=20)
	@echo "Escalando servicio..."
	@gcloud run services update $(SERVICE_NAME) \
		--region=$(REGION) \
		--project=$(PROJECT_ID) \
		--min-instances=$(MIN) \
		--max-instances=$(MAX)

test-local: ## Prueba el health check local
	@echo "Probando health check local..."
	@curl -f http://localhost:5678/healthz && echo "\n✓ Health check OK" || echo "\n✗ Health check falló"

env-example: ## Crea archivo .env desde .env.example
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "✓ Archivo .env creado desde .env.example"; \
		echo "⚠️  Por favor edita .env con tus valores"; \
	else \
		echo "⚠️  .env ya existe"; \
	fi
