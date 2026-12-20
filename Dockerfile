# syntax=docker/dockerfile:1

##################################################
# stage : docker-cli
##################################################

FROM docker:29.10.2-cli AS docker-cli

##################################################
# stage : builder
##################################################

FROM python:3.15.3 AS builder

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV VENV_PATH=/opt/venv
RUN python3 -m venv "${VENV_PATH}"
ENV PATH="${VENV_PATH}/bin:${PATH}"

RUN \
    pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir \
        elasticsearch==9.1.3 \
        pyyaml \
        hvac \
        apcaccess

##################################################
# stage : runtime
##################################################

FROM python:3.15.3-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV VENV_PATH=/opt/venv
RUN python3 -m venv "${VENV_PATH}"
ENV PATH="${VENV_PATH}/bin:${PATH}"

RUN \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        apcupsd && \
    rm -rf /var/lib/apt/lists/*

COPY --from=docker-cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker-cli /usr/local/libexec/docker/cli-plugins/docker-compose /usr/local/libexec/docker/cli-plugins/docker-compose
COPY --from=builder /opt/venv /opt/venv

WORKDIR /lazarus

COPY src/ ./src/
COPY conf/ ./conf/
COPY elastic/ ./elastic/
