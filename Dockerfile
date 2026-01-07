FROM hexpm/elixir:1.17.1-erlang-27.1.1-debian-bookworm-20251229

ENV MIX_ENV=prod \
    LANG=C.UTF-8
ENV PORT=4000

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    build-essential \
    npm \
    git \
    inotify-tools && \
    rm -rf /var/lib/apt/lists/*

RUN mix local.rebar --force && \
    mix local.hex --force

RUN mix archive.install --force hex phx_new 1.7.14 && \
    chmod -R 777 /root/.mix

WORKDIR /app

EXPOSE 4000

CMD ["mix", "phx.server"]