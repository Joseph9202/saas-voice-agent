#!/bin/bash

# Script para desarrollo local con Docker Compose

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== n8n Desarrollo Local ===${NC}\n"

# Verificar que Docker esté instalado
if ! command -v docker &> /dev/null; then
    echo "Error: Docker no está instalado"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "Error: Docker Compose no está instalado"
    exit 1
fi

# Crear .env si no existe
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creando .env desde .env.example...${NC}"
    cp .env.example .env
    echo -e "${YELLOW}Por favor edita .env con tus configuraciones${NC}"
fi

# Iniciar servicios
echo -e "${GREEN}Iniciando n8n en modo desarrollo...${NC}\n"
docker-compose up -d

echo -e "\n${GREEN}✓ n8n iniciado!${NC}"
echo -e "\nAccede a n8n en: ${YELLOW}http://localhost:5678${NC}"
echo -e "\nComandos útiles:"
echo -e "  Ver logs:    ${YELLOW}docker-compose logs -f${NC}"
echo -e "  Detener:     ${YELLOW}docker-compose down${NC}"
echo -e "  Reiniciar:   ${YELLOW}docker-compose restart${NC}"
