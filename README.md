# Pauhu API Design

API contract method: write the specification first, lint it, version it, announce deprecation, check for breaking changes and test the server against it. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.ai/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for agents are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils
Empty templates and checks for the files the method names. Every check exits 0 on pass and 1 on fail with one reason line.

- `openapi/`: one OpenAPI file per major version, named with its version.
- `lint.log`: lint output per commit.
- `breaking.log`: breaking-change check output per release, one row per flagged change (change, flag, version action).
- `examples/`: request and response examples, each with its expected status.
- `contract-tests/`: contract tests per operation (parameters, responses, negative cases).
- `examples-run.log`: contract and example test output per release, against the named test server.
- `lint-rules/`: the linter rule set, named and versioned.
- `CHANGELOG.md`: one entry per version (changes, deprecations, check results).
- `served.sha256`: hash of each published specification, checked at read-back.
- `checks/check-lint.sh`: fails if lint.log reports an error or failure.
- `checks/check-breaking.sh`: fails a flagged-change row with a blank change, flag or version action.
- `checks/check-contract-tests.sh`: fails if examples-run.log reports a failing case, or a contract test names no operation.
- `checks/check-readback.sh`: fails if a published specification differs from its served hash.
- `checks/check-deprecation.sh`: fails a specification that deprecates an operation with no sunset date.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
