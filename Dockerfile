# ============================================================
# Openinary Railway Template - Dockerfile
# Uses the official openinary/openinary full-stack image:
#   - Nginx (reverse proxy on port 3000)
#   - Openinary API (Node.js + FFmpeg, port 3002 internal)
#   - Openinary Web UI (Next.js, port 3001 internal)
#   - SQLite database at /app/data (mount a Railway volume here)
#
# NOTE: the version is pinned directly in FROM on purpose. Do NOT turn it
# into an ARG named like a Railway variable (e.g. IMAGE_TAG): Railway passes
# service variables as build args, so a stale IMAGE_TAG=latest variable
# would silently build a different image.
# Releases: https://github.com/openinary/openinary/releases
# ============================================================
FROM openinary/openinary:v0.10.0

ENV IMAGE_TAG=v0.10.0

# Entrypoint wrapper: resolves/persists BETTER_AUTH_SECRET, sets
# BETTER_AUTH_URL from Railway's domain, then execs the original CMD.
COPY startup.sh /usr/local/bin/railway-startup.sh
RUN chmod +x /usr/local/bin/railway-startup.sh

ENTRYPOINT ["/usr/local/bin/railway-startup.sh"]
# Same command as the base image's CMD.
CMD ["/bin/sh", "-c", ". /app/scripts/init-env-wrapper.sh && cd /app && node scripts/secure-db.js && exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf"]

# Nginx listens on 3000; Railway must route public traffic here.
EXPOSE 3000
