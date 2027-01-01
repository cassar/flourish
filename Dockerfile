# syntax=docker/dockerfile:1
# check=error=true

ARG RUBY_VERSION=4.1.0
FROM docker.io/library/ruby:$RUBY_VERSION-slim AS base

WORKDIR /rails

ARG TARGETARCH
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y curl libjemalloc2 libvips libsqlite3-0 && \
    ln -s /usr/lib/$(uname -m)-linux-gnu/libjemalloc.so.2 /usr/local/lib/libjemalloc.so && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives && \
    curl -sfL https://github.com/benbjohnson/litestream/releases/download/v0.3.13/litestream-v0.3.13-linux-${TARGETARCH}.tar.gz | tar -xz -C /usr/local/bin litestream

ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development:test" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so"

FROM base AS build

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libsqlite3-dev libyaml-dev node-gyp pkg-config python-is-python3 && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

ARG NODE_VERSION=26.15.1
ARG YARN_VERSION=latest
ENV PATH=/usr/local/node/bin:$PATH
RUN curl -sL https://github.com/nodenv/node-build/archive/master.tar.gz | tar xz -C /tmp/ && \
    /tmp/node-build-master/bin/node-build "${NODE_VERSION}" /usr/local/node && \
    rm -rf /tmp/node-build-master
RUN corepack enable && yarn set version $YARN_VERSION

COPY Gemfile Gemfile.lock ./
# Start from the gems installed by the last build, so only new or changed ones get
# compiled. Saved with a rename so an interrupted build can't leave a partial copy.
RUN --mount=type=cache,id=flourish-gems-${RUBY_VERSION},target=/gem-cache,sharing=locked \
    mkdir -p "${BUNDLE_PATH}" && \
    if [ -d /gem-cache/bundle ]; then cp -a /gem-cache/bundle/. "${BUNDLE_PATH}"; fi && \
    bundle install && \
    bundle clean --force && \
    rm -rf /gem-cache/new && \
    cp -a "${BUNDLE_PATH}" /gem-cache/new && \
    rm -rf /gem-cache/bundle && \
    mv /gem-cache/new /gem-cache/bundle && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
    bundle exec bootsnap precompile -j 1 --gemfile

COPY package.json yarn.lock ./
# Mount yarn's download cache so a yarn.lock change only fetches the packages
# that are new or changed, instead of redownloading all of them.
RUN --mount=type=cache,id=flourish-yarn,target=/usr/local/share/.cache/yarn,sharing=locked \
    yarn install --immutable

COPY . .

RUN bundle exec bootsnap precompile -j 1 app/ lib/

RUN SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile

RUN rm -rf node_modules

FROM base

RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash
USER 1000:1000

COPY --chown=rails:rails --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --chown=rails:rails --from=build /rails /rails

ENTRYPOINT ["/rails/bin/docker-entrypoint"]

EXPOSE 80
CMD ["./bin/thrust", "./bin/rails", "server", "-u", "raptor"]
