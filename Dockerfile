# syntax=docker/dockerfile:1.7
# Use multi-platform official Ruby and Node images. The upstream
# govuk-ruby-builder:4.0 registry tag currently provides arm64 only.
FROM node:22-bookworm AS node
FROM ruby:4.0-bookworm AS builder

ENV APP_HOME=/app BUNDLE_PATH=/usr/local/bundle GOVUK_APP_NAME=frontend GOVUK_APP_DOMAIN=www.gov.uhrblx.com GOVUK_WEBSITE_ROOT=https://www.gov.uhrblx.com GOVUK_ENVIRONMENT=production RAILS_ENV=production
RUN apt-get update && apt-get install -y --no-install-recommends build-essential git pkg-config libpq-dev default-libmysqlclient-dev libyaml-dev libffi-dev libvips-dev libxml2-dev libxslt1-dev ca-certificates && rm -rf /var/lib/apt/lists/*
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -sf /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && node --version && npm --version

WORKDIR /app
COPY Gemfile Gemfile.lock .ruby-version ./
RUN bundle install --jobs 4
COPY package.json yarn.lock ./
RUN npm install -g yarn@1.22.19 && yarn install --immutable
COPY . .
RUN SECRET_KEY_BASE_DUMMY=1 GOVUK_ENVIRONMENT=production bundle exec rails assets:precompile

FROM ruby:4.0-slim-bookworm
ENV APP_HOME=/app BUNDLE_PATH=/usr/local/bundle GOVUK_APP_NAME=frontend RAILS_ENV=production RACK_ENV=production
RUN apt-get update && apt-get install -y --no-install-recommends libpq5 libmariadb3 libyaml-0-2 libvips42 libffi8 libxml2 libxslt1.1 ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=builder /usr/local/bundle /usr/local/bundle
COPY --from=builder /app /app
RUN useradd --system --uid 10001 --gid users --home-dir /app app && chown -R app:users /app
USER app
EXPOSE 3000
CMD ["bundle","exec","puma"]
