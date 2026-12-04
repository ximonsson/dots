FROM node:22-slim

RUN apt-get update && apt-get install -y --no-install-recommends ripgrep fd-find python3-pip curl git unzip jq \
    && ln -sf "$(command -v fdfind || command -v fd)" /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir --break-system-packages azure-cli uv

# New Databricks CLI (Go) supports azure-cli auth from ~/.databrickscfg; the
# legacy pip databricks-cli does not. Installer targets /usr/local/bin.
RUN curl -fsSL https://raw.githubusercontent.com/databricks/setup-cli/main/install.sh | sh

RUN npm install -g @earendil-works/pi-coding-agent

RUN mkdir -p /home/agent/.pi/agent && chmod -R 777 /home/agent
ENV HOME=/home/agent
WORKDIR /work

ENTRYPOINT ["pi"]
