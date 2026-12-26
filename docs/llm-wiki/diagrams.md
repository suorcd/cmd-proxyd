# Architecture and data flow diagrams

This page holds the Mermaid JS diagrams for `cmd-proxyd`.
The master and minion views include planned parts. They are marked as planned.

## Current MCP adapter flow

```mermaid
sequenceDiagram
  participant A as Agent
  participant M as cmd-proxyd master
  participant P as OpenBao approval plugin
  participant O as OpenBao secret path

  A->>M: request_approval(scope, path, reason)
  M->>P: login(agent_id, agent_token, scope, claims, async)
  P-->>M: request_id and poll_token
  loop Until decision
    A->>M: poll_approval(handle)
    M->>P: poll(request_id, poll_token)
    P-->>M: status and approved token
  end
  A->>M: read_secret(handle, path)
  M->>O: read approved path with token
  O-->>M: secret data
  M-->>A: secret data only
```

## Planned cmd-proxyd and one-shot minion flow

```mermaid
sequenceDiagram
  participant A as Agent
  participant C as Client adapter
  participant D as cmd-proxyd master
  participant P as Approval provider
  participant Q as Master task queue
  participant K as Kubernetes Job API
  participant M as cmd-proxyd-minion
  participant T as Target or OpenBao
  participant L as Audit log

  A->>C: execute(scope, typed operation, args)
  C->>D: submit request
  D->>L: log request metadata only
  D->>P: request approval
  P-->>D: decision and approved token in master only
  alt Approved
    D->>L: log decision and credential issue metadata
    D->>Q: enqueue one bounded task
    Q->>K: create one Job, one short-lived secret, one deadline
    K->>M: start one minion pod
    M->>M: read one task and one short-lived credential
    M->>T: run one command
    T-->>M: output and exit code
    M-->>D: bounded result through result channel
    D->>L: log command metadata, exit code, output policy
    D->>K: delete secret and Job after result or deadline
    D-->>C: bounded result only, never the token
    C-->>A: result
  else Denied or expired
    P-->>D: denial or expiry
    D->>L: log decision
    D-->>C: failure
    C-->>A: failure
  end
```

## Diagram notes

- The current executor runs inside the master process.
- The minion Job manifest is a template only in the current tree.
- The OpenBao plugin is one optional approval and policy provider.
- The core needs one approval provider and one credential provider.
- The master holds approved tokens and target credentials.
- The minion gets one task and one short-lived credential.
- Output logging follows the scope policy. The default is metadata only.
