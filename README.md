# Pauhu API Design

API contract method: write the specification first, lint it, version it, announce deprecation, check for breaking changes and test the server against it. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.dev/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for agents are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils
Empty templates and checks for the files the method names. Each check prints PASS, FAIL or SKIP and exits 1 only on FAIL. SKIP means the record is still the empty template, so nothing was verified; an empty log while records exist is a FAIL. Dates must be real calendar dates, hashes 64 lowercase hex, and every path must resolve (symlinks followed) to a file inside the repository. Checks read records only: they do not run tests, fetch served copies or prove a record is true. `checks/lib/common.sh` holds the shared functions (not run on its own). Needs `sh`, `awk`, `realpath` and `python3` (JSON checks).

- `openapi/`: one OpenAPI file per major version, named with its version.
- `lint.log`: lint output per commit.
- `breaking.log`: breaking-change check output per release, one row per flagged change (change, flag, version action).
- `examples/`: request and response examples, each with its expected status.
- `contract-tests/`: contract tests per operation (parameters, responses, negative cases).
- `examples-run.log`: contract and example test output per release, against the named test server.
- `lint-rules/`: the linter rule set, named and versioned.
- `CHANGELOG.md`: one entry per version (changes, deprecations, check results).
- `served.sha256`: hash of each published specification, checked at read-back.
- `checks/check-lint.sh`: each file in `openapi/` needs a PASS row in lint.log (`<UTC time>`, path, sha256, PASS or FAIL) whose hash equals the file's current hash; any FAIL row fails. It does not run a linter.
- `checks/check-breaking.sh`: a row in breaking.log with a blank change, flag or version action fails. Empty log: SKIP.
- `checks/check-contract-tests.sh`: each test file in `contract-tests/` needs an `operation: <METHOD> <path>` line; each operation needs a PASS row in examples-run.log (`<UTC time>`, operation, case, PASS or FAIL, sha256 of the test file naming the operation); a row whose hash matches no current test file is stale and fails; any FAIL row fails; an empty log with tests fails. It does not execute the tests.
- `checks/check-readback.sh`: each line of served.sha256 is `<64 hex>  <path>`; the path must be a file inside the repo whose current hash matches, and every file in `openapi/` must be listed. It compares local files only and does not fetch the served copy.
- `checks/check-deprecation.sh`: every object with `deprecated: true` in `openapi/` needs an `x-sunset` that is a real date and an `x-replacement`. Python 3 parses the file: JSON always; YAML only when PyYAML is installed (`python3 -c 'import yaml'`). Without PyYAML a YAML file FAILS with "unsupported: install PyYAML or provide JSON", never a false PASS.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
