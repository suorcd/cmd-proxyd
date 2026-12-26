# cmd-proxyd

`cmd-proxyd` is an approval-gated command proxy daemon.
An agent submits a typed operation.
The daemon requests human approval and obtains credentials.
It runs one command in one short-lived minion.
It returns bounded output and audit records.
The agent never sees a token or credential.

Read [SECURITY.md](SECURITY.md) before you deploy it.
Read the [LLM wiki](docs/llm-wiki/README.md) for compact project context.

Run `cmd-proxyd` only on a private mesh or LAN.
Never put it on the open web.

## Current state

This repository is the first import from `openbao-plugin-auth-approval`.
It contains the former `bao-approval-mcp` MCP proxy as `cmd-proxyd`.
The current alpha code has these limits:

- The master speaks MCP only.
- The master requires the OpenBao approval plugin as its provider.
- The executor runs in the master process.
- The minion Job manifest is a template only.
- No code creates Jobs, manages a queue, or collects minion results.
- The generic `execute` tool and output logging policy are not built yet.

The target design makes the OpenBao plugin optional.
The core uses provider-neutral approval and credential interfaces.
MCP is one adapter.
The master runs one one-shot `cmd-proxyd-minion` Job for each command.

## Layout

| Path | Responsibility |
| --- | --- |
| `cmd/cmd-proxyd/` | Master daemon, current MCP adapter, tests. |
| `docs/llm-wiki/` | Compact architecture and diagram context. |
| `deploy/k3s/cmd-proxyd.yaml` | Example Deployment, Service, and NetworkPolicy. |
| `deploy/k3s/minion/` | Example RBAC, NetworkPolicy, and Job template. |
| `deploy/README.md` | Deployment, config, image, and minion notes. |
| `scripts/cross-build.sh` | Cross-build for GoReleaser targets. |

## Build and test

```fish
nix develop --command go build ./...
nix develop --command go vet ./...
nix develop --command go test -race -count=1 ./...
```

Build the binary and OCI image:

```fish
nix build
nix build .#cmd-proxyd-image
```

## Deploy

Read [deploy/README.md](deploy/README.md).
It covers config, MCP tools, the OCI image, and the k3s examples.

## Status

This project is at alpha `v0.0.1-alpha.0`.
The split plan is in issue #177 of `suorcd/openbao-plugin-auth-approval`.
The next work is the provider-neutral core, the optional OpenBao adapter,
one non-OpenBao provider path, the master queue, and the minion runtime.
