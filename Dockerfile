# https://hub.docker.com/_/node/tags
FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33
RUN apk --no-cache add git
# Node >=25 no longer bundles corepack: install it pinned from npm, then let it
# provision the pnpm version declared in package.json "packageManager".
# renovate: datasource=npm depName=corepack
ARG COREPACK_VERSION=0.37.0
RUN npm install -g --no-fund --no-audit corepack@${COREPACK_VERSION} \
 && npm cache clean --force \
 && corepack enable pnpm

WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile
COPY . .

# Vite dev server reads PORT (vite.config.ts: `Number(process.env.PORT) || 8080`);
# single-source it through ARG → ENV → EXPOSE so the dev image stays tunable.
ARG APP_INTERNAL_PORT=8080
ENV PORT=${APP_INTERNAL_PORT}
EXPOSE ${APP_INTERNAL_PORT}

# Numeric form of the base image's `node` user (uid=1000 gid=1000) — hadolint
# DL3066: a name is only resolvable inside the image, a numeric id is not.
USER 1000:1000
CMD ["pnpm", "run", "dev"]