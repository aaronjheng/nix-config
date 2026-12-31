# syntax=docker/dockerfile:1
FROM docker.io/library/postgres:18.7

ARG PGVECTOR_VERSION=v1.0.0
ARG PGBIGM_VERSION=v1.2-20261118
ARG PG_MAJOR=18

# 编译依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    ca-certificates \
    libicu-dev \
    postgresql-server-dev-${PG_MAJOR} \
    && rm -rf /var/lib/apt/lists/*

# pgvector
RUN git clone --branch ${PGVECTOR_VERSION} --depth 1 https://github.com/pgvector/pgvector.git /usr/local/src/pgvector \
    && make -C /usr/local/src/pgvector OPTFLAGS="" \
    && make -C /usr/local/src/pgvector install \
    && rm -rf /usr/local/src/pgvector

# pg_bigm（v1.2-20250903 起支持 PostgreSQL 18）
RUN git clone --branch ${PGBIGM_VERSION} --depth 1 https://github.com/pgbigm/pg_bigm.git /usr/local/src/pg_bigm \
    && make -C /usr/local/src/pg_bigm USE_PGXS=1 \
    && make -C /usr/local/src/pg_bigm USE_PGXS=1 install \
    && rm -rf /usr/local/src/pg_bigm

# 清理编译工具
RUN apt-get purge -y --auto-remove build-essential git postgresql-server-dev-${PG_MAJOR} \
    && rm -rf /var/lib/apt/lists/*

# 默认在 template1 及新库中无需手动 CREATE EXTENSION 时不强制启用；
# 如需启动即启用，取消下面注释
# RUN echo "CREATE EXTENSION IF NOT EXISTS vector;" >> /docker-entrypoint-initdb.d/01-extensions.sql \
#     && echo "CREATE EXTENSION IF NOT EXISTS pg_bigm;" >> /docker-entrypoint-initdb.d/01-extensions.sql
