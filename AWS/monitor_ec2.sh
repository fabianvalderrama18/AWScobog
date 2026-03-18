#!/bin/bash

# Script para listar y monitorear instancias EC2 con alertas por SNS
# Muestra: Instance ID, Estado, Tipo de instancia, IP pública

SNS_TOPIC_ARN="arn:aws:sns:us-west-2:876019123156:ec2-alerts"
PREVIOUS_FILE="/Users/alvaro.valderrama/Documents/AWS/previous_ec2_state.txt"

echo "=== Monitor de Instancias EC2 con Alertas SNS ==="
echo "Presiona Ctrl+C para detener el monitoreo"
echo "Tópico SNS: $SNS_TOPIC_ARN"
echo ""

# Función para obtener estado actual
get_instances_data() {
    aws ec2 describe-instances \
        --query 'Reservations[*].Instances[*].[InstanceId, State.Name, InstanceType, PublicIpAddress]' \
        --output text | sort
}

# Función para enviar alerta por SNS
send_alert() {
    local message="$1"
    aws sns publish \
        --topic-arn "$SNS_TOPIC_ARN" \
        --subject "Alerta: Cambios en Instancias EC2" \
        --message "$message"
    echo "¡Alerta enviada por SNS!"
}

# Función para listar instancias
list_instances() {
    echo "Instancias EC2 - $(date)"
    echo "----------------------------------------"

    aws ec2 describe-instances \
        --query 'Reservations[*].Instances[*].[InstanceId, State.Name, InstanceType, PublicIpAddress]' \
        --output table

    echo ""
}

# Inicializar archivo de estado anterior si no existe
if [ ! -f "$PREVIOUS_FILE" ]; then
    get_instances_data > "$PREVIOUS_FILE"
    echo "Estado inicial guardado. Monitoreo iniciado."
fi

# Monitoreo continuo cada 30 segundos
while true; do
    list_instances

    # Obtener estado actual
    current_state=$(get_instances_data)

    # Comparar con estado anterior
    if ! diff -q "$PREVIOUS_FILE" <(echo "$current_state") > /dev/null; then
        echo "¡Cambio detectado en instancias EC2!"

        # Crear mensaje de alerta
        alert_message="Cambio detectado en instancias EC2 a las $(date)

ESTADO ANTERIOR:
$(cat "$PREVIOUS_FILE" | column -t)

ESTADO ACTUAL:
$(echo "$current_state" | column -t)

Revisa la consola de AWS para más detalles."

        # Enviar alerta por SNS
        send_alert "$alert_message"

        # Actualizar estado anterior
        echo "$current_state" > "$PREVIOUS_FILE"
    fi

    echo "Actualizando en 30 segundos... (Ctrl+C para salir)"
    sleep 30
    clear
done