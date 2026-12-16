# Stage 1: build the site.
FROM ghcr.io/gohugoio/hugo:v0.169.0 AS build
WORKDIR /project

ARG HUGO_BASEURL=https://speakingelevated.com/

# This image runs as user "hugo", which must own the files to write output
COPY --chown=hugo:hugo . .

# Fail loudly if the theme submodule wasn't checked out
RUN test -f themes/PaperMod/theme.toml

# Build, then drop the Apache and Netlify redirect files nginx won't use
RUN hugo --minify && rm -f public/.htaccess public/_redirects

# Stage 2: serve
FROM nginxinc/nginx-unprivileged:1.30.6-alpine-slim

# Patch OS packages the base image hasn't picked up yet. apk needs root...
USER root
RUN apk upgrade --no-cache
# Back to default user
USER 101

COPY --from=build /project/public /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Documentation only; it does not publish the port
EXPOSE 8080
