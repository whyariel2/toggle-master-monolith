#!/bin/sh
set -eu

# O que este script faz:
# 1. Valida de variável de ambiente com o nome da secret existe
# 2. Executa o comando de inicialização do banco de dados.
# 3. Inicia o servidor Gunicorn.

if [ -z "$DB_SECRET_NAME" ] || [ -z "$AWS_REGION" ] || [ -z "$DB_NAME"]; then
  printf "[ERROR] As variáveis de ambiente (DB_SECRET_NAME, AWS_REGION, DB_NAME) para configuração do banco de dados deve ser definida." >&2
  exit 1
fi

# Executa o comando de inicialização/migração do banco de dados (se existir)
if command -v flask >/dev/null 2>&1; then
  echo "Executando a inicialização do banco de dados..."
  flask init-db
fi

# Inicia a aplicação principal (Gunicorn)
echo "Iniciando o servidor Gunicorn..."
exec gunicorn --bind 0.0.0.0:5000 app:app