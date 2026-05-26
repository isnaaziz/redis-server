#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STACK_DIR="${STACK_DIR:-${SCRIPT_DIR}/redis-single}"
COMPOSE_FILE="${STACK_DIR}/docker-compose.yml"
ENV_FILE="${STACK_DIR}/.env"

DEFAULT_REDIS_PASSWORD="mysecretpassword"
DEFAULT_REDIS_PORT="6379"
DEFAULT_REDIS_IMAGE="redis:7-alpine"
DEFAULT_REDIS_CONTAINER_NAME="redis"
DEFAULT_REDIS_APPENDONLY="yes"
DEFAULT_REDIS_DATA_VOLUME="redis_data"

require_command() {
  local command_name="$1"

  if ! command -v "${command_name}" >/dev/null 2>&1; then
    echo "Error: '${command_name}' tidak ditemukan." >&2
    exit 1
  fi
}

require_docker_compose() {
  if ! docker compose version >/dev/null 2>&1; then
    echo "Error: Docker Compose plugin tidak tersedia. Pastikan 'docker compose' bisa dijalankan." >&2
    exit 1
  fi
}

write_env_file() {
  if [[ -f "${ENV_FILE}" ]]; then
    echo "Menggunakan konfigurasi yang sudah ada di ${ENV_FILE}"
    return
  fi

  cat > "${ENV_FILE}" <<EOF
REDIS_PASSWORD=${REDIS_PASSWORD:-$DEFAULT_REDIS_PASSWORD}
REDIS_PORT=${REDIS_PORT:-$DEFAULT_REDIS_PORT}
REDIS_IMAGE=${REDIS_IMAGE:-$DEFAULT_REDIS_IMAGE}
REDIS_CONTAINER_NAME=${REDIS_CONTAINER_NAME:-$DEFAULT_REDIS_CONTAINER_NAME}
REDIS_APPENDONLY=${REDIS_APPENDONLY:-$DEFAULT_REDIS_APPENDONLY}
REDIS_DATA_VOLUME=${REDIS_DATA_VOLUME:-$DEFAULT_REDIS_DATA_VOLUME}
EOF
}

write_compose_file() {
  cat > "${COMPOSE_FILE}" <<'EOF'
services:
  redis:
    image: ${REDIS_IMAGE}
    container_name: ${REDIS_CONTAINER_NAME}
    restart: unless-stopped
    command:
      - redis-server
      - --appendonly
      - ${REDIS_APPENDONLY}
      - --requirepass
      - ${REDIS_PASSWORD}
    ports:
      - "${REDIS_PORT}:6379"
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD-SHELL", "redis-cli -a \"$REDIS_PASSWORD\" ping | grep PONG"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  redis_data:
    name: ${REDIS_DATA_VOLUME}
EOF
}

main() {
  require_command docker
  require_docker_compose

  mkdir -p "${STACK_DIR}"

  write_env_file
  write_compose_file

  docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" up -d

  echo ""
  echo "Redis berhasil dijalankan"
  echo ""
  echo "Directory : ${STACK_DIR}"
  echo "Compose   : ${COMPOSE_FILE}"
  echo "Env file  : ${ENV_FILE}"
  echo ""
  echo "Untuk test:"
  echo "docker exec -it \$(grep '^REDIS_CONTAINER_NAME=' \"${ENV_FILE}\" | cut -d= -f2) redis-cli"
  echo "AUTH \$(grep '^REDIS_PASSWORD=' \"${ENV_FILE}\" | cut -d= -f2)"
  echo "PING"
}

main "$@"
