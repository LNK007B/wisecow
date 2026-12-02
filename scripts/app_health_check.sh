#!/bin/bash

APP_URL="http://127.0.0.1:4499"

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$APP_URL")

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

if [ "$HTTP_CODE" = "200" ]; then
    STATUS="UP"
    echo "[$TIMESTAMP] Wisecow is UP (HTTP Status: $HTTP_CODE)"
else
    STATUS="DOWN"
    echo "[$TIMESTAMP] Wisecow is DOWN (HTTP Status: $HTTP_CODE)"
fi

echo "[$TIMESTAMP] Wisecow is $STATUS (HTTP Status: $HTTP_CODE)" >> app_health.log
