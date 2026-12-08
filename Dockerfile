# syntax=docker/dockerfile:1
FROM node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389 AS node

FROM php:8.6.0-cli-trixie@sha256:9bc69093cdff73d2dcf12bc34f4c308b8496a27dc3e6a4d0c332877289c6bf13

ADD --chmod=0755 --checksum=sha256:04f8b003da4e3a2459056591fbfebd02b4dc3e5adeb158616b90cf55a65113ec https://getcomposer.org/download/2.11.3/composer.phar /usr/local/bin/composer
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/ /usr/local/lib/node_modules/
COPY --from=node /usr/local/LICENSE /usr/local/share/licenses/node/LICENSE
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
WORKDIR /opt/playwright
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund \
    && ./node_modules/.bin/playwright-core install --with-deps chromium firefox webkit \
    && chmod -R a+rX /ms-playwright \
    && npm cache clean --force \
    && rm -rf /var/lib/apt/lists/*

COPY LICENSE THIRD_PARTY_NOTICES.md /usr/local/share/licenses/playwright-node-php/
ARG IMAGE_VERSION=development
ARG SOURCE_REVISION=unknown
LABEL org.opencontainers.image.title="playwright-node-php" \
      org.opencontainers.image.description="Playwright Docker images with Node.js and PHP CLI." \
      org.opencontainers.image.source="https://github.com/QuverLabs/playwright-node-php" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${IMAGE_VERSION}" \
      org.opencontainers.image.revision="${SOURCE_REVISION}"

WORKDIR /work
# Override the PHP image entrypoint so arbitrary commands behave consistently.
ENTRYPOINT []
CMD ["node", "--version"]
