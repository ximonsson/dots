FROM node:slim

RUN apt-get update && apt-get install -y --no-install-recommends bash ripgrep fd-find python3-pip curl git unzip jq python3 gcc g++ make \
    && ln -sf "$(command -v fdfind || command -v fd)" /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir --break-system-packages azure-cli uv ruff

# databricks cli
RUN curl -fsSL https://raw.githubusercontent.com/databricks/setup-cli/main/install.sh | sh

# duckdb
RUN curl https://install.duckdb.org | bash

# pi coding agent
RUN npm install -g @earendil-works/pi-coding-agent

RUN mkdir -p /home/agent/.pi/agent && chmod -R 777 /home/agent
ENV HOME=/home/agent
WORKDIR /work

ENTRYPOINT ["pi"]
