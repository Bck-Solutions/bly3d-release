# bly3d — immagine Linux x64 (ghcr.io/bck-solutions/bly3d).
# Base 24.04 = la build machine: i binari del pacchetto sono gli stessi del
# pacchetto npm (una sola pipeline, due formati). Il launcher dentro il
# container fa da supervisor (gateway+backend+engine+worker) come su npm.
FROM ubuntu:24.04
ARG BLY3D_TGZ=bly3d.tgz
ENV DEBIAN_FRONTEND=noninteractive

# Solo runtime: stack GL/EGL (mesa: llvmpipe senza GPU), OpenMP del kernel,
# gbm/drm del worker. NON servono: libva (ffmpeg senza vaapi), libglew
# (bundled in bin/), libcuda (dlopen: la inietta il nvidia-container-runtime
# sulle macchine GPU; senza GPU il worker parte lo stesso).
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl \
      libgl1 libegl1 libglx-mesa0 libgl1-mesa-dri libgbm1 libdrm2 libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# Node 22 LTS: lo richiede il backend (signaling/sito).
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# Contenuto = il tgz del pacchetto linux-x64 (docker-publish.sh lo passa qui).
COPY ${BLY3D_TGZ} /tmp/bly3d.tgz
RUN mkdir -p /opt/bly3d \
    && tar xzf /tmp/bly3d.tgz -C /opt/bly3d --strip-components=1 \
    && cd /opt/bly3d && npm install --omit=dev --no-audit --no-fund \
    && rm /tmp/bly3d.tgz

# Dentro il container il TLS lo fa il proxy esterno (Caddy del compose o
# nginx del portale): il gateway e' SOLO plain, esposto sulla rete docker.
# Il tap resta su loopback (worker e gateway nello stesso container).
ENV BLY3D_GW_TLS=0 \
    BLY3D_GW_PLAIN=0.0.0.0:4456 \
    BLY_STORAGE_PATH=/storage \
    NODE_ENV=production
VOLUME /storage
EXPOSE 4456
HEALTHCHECK --interval=30s --timeout=5s --start-period=25s \
  CMD curl -fsS http://127.0.0.1:4456/ >/dev/null || exit 1
CMD ["node", "/opt/bly3d/bin/bly3d.js"]
