# LLM wiki

This directory holds compact context for LLM agents.
Read this page first.
When code and docs disagree, trust the code and update the docs.

## Repository scope

`cmd-proxyd` is an approval-gated command proxy daemon.
The current alpha code is the former `bao-approval-mcp` MCP proxy.
The target core is provider-neutral.
The OpenBao plugin is one optional approval and policy provider adapter.

## Pages

- [architecture.md](architecture.md): current components, provider model, minion lifecycle, and code map.
- [diagrams.md](diagrams.md): Mermaid JS command proxy and minion flow.
- [SECURITY.md](../../SECURITY.md): threat model, limits, and reporting policy.
- [deploy/README.md](../../deploy/README.md): config, image, MCP tools, and minion notes.
- [README.md](../../README.md): project status, layout, and build steps.

## Source of truth

- Master code and tests: `cmd/cmd-proxyd/`.
- Deployment examples: `deploy/`.
- Threat model and limits: `SECURITY.md`.
- Build, release, and toolchain: `flake.nix`, `.goreleaser.yml`, `.github/workflows/`.
- Split plan: issue #177 in `suorcd/openbao-plugin-auth-approval`.

## Working rules

- Read `AGENTS.md` before a code change.
- Write the test first and record red and green evidence.
- Run `go build ./...`, `go vet ./...`, and `go test -race ./...`.
- Use Go 1.27.5 through the Nix dev shell.
- Keep the core provider-neutral. The OpenBao plugin is optional.
- The agent never sees a token or credential.
- Bound every map, list, and string from a caller.
- Use `Assisted-by: <agent> (<harness>, <model>)` at the end of each GitHub post.
