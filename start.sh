#!/bin/bash

# Script de inicialização para God Level Analytics

echo "🚀 Iniciando God Level Analytics..."

# Verificar se Docker está rodando
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker não está rodando. Por favor, inicie o Docker."
    exit 1
fi

# 1. Subir banco de dados
echo "📦 Subindo banco de dados PostgreSQL..."
docker compose down -v 2>/dev/null || true
docker compose up -d postgres

# Aguardar banco estar pronto
echo "⏳ Aguardando banco de dados estar pronto..."
sleep 10

# 2. Gerar dados
echo "📊 Gerando dados..."
docker compose build --no-cache data-generator 2>/dev/null || true
docker compose run --rm data-generator

# 3. Verificar dados
echo "✅ Verificando dados gerados..."
COUNT=$(docker compose exec -T postgres psql -U challenge challenge_db -t -c 'SELECT COUNT(*) FROM sales;' | xargs)
echo "📈 $COUNT vendas geradas"

# 4. Subir API e front-end
echo "🌐 Subindo API e front-end..."
if ! docker compose up -d --build backend frontend; then
    echo "❌ Falha ao subir API ou front-end. Veja: docker compose logs"
    exit 1
fi

echo ""
echo "✅ Setup completo!"
echo "Frontend: http://localhost:3000"
echo "API:      http://localhost:8000"
echo "API Docs: http://localhost:8000/docs"
