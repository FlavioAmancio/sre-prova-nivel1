#!/bin/bash
set -e

APP_NAME="minha-app"
PREVIOUS_IMAGE="sre-app:previous"
PORT=8080

echo "=== Iniciando Rollback ==="

echo "1. Parando container atual (se existir)..."
docker stop $APP_NAME 2>/dev/null || true
docker rm $APP_NAME 2>/dev/null || true

echo "2. Liberando porta $PORT (se necessário)..."
docker ps --filter "publish=$PORT" -q | xargs -r docker stop
docker ps -a --filter "publish=$PORT" -q | xargs -r docker rm

echo "3. Verificando versão anterior..."
if ! docker image inspect $PREVIOUS_IMAGE > /dev/null 2>&1; then
    echo "❌ Nenhuma versão anterior encontrada ($PREVIOUS_IMAGE)"
    exit 1
fi

echo "4. Restaurando versão anterior..."
docker run -d --name $APP_NAME -p $PORT:$PORT $PREVIOUS_IMAGE

echo "5. Aguardando aplicação iniciar..."
sleep 5

echo "6. Testando aplicação..."
if curl -sf http://localhost:$PORT/health > /dev/null; then
    echo "✅ Rollback concluído com sucesso!"
else
    echo "❌ Rollback falhou!"
    exit 1
fi
