# AGENTS.md

Read this file before you change this repository.

## Language

Write all text in ASD-STE100 Simplified Technical English.
Use STE as much as possible.
You may use necessary technical words.
Define each technical word at first use.
Use short sentences.
Use a maximum of 20 words in an instruction sentence.
Use a maximum of 25 words in a description sentence.
Give one instruction in each sentence.
Use the active voice.
Use one term for one concept.
Do not use synonyms for the same concept.
Apply these rules to code comments.
Apply these rules to commit messages.
Apply these rules to issues and pull requests.
Apply these rules to user documentation.

## Glossary

- OpenBao: a secrets manager. It issues tokens and controls access to secrets.
- Approval provider: a provider that returns a human decision and a grant.
- Credential provider: a provider that resolves a grant to a target credential.
- Master: the `cmd-proxyd` daemon. It owns approval, queue, credentials, and audit.
- Minion: one short-lived worker for one command.
- Agent: a program that submits a command request. An agent is not a person.
- Scope: a named set of policies, limits, and required claims.
- Claim: a named value in a request. An example is a target host name.
- Capability token: a secret value. It proves permission for one action only.

## Architecture rules

- Keep the core provider-neutral.
- The OpenBao plugin is optional. The core must run without it.
- MCP is one adapter, not the core identity.
- The agent never sees a token or credential.
- The master holds approved tokens and target credentials.
- The master manages the queue with one Job for each command.
- Each minion runs one command and exits.
- The minion gets one task and one short-lived credential.
- A failed job does not retry with a spent credential.
- The default output log records metadata only.
- Bound stdout, stderr, input, and wall-clock time.
- Never log a token, credential, reason, or claim value.

## Work order

Keep each pull request small.
Put one issue in each pull request.
State any exception in the pull request body.
Do the provider-neutral core before the optional OpenBao adapter.

## Code rules

Write the new test first for each feature.
Run the new test.
Show that it fails before the code change.
This failing state is red.
Then write the code.
Run the test again.
Show that it passes after the code change.
This passing state is green.
Put red and green evidence in the pull request.
Give the test name.
Give a short summary of the failing output.
Give a short summary of the passing output.
State clearly if a test came after the code.
Do not claim red-first work that did not happen.
Write tests with each change.
Run `go build ./...` before you push.
Run `go vet ./...` before you push.
Run `go test -race ./...` before you push.
Keep provider names out of the core config handlers.
Never return a secret value from a config read.
Sanitize caller text before you send it to a provider or log.
Bound every map, list, and string from a caller.
Fail with an error response. Do not panic.

## GitHub rules

End every GitHub post with the AI trailer of the agent that made the post.
Name the agent, the harness, and the model that did the work.
Take these values from the active agent configuration. Do not use fixed values.
Use this form:

```text
Assisted-by: <agent> (<harness>, <model>)
```

Put the trailer in each pull request body.
Put the trailer in each issue comment.
Put the trailer in each review comment.
Check the trailer on GitHub after you post.
Wait for review by suorcd before a merge.
Merge your own pull request only when suorcd asks you to merge.
Comment on the pull request itself.
State what you did in that comment.
State what you found in that comment.

## Commands for suorcd

suorcd uses the fish shell.
Write commands for suorcd in fish syntax.
Do not write bash syntax for suorcd.
