# Unturned dedicated server. The image only contains SteamCMD; the free server (Steam app 1110390)
# is installed/updated into /data at container start, so no game content is redistributed.
FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Unturned dedicated server (SteamCMD)" \
      org.opencontainers.image.source="https://github.com/danpowell88/unturned-server"
RUN dpkg --add-architecture i386 && apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl lib32gcc-s1 lib32stdc++6 libc6-i386 \
      libgcc-s1 libstdc++6 zlib1g && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /opt/steamcmd && curl -fsSL https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz | tar -xz -C /opt/steamcmd
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=27015 \
    SERVER_ID=server \
    NAME="Unturned Server" \
    MAP=PEI \
    MAXPLAYERS=24 \
    PERSPECTIVE=Both \
    MODE=Normal \
    PVE=0 \
    WELCOME="" \
    GSLT="" \
    UPDATE=1 \
    VALIDATE=0 \
    EXTRA_ARGS="" \
    HOME=/data/home
VOLUME ["/data"]
WORKDIR /data
EXPOSE 27015/udp 27016/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
