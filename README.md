# Prismarr Media Stack for Ubuntu VM

This stack brings together:

- Prismarr
- Jellyfin
- Jellyseerr
- Prowlarr
- Sonarr
- Radarr
- qBittorrent

This variant is meant for a dedicated Ubuntu VM on Proxmox VE. `Gluetun` is intentionally not included, and `qBittorrent` runs as a normal service on the internal Docker bridge.

The main host paths inside the VM are:

- app configs: `/srv/appdata`
- downloads: `/srv/downloads`
- media: `/srv/media/movies` and `/srv/media/tv`

Prismarr itself stays on a Docker-managed volume because the upstream project warns that bind mounts can fail if the host directory is not writable by its internal `www-data` user.

## Recommended VM settings

For a stable everyday setup, I recommend:

- Guest OS: Ubuntu 24.04 LTS
- CPU type: `host`
- vCPU: `4` minimum, `6` recommended if Jellyfin will transcode or the library is large
- RAM: `6 GB` minimum, `8 GB` recommended
- System disk: `32 GB` minimum on SSD, `64 GB` preferred
- Additional storage: separate virtual disk or network mount for `/srv/downloads` and `/srv/media`
- SCSI controller: `VirtIO SCSI single`
- Disk bus: `VirtIO SCSI`
- Network card: `VirtIO`
- QEMU Guest Agent: enabled
- Machine type: `q35` if you might want GPU passthrough later

If you are not doing hardware transcoding yet, you do not need GPU passthrough on day one.

## Repo layout

- `docker-compose.yml`
- `.env.example`
- `scripts/install-docker-ubuntu.sh`
- `scripts/prepare-vm.sh`

## Step by step

1. Connect to the Ubuntu VM and update the base system.

```bash
sudo apt update && sudo apt upgrade -y
sudo reboot
```

2. Install Git so the VM can clone the repository.

```bash
sudo apt install -y git
```

3. Clone the repository onto the VM.

```bash
cd /opt
sudo git clone https://github.com/Taminum/prismarr-pve-lxc-stack.git prismarr-stack
sudo chown -R "$USER:$USER" /opt/prismarr-stack
cd /opt/prismarr-stack
```

4. Install Docker Engine and the Compose plugin from Docker's official Ubuntu repository.

This repository includes a helper script based on the official Docker instructions:

```bash
sudo bash scripts/install-docker-ubuntu.sh
```

After this, log out and back in so your user gets the `docker` group.

5. Create your local environment file.

```bash
cp .env.example .env
```

Recommended default values:

- `APPDATA_ROOT=/srv/appdata`
- `DOWNLOADS_PATH=/srv/downloads`
- `MOVIES_PATH=/srv/media/movies`
- `TV_PATH=/srv/media/tv`
- `PUID=1000`
- `PGID=1000`
- `TZ=Europe/Moscow` or your actual timezone

6. Prepare the directories on disk.

```bash
sudo bash scripts/prepare-vm.sh
```

If `/srv/media/movies` and `/srv/media/tv` already contain files from another server or NAS, make sure the same UID/GID from `.env` can write there.

7. Start the stack.

```bash
docker compose pull
docker compose up -d
```

8. Open the apps in a browser.

- Prismarr: `http://VM_IP:7070`
- Jellyfin: `http://VM_IP:8096`
- Jellyseerr: `http://VM_IP:5055`
- Radarr: `http://VM_IP:7878`
- Sonarr: `http://VM_IP:8989`
- Prowlarr: `http://VM_IP:9696`
- qBittorrent: `http://VM_IP:8080`

## Internal URLs

Use these container-to-container URLs in setup screens:

- qBittorrent: `http://qbittorrent:8080`
- Prowlarr: `http://prowlarr:9696`
- Sonarr: `http://sonarr:8989`
- Radarr: `http://radarr:7878`
- Jellyfin: `http://jellyfin:8096`
- Jellyseerr: `http://jellyseerr:5055`
- Prismarr: `http://prismarr:7070`

## Recommended wiring

Set up the stack in this order:

1. Jellyfin: add `/media/movies` and `/media/tv` as libraries.
2. qBittorrent: use `/data/downloads` as the download root.
3. Prowlarr: add your indexers first.
4. Sonarr and Radarr:
   - add qBittorrent as the download client at `http://qbittorrent:8080`
   - use `/data/tv` and `/data/movies` as root folders
   - sync indexers from Prowlarr
5. Jellyseerr:
   - media server: `http://jellyfin:8096`
   - Radarr: `http://radarr:7878`
   - Sonarr: `http://sonarr:8989`
6. Prismarr:
   - qBittorrent: `http://qbittorrent:8080`
   - Prowlarr: `http://prowlarr:9696`
   - Sonarr: `http://sonarr:8989`
   - Radarr: `http://radarr:7878`
   - Jellyseerr: `http://jellyseerr:5055`

## Upgrades

```bash
cd /opt/prismarr-stack
git pull
docker compose pull
docker compose up -d
```

## Notes

- For clean imports, keep the same logical paths across services: `/data/downloads`, `/data/movies`, `/data/tv`.
- Prismarr uses a Docker volume on purpose because the upstream project warns about bind-mount permission issues for its SQLite data.
- If you later put the stack behind Nginx Proxy Manager, Traefik, Caddy or Cloudflare Tunnel, adjust `TRUSTED_PROXIES` in `.env`.
- If you later want Jellyfin hardware transcoding, add GPU passthrough to the VM first and only then update the Jellyfin service.
