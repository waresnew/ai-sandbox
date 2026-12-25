FROM debian:forky-slim
ARG TARGETARCH
LABEL org.opencontainers.image.source=https://github.com/waresnew/ai-sandbox

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
RUN apt-get update && apt-get install -y --no-install-recommends \
        bubblewrap \
        ca-certificates \
        curl \
        git \
        less \
        procps \
        unzip \
        zip \
        wget \
        jq \
        ripgrep \
        fd-find \
        build-essential \
        kitty-terminfo \
        valgrind \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf \
        "https://github.com/kovidgoyal/kitty/releases/latest/download/kitten-linux-${TARGETARCH}" \
        -o /usr/local/bin/kitten \
    && chmod +x /usr/local/bin/kitten

RUN useradd --create-home --shell /bin/bash agent
WORKDIR /home/agent
USER agent

RUN mkdir -p ~/.local/bin && ln -s $(which fdfind) ~/.local/bin/fd
ENV PATH="/home/agent/.local/bin:${PATH}"

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.7/install.sh | bash \
    && curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y \
    && curl -fsSL https://bun.sh/install | BUN_INSTALL="$HOME/.local" bash

RUN curl -fsSL https://claude.ai/install.sh | bash

# codex install script places binary in ~/.codex which conflicts with the host mount
RUN source "$HOME/.nvm/nvm.sh" \
    && nvm install --lts \
    && npm install -g @openai/codex

RUN uv python install --default

COPY --chown=agent:agent container_files/AGENTS.md /home/agent/AGENTS.md
COPY --chown=agent:agent container_files/.claude.json /home/agent/.claude.json

WORKDIR /home/agent/project

CMD ["/bin/bash"]
