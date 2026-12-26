# Security policy and threat model

Read this file before you deploy `cmd-proxyd`.
It states what `cmd-proxyd` protects and what it does not protect.

## Terms

- Agent: a program that submits a command request.
- Master: the `cmd-proxyd` daemon. It owns approval, queue, credentials, and audit.
- Minion: one short-lived worker for one command.
- Approval provider: a provider that returns a human decision and a grant.
- Credential provider: a provider that resolves a grant to a target credential.
- Capability token: a secret value that permits one action only.

## Current alpha limits

The current alpha code is the former MCP proxy.
The master maps one bearer credential to one enrolled agent.
The master holds each enrollment token.
A master compromise can impersonate each agent.
Each request still needs human approval.
The executor runs in the master process.
The minion Job manifest is a template only.
No live cluster has verified the manifests.
No real MCP client has verified interop.
The current alpha code requires the OpenBao approval plugin.
The target core must run without that plugin.

## Trust boundary

Agents use one bearer credential each.
The master maps the credential to one agent in constant time.
Identity never comes from tool arguments.
Each agent has allowed scopes and allowed path prefixes.
`auth`, `sys`, `identity`, and `cubbyhole` are always refused.
One agent cannot use another agent handle.
Each agent has a concurrency cap and a rate limit.
One poll may be in flight for each handle.
A handle expires at the approval timeout plus 5 minutes for collection.
Expiry clears stored tokens and poll tokens.
The agent never sees an enrollment token or an issued token.

## Audit logs

The master writes JSON audit lines for auth, request, poll, and read events.
Audit lines never write a token, credential, reason, or claim value.
Claim keys only.

## Config and files

The config file holds no secret value.
It names secret files instead.
Secret files have ownership and mode checks.
The config file, its parent directory, and trusted files have ownership checks.
The listener needs TLS or mTLS when the path needs it.
Plain HTTP needs a loopback listener or `allow_plain_http`.
A non-loopback plain listener needs a mesh-only network and a network policy.
The outbound client uses TLS 1.2 minimum and refuses redirects.

## Target provider model

The target core uses one approval and policy provider and one credential provider.
The OpenBao plugin is one optional approval and policy provider.
The core must not import plugin code or require an OpenBao mount.
The master holds approved tokens and target credentials.
The minion gets one task and one short-lived credential.
The master deletes the credential after the command.
A failed job does not retry with a spent credential.
A new command needs a new approval.
The default output log records metadata only.
Full output storage needs a scope policy, encryption, retention, and access controls.

## Report a vulnerability

Use GitHub private vulnerability reporting for this repository.
It is enabled on the repository.
Do not open a public issue for a vulnerability.
Give steps that reproduce the problem.
Give the `cmd-proxyd` version and your deployment details.
We reply on the private report thread.
