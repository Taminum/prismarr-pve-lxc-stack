#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${REPO_DIR}/.env"

if [[ ! -f "${ENV_FILE}" ]]; then
  cp "${REPO_DIR}/.env.example" "${ENV_FILE}"
  echo "Created ${ENV_FILE}. Review it before starting the stack."
fi

set -a
source "${ENV_FILE}"
set +a

mkdir -p \
  "${APPDATA_ROOT}/qbittorrent" \
  "${APPDATA_ROOT}/prowlarr" \
  "${APPDATA_ROOT}/sonarr" \
  "${APPDATA_ROOT}/radarr" \
  "${APPDATA_ROOT}/jellyfin/config" \
  "${APPDATA_ROOT}/jellyfin/cache" \
  "${APPDATA_ROOT}/jellyseerr" \
  "${DOWNLOADS_PATH}" \
  "${MOVIES_PATH}" \
  "${TV_PATH}"

chown -R "${PUID}:${PGID}" "${APPDATA_ROOT}" "${DOWNLOADS_PATH}"

echo "Created appdata and downloads directories."
echo "If ${MOVIES_PATH} or ${TV_PATH} already contain files from another host, ensure UID ${PUID} and GID ${PGID} can write there before using Sonarr/Radarr."
