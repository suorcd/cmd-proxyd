# Architecture

This page describes the current repository and the target design.
See [diagrams.md](diagrams.md) for Mermaid JS views.

## Current alpha state

The repository holds the former `bao-approval-mcp` code under `cmd/cmd-proxyd/`.
The master speaks MCP (Model Context Protocol) over HTTP and stdio.
It maps one bearer credential to one enrolled agent.
The MCP tools are `request_approval`, `poll_approval`, and `read_secret`.

The current alpha code still requires the OpenBao approval plugin.
The master reads an enrollment token file for each agent.
The master logs in to the plugin and polls for a decision.
The issued token stays in the master.
The current executor is `inProcessExecutor`.
It calls OpenBao from the master process.

`executor.go` holds a minion Job manifest template and catalog types.
No code creates Jobs, manages a queue, collects minion results, or cleans up.
The minion Job template is an example only.

## Target provider model

The core uses two provider interfaces:

- The approval and policy provider returns a decision and a short-lived grant.
- The credential provider resolves or exchanges the grant for a target credential.

The OpenBao plugin is one optional approval and policy provider.
The OpenBao adapter maps agent records, scopes, claims, policies, and limits to the core contract.
The core must not import plugin code or require an OpenBao mount.
A plugin-free deployment needs another approval provider and another credential provider.
MCP is one adapter. HTTP and CLI adapters can follow.

The master holds approved tokens and target credentials.
The minion gets one task and one short-lived credential.
The master deletes the credential after the command.
The agent gets only the handle and the bounded result.

## Minion lifecycle

1. The master receives an approved request and typed task.
2. The master creates one short-lived secret for the task and credential.
3. The master creates one Kubernetes Job with a hard deadline, resource limits, and network policy.
4. The minion starts once and reads one task and one credential.
5. The minion runs one command without a shell unless the type requires one.
6. The minion writes a bounded result and exits.
7. The master collects the result or exit status.
8. The master logs the result metadata and applies the output policy.
9. The master deletes the secret and Job after result, failure, or deadline.
10. A failed job does not retry with a spent credential. A new approval is needed.

## Skills and provider scopes

- A provider scope defines who may request the operation, required claims, policy, TTL, and token uses.
- `cmd-proxyd` config maps one provider scope to one typed executor.
- In the OpenBao adapter, the provider scope is an OpenBao scope.
- The agent cannot choose an image, type, or scope outside its grants.
- The approver sees the typed operation, exact command arguments, path, and claims.
- `cmd-proxyd` refuses a scope with no executor and an executor with no scope grant.

## Code map

| Path | Responsibility |
| --- | --- |
| `cmd/cmd-proxyd/main.go` | Master, MCP adapter, agents, handles, tools, audit. |
| `cmd/cmd-proxyd/executor.go` | Executor interface, catalog, Job template. |
| `deploy/k3s/cmd-proxyd.yaml` | Example Deployment, Service, NetworkPolicy. |
| `deploy/k3s/minion/` | Example RBAC, NetworkPolicy, Job template. |
| `scripts/cross-build.sh` | Cross-build for GoReleaser targets. |

## Current limits

- The current alpha master speaks MCP only.
- The current alpha master requires the OpenBao approval plugin.
- The current executor runs in the master process.
- No code creates Jobs, manages a queue, or collects minion results.
- No credential broker or output audit policy exists yet.
- No live k3s cluster has run the master or minion manifests.
- No real MCP client has verified interop.
