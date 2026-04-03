FROM persesdev/perses:v0.53.1

# Persisted data + plugins must be writable by the perses user (65532).
COPY --chown=65532:65532 ./seed/local_db/ /var/lib/perses/local_db/
COPY --chown=65532:65532 ./plugins-archive/ /var/lib/perses/plugins-archive/
COPY --chown=65532:65532 ./config.yaml /etc/perses/config.yaml

