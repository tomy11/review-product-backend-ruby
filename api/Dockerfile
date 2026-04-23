# ── Stage 1: Dependencies ──────────────────────────────────
FROM ruby:3.2-slim AS deps

RUN apt-get update && apt-get install -y \
    build-essential \
    libmariadb-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock* ./

RUN bundle config set --local without 'development test' && \
    bundle install

# ── Stage 2: Build ─────────────────────────────────────────────────
FROM ruby:3.2-slim AS builder

RUN apt-get update && apt-get install -y \
    build-essential \
    libmariadb-dev \
    pkg-config \
    nodejs \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=deps /usr/local/bundle /usr/local/bundle
COPY . .

RUN bundle install && \
    bundle exec rails assets:precompile || true

# ── Stage 3: Production ────────────────────────────────────────
FROM ruby:3.2-slim AS runner

RUN apt-get update && apt-get install -y \
    libmariadb-dev \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd --system --gid 1001 rails && \
    useradd --system --uid 1001 --gid rails rails

WORKDIR /app

COPY --from=builder /usr/local/bundle /usr/local/bundle
COPY --from=builder --chown=rails:rails /app /app

USER rails

EXPOSE 4000

ENV RAILS_ENV=production \
    PORT=4000 \
    BUNDLE_WITHOUT="development:test"

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0", "-p", "4000"]