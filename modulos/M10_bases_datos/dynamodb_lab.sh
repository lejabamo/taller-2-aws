#!/usr/bin/env bash
# Taller 2 AWS — Módulo 10 (Laboratorio 10B: Amazon DynamoDB On-Demand)
# Script reproducible e idempotente (PON-15): no destruye datos preexistentes.
# Nota de procedencia: los 4 ítems de este laboratorio son valores meteorológicos demostrativos
# para validar operaciones NoSQL (PutItem, GetItem, UpdateItem, Query y escritura condicional).
set -euo pipefail

TABLE="taller2-clima-observaciones"
REGION="us-east-2"

echo "=== 1. Verificar o crear tabla DynamoDB ($TABLE) ==="
if ! aws dynamodb describe-table --table-name "$TABLE" --region "$REGION" >/dev/null 2>&1; then
  aws dynamodb create-table \
    --table-name "$TABLE" \
    --attribute-definitions AttributeName=PK,AttributeType=S AttributeName=SK,AttributeType=S \
    --key-schema AttributeName=PK,KeyType=HASH AttributeName=SK,KeyType=RANGE \
    --billing-mode PAY_PER_REQUEST \
    --tags Key=Project,Value=Taller2-AWS Key=Name,Value="$TABLE" \
    --region "$REGION" >/dev/null
  aws dynamodb wait table-exists --table-name "$TABLE" --region "$REGION"
fi

put_if_absent() {
  local item_json="$1"
  aws dynamodb put-item --table-name "$TABLE" --region "$REGION" \
    --condition-expression "attribute_not_exists(PK) AND attribute_not_exists(SK)" \
    --item "$item_json" >/dev/null 2>&1 || true
}

echo "=== 2. Inserción idempotente de los 4 ítems demostrativos ==="
put_if_absent '{"PK":{"S":"CIUDAD#POPAYAN"},"SK":{"S":"FECHA#2026-12-23"},"temperatura_c":{"N":"21.4"},"humedad_pct":{"N":"68"},"precipitacion_mm":{"N":"1.2"},"velocidad_viento":{"N":"6.0"},"condicion":{"S":"Parcialmente nublado"},"fuente":{"S":"demostrativo-taller2"},"fecha_actualizacion":{"S":"2026-12-23T22:50:00Z"}}'
put_if_absent '{"PK":{"S":"CIUDAD#POPAYAN"},"SK":{"S":"FECHA#2026-12-24"},"temperatura_c":{"N":"22.1"},"humedad_pct":{"N":"64"},"precipitacion_mm":{"N":"0.9"},"velocidad_viento":{"N":"5.4"},"condicion":{"S":"Despejado"},"fuente":{"S":"demostrativo-taller2"},"fecha_actualizacion":{"S":"2026-12-23T22:50:00Z"}}'
put_if_absent '{"PK":{"S":"CIUDAD#POPAYAN"},"SK":{"S":"FECHA#2026-12-25"},"temperatura_c":{"N":"20.8"},"humedad_pct":{"N":"74"},"precipitacion_mm":{"N":"17.5"},"velocidad_viento":{"N":"4.8"},"condicion":{"S":"Lluvia ligera"},"fuente":{"S":"demostrativo-taller2"},"fecha_actualizacion":{"S":"2026-12-23T22:50:00Z"}}'
put_if_absent '{"PK":{"S":"CIUDAD#CALI"},"SK":{"S":"FECHA#2026-12-23"},"temperatura_c":{"N":"29.2"},"humedad_pct":{"N":"52"},"precipitacion_mm":{"N":"0.9"},"velocidad_viento":{"N":"2.9"},"condicion":{"S":"Soleado"},"fuente":{"S":"demostrativo-taller2"},"fecha_actualizacion":{"S":"2026-12-23T22:50:00Z"}}'

echo "=== 3. GetItem (CIUDAD#POPAYAN / FECHA#2026-12-23) ==="
GET_OUT=$(aws dynamodb get-item --table-name "$TABLE" --region "$REGION" \
  --key '{"PK":{"S":"CIUDAD#POPAYAN"},"SK":{"S":"FECHA#2026-12-23"}}' \
  --query 'Item.PK.S' --output text)
[[ "$GET_OUT" == "CIUDAD#POPAYAN" ]] || { echo "FAIL: GetItem"; exit 1; }

echo "=== 4. UpdateItem (actualización controlada de temperatura y condición) ==="
UPD_TEMP=$(aws dynamodb update-item --table-name "$TABLE" --region "$REGION" \
  --key '{"PK":{"S":"CIUDAD#POPAYAN"},"SK":{"S":"FECHA#2026-12-23"}}' \
  --update-expression "SET temperatura_c = :t, condicion = :c, fecha_actualizacion = :u" \
  --expression-attribute-values '{":t":{"N":"22.6"},":c":{"S":"Soleado actualizado"},":u":{"S":"2026-12-23T22:52:00Z"}}' \
  --return-values UPDATED_NEW --query 'Attributes.temperatura_c.N' --output text)
[[ "$UPD_TEMP" == "22.6" ]] || { echo "FAIL: UpdateItem"; exit 1; }

echo "=== 5. Query Popayán por rango de fechas (sin Scan; esperado Count=3) ==="
POP_COUNT=$(aws dynamodb query --table-name "$TABLE" --region "$REGION" \
  --key-condition-expression "PK = :pk AND SK BETWEEN :d1 AND :d2" \
  --expression-attribute-values '{":pk":{"S":"CIUDAD#POPAYAN"},":d1":{"S":"FECHA#2026-12-23"},":d2":{"S":"FECHA#2026-12-26"}}' \
  --query 'Count' --output text)
[[ "$POP_COUNT" == "3" ]] || { echo "FAIL: Popayan Query Count=$POP_COUNT"; exit 1; }

echo "=== 6. Query Cali (persistencia; esperado Count=1) ==="
CALI_COUNT=$(aws dynamodb query --table-name "$TABLE" --region "$REGION" \
  --key-condition-expression "PK = :pk" \
  --expression-attribute-values '{":pk":{"S":"CIUDAD#CALI"}}' \
  --query 'Count' --output text)
[[ "$CALI_COUNT" == "1" ]] || { echo "FAIL: Cali Query Count=$CALI_COUNT"; exit 1; }

echo "=== 7. Escritura condicional duplicada (esperado ConditionalCheckFailedException) ==="
DUP_ERR=$(aws dynamodb put-item --table-name "$TABLE" --region "$REGION" \
  --condition-expression "attribute_not_exists(PK) AND attribute_not_exists(SK)" \
  --item '{"PK":{"S":"CIUDAD#POPAYAN"},"SK":{"S":"FECHA#2026-12-23"},"temperatura_c":{"N":"99.9"}}' 2>&1 || true)
echo "$DUP_ERR" | grep -q "ConditionalCheckFailedException" || { echo "FAIL: expected ConditionalCheckFailedException"; exit 1; }

echo "DYNAMODB_LAB_VERIFIED: Popayan=$POP_COUNT Cali=$CALI_COUNT Update=$UPD_TEMP DuplicateBlocked=OK"
