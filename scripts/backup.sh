#!/bin/bash

# Script para crear backup de los workflows de n8n
# Nota: Este script es útil si montas un volumen persistente

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

BACKUP_DIR="./backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/n8n_backup_$TIMESTAMP.tar.gz"

echo -e "${GREEN}=== Backup de n8n ===${NC}\n"

# Crear directorio de backups
mkdir -p $BACKUP_DIR

# Verificar si hay contenedor local corriendo
if docker-compose ps | grep -q "n8n"; then
    echo -e "${GREEN}Creando backup desde contenedor local...${NC}"

    # Crear backup desde el volumen
    docker run --rm \
        --volumes-from $(docker-compose ps -q n8n) \
        -v $(pwd)/$BACKUP_DIR:/backup \
        alpine \
        tar czf /backup/n8n_backup_$TIMESTAMP.tar.gz -C /home/node/.n8n .

    echo -e "\n${GREEN}✓ Backup creado: $BACKUP_FILE${NC}"
    echo -e "Tamaño: $(du -h $BACKUP_FILE | cut -f1)"
else
    echo -e "${YELLOW}No hay contenedor local corriendo.${NC}"
    echo -e "Para Cloud Run, considera usar Cloud Storage para persistencia."
fi
