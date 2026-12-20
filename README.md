# code

Docker image with Microsoft VS Code (`code serve-web`) on Ubuntu 26.04 LTS, for `linux/amd64` and `linux/arm64`.

Included: VS Code (from the Microsoft apt repo), [mise](https://github.com/jdx/mise) for dev tool management, plus git, vim, htop, tmux, curl, jq, build-essential, etc.

## Usage

```sh
docker run -d --name code -p 8000:8000 \
  -e VSCODE_SERVE_TOKEN=change-me \
  -v $HOME/code-data/mise:/home/ubuntu/.local/share/mise \
  -v $HOME/code-data/vscode:/home/ubuntu/.vscode \
  -v $HOME/code-data/vscode-server:/home/ubuntu/.vscode-server \
  -v $HOME/workspace:/home/ubuntu/workspace \
  ghcr.io/winguse/code
```

Open `http://localhost:8000/?tkn=change-me`.

The container runs `code serve-web --host 0.0.0.0 --port 8000 --connection-token $VSCODE_SERVE_TOKEN --accept-server-license-terms`.
If `VSCODE_SERVE_TOKEN` is not set, a random token is generated and printed in the log (`docker logs code`).

| Env | Default | Description |
| --- | --- | --- |
| `VSCODE_SERVE_TOKEN` | random | connection token |
| `VSCODE_HOST` | `0.0.0.0` | listen address |
| `VSCODE_PORT` | `8000` | listen port |

Any other command is executed as-is, e.g. `docker run -it ghcr.io/winguse/code bash`.

## Dev tools with mise

Tools are installed per user in `/home/ubuntu/.local/share/mise`. Mount that directory from the host (as above) so that
upgrading/recreating the image does not lose installed tools:

```sh
mise use -g node@lts python@3
```

Put `/home/ubuntu/.config/mise` on a volume too if you want to keep the global config.

## Build

```sh
docker build -t code .
```
