# API contracts: an open method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd. No tool, vendor or subscription is needed.

A practical method for running an interface as a contract. The contract is an OpenAPI specification, written before the server code changes. Each version is named. Each change is checked against the previous specification for breaking changes. Each deprecation is announced in the specification and in responses. Each example is sent to a test server, so the examples in the document are known to work.

## The method

Work through the steps in order. A change to the interface that is not in the specification does not ship.

## 1. Write the specification first

Write the interface in an OpenAPI document, in the OpenAPI version you name in the file. Each path, method, parameter, request body and response is listed. Each response is listed with its status code. A response with a body has a schema; a response with no body, such as 204, is listed with its status code and no schema. A server change that is not in the specification is a defect, not an extension.

Accept when:

- every path and method the server offers appears in the specification;
- every response code the server returns is documented in the specification, and every response with a body has a schema.

## 2. Lint the specification

Run a linter over the document on every change. It checks that the file is valid OpenAPI, that each operation has an identifier, and that each parameter is described. The linter's rule set is named and versioned in the repository.

Accept when:

- a planted invalid operation fails the lint;
- the lint output is saved with the commit it checked.

## 3. Version the interface

Put the major version in one place, such as the path prefix, and name the full version in the document's info block. A breaking change needs a new major version. A change that only adds an optional field or a new path is a minor change and keeps the old major version working.

Accept when:

- each specification file carries its version in the info block and in its file name;
- an old major version stays served until its sunset date.

## 4. Announce deprecation

Mark a deprecated operation or field with the deprecated flag in the specification. Give a sunset date and a replacement. On each response from the old operation, send the Deprecation header field (RFC 9745), which says the operation is deprecated and from when, and the Sunset header field (RFC 8594), which says when the operation will stop working. Both are sent where a deprecation applies; neither is required for every operation. Publish a notice in the changelog on the day the deprecation starts.

Accept when:

- a deprecated operation carries the flag, a sunset date and a replacement in the specification;
- a call to a deprecated operation returns the Deprecation header (RFC 9745) and the Sunset header (RFC 8594) with the date in the response.

## 5. Check for breaking changes

Compare each new specification with the previous one. A script flags removed paths and operations, removed response fields, new required request fields, and changed field types. Each flag stops the build unless the change is a new major version.

Accept when:

- a planted removal of a field fails the check;
- the check output lists each flagged change with its path.

## 6. Run contract tests and the examples against the server

Contract tests run against a named test server. For each operation they cover its parameters, its documented responses and its negative cases: a missing required parameter, a wrong parameter type, and, where the operation requires authorisation, an unauthorised call each return the documented error response. Each example request and response in the specification is also sent to the test server. The response must match the schema, and the status code must match the example. A failing test or example is a defect in the document or the server, and it is fixed before release.

Accept when:

- a planted wrong parameter type and a planted missing error response each fail the contract tests;
- every example in the specification passes against the test server;
- a planted wrong example fails the run.

## 7. Publish and read back

Publish the specification at its stable address. Read it back and compare its hash with the file in the repository. A mismatch is a failed release.

Accept when:

- the served specification has the same hash as the file in the repository;
- a served copy with a different hash fails the read-back.

## 8. Keep a changelog

Each version has a changelog entry: the date, the added, changed, deprecated and removed operations, and the breaking-change check result for the release.

Accept when:

- every version has a changelog entry that names the check result;
- a release with no entry is refused.

## What each check proves and does not prove

- The lint proves the document is valid OpenAPI. It does not prove the server matches it. Step 6 covers that for every operation, parameter, response and negative case its contract tests name.
- The breaking-change check proves the listed changes are not silent. It does not prove a client is unaffected by a change it was not told about.
- The contract and example tests prove the named cases and examples pass against the test server. They do not prove every operation or response is covered, and they do not prove the test server runs in production.
- The read-back proves the served document matches the file. It does not prove the file describes what the business needs.
- The deprecation header proves a caller is told. It does not prove the caller moved.

## Done means

Done means: every operation is in the specification, the specification lints clean, each version is named, deprecations carry a flag, a sunset date and a header, the breaking-change check passes or the change is a new major version, every contract test and every example passes against the test server, the served copy matches the file, and the changelog is complete. An interface that the specification does not describe is not done.

## Files to keep in the repo

    openapi/             one OpenAPI file per major version, named with its version
    lint.log             lint output per commit
    breaking.log         breaking-change check output per release, with each flagged change
    examples/            request and response examples, each with its expected status
    contract-tests/      contract tests per operation: parameters, responses, negative cases
    examples-run.log     contract and example test output per release, against the named test server
    lint-rules/          the linter rule set, named and versioned
    CHANGELOG.md         one entry per version: changes, deprecations, check results
    served.sha256        hash of each published specification, checked at read-back

## Using Pauhu with this method

Pauhu is a modular AI system whose parts fit this method. It does not replace the specification, the breaking-change check or the example tests. Where a part supports it, an answer carries a source citation, its version date, the time it was retrieved and a receipt. Those records help you trace where a figure in a response came from. They do not prove the interface correct. A person qualified in the field decides whether a contract meets the obligations that bind its provider.
