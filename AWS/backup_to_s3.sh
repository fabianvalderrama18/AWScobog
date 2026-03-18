#!/bin/bash

# Script para backup automático a S3
# Uso: ./backup_to_s3.sh <directorio_origen> <nombre_bucket>

SOURCE_DIR="$1"
BUCKET_NAME="$2"

if [ -z "$SOURCE_DIR" ] || [ -z "$BUCKET_NAME" ]; then
    echo "Uso: $0 <directorio_origen> <nombre_bucket>"
    echo "Ejemplo: $0 /Users/alvaro.valderrama/Documents/AWS s3backup-lab-aws-av-2026"
    exit 1
fi

# Verificar que el directorio existe
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: El directorio $SOURCE_DIR no existe"
    exit 1
fi

DATE=$(date +%Y-%m-%d)
DESTINATION="s3://$BUCKET_NAME/backup-$DATE/"

echo "Iniciando backup de $SOURCE_DIR a $DESTINATION"

# Escanear y subir archivos
aws s3 sync "$SOURCE_DIR" "$DESTINATION"

if [ $? -eq 0 ]; then
    echo "Backup completado exitosamente en $DESTINATION"
else
    echo "Error en el backup"
    exit 1
fi