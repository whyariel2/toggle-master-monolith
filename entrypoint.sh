#!/usr/bin/env bash
set -eu

# O que este script faz:
# 1. Valida de variável de ambiente existe.
# 2. Valida qual ambiente e se variáveeis de ambiente para config do db existem.
# 3. Executa o comando de inicialização do banco de dados.
# 4. Inicia o servidor Gunicorn.

if [[ -z "$APP_ENV" ]]; then
  echo "[ERROR] A variável de ambiente deve ser definida."
fi

# Valida variáveis de ambiente local e conexão com db
if [[ "$APP_ENV" == "local" ]]; then
  # Verifique se as variáveis de ambiente do banco de dados estão definidas
  if [ -z "$DB_HOST" ] || [ -z "$DB_PORT" ] || [ -z "$DB_NAME" ]; then
    echo "[ERROR] As variáveis de ambiente do banco de dados (DB_HOST, DB_PORT, DB_NAME) devem ser definidas."
    exit 1
  fi

  echo "Aguardando o banco de dados em ${DB_HOST}:${DB_PORT}..."

  # Loop para aguardar o banco de dados ficar disponível
  # Para PostgreSQL, usamos o `pg_isready` (instale postgresql-client na imagem)
  # Usamos `until` em vez de `while ! ...` para maior portabilidade entre /bin/sh implementations
  until pg_isready -h "$DB_HOST" -p "$DB_PORT" -q -U "${DB_USER:-}" >/dev/null 2>&1; do
    echo "Banco de dados indisponível - aguardando..."
    sleep 1
  done

  echo "Banco de dados disponível!"
fi

# Valida variáveis de ambiente aws
if [[ "$APP_ENV" != "local" && ( -z "$DB_SECRET_NAME:-" || -z "$AWS_REGION:-" || -z "$DB_NAME:-" ) ]]; then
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