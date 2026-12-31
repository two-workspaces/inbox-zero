# Only for its node binary, see below.
FROM node:24.24.0-alpine3.24 AS node

# Inbox Zero, pinned to an upstream main-branch build (upstream tags images by commit SHA).
FROM ghcr.io/elie222/inbox-zero:0fabe52
# The image ships Node 24.21.0. Every Node 24 before 24.22.1 has a memory corruption in its
# Brotli decoder (CVE-2026-111497), and Inbox Zero decompresses answers from the custom MCP
# servers its users add. Same Alpine release, same Node major. Drop this step and the node
# stage above once the upstream image pinned here has 24.22.1 or later.
COPY --from=node /usr/local/bin/node /usr/local/bin/node
RUN node -e 'const [a, b, c] = process.versions.node.split(".").map(Number); \
		if (a !== 24 || b * 1e3 + c < 22001) throw new Error("Node " + process.version + " is not a fixed 24.x")'
ENV NODE_VERSION=24.24.0
COPY railway-entrypoint.sh /app/docker/scripts/railway-entrypoint.sh
RUN chmod +x /app/docker/scripts/railway-entrypoint.sh
# CMD, not ENTRYPOINT: the base image's docker-entrypoint.sh stays in front.
CMD ["/app/docker/scripts/railway-entrypoint.sh"]
