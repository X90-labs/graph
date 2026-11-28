# Contributing to GRAPH

Thank you for your interest. GRAPH is open source under the
[Apache License 2.0](LICENSE): you may use, modify, and distribute it, including in
your own fork. This guide explains how to propose changes to this repository. How the
project is run is described in [GOVERNANCE.md](GOVERNANCE.md).

## Where the project stands

GRAPH is at the **starter-foundation stage**: every application opens a titled window or
page and every service answers a health route. There are no product features yet, and
new ones are added only after their scope is agreed in an issue. Good contributions at
this stage are bug fixes, platform and build improvements, documentation, tests, and
well-argued proposals.

## Before you start

1. Read the [README](README.md) (the layout, the service boundaries, and the commands),
   [`AGENTS.md`](AGENTS.md) (the conventions), and the
   [architecture decision records](docs/adr/README.md).
2. For anything beyond a small fix, **open an issue first** and describe the problem
   before the solution, so nobody spends time on a change that cannot be accepted.
3. Security problems are not issues. See [SECURITY.md](SECURITY.md).

## Making a change

1. Fork the repository and create a branch from `main`.
2. Make one focused change. Keep the platform stacks and service boundaries described in
   `AGENTS.md`: change the OpenAPI contract first, never edit generated code, never call
   another service's database, and keep each component runnable on its own.
3. Run the checks for the component you touched (see the table in the README under
   "Working on one component"), for example `bun run check:api` or
   `bun run check:desktop-windows`.
4. Open a pull request against `main` and fill in the template. Say plainly what you
   could not run, such as an Apple target on Linux. A Linux build does not prove a
   Windows build.

## Changes that need an ADR

Add an ADR in `docs/adr/` (see the existing ones for the format) when a change alters a
platform's stack, a service boundary or the call graph between services, a datastore, or
the public API contract in a breaking way. The ADR is part of the pull request.

## Review and merging

The maintainers review pull requests on a best-effort basis; there is no guaranteed
turnaround. A maintainer may ask for changes, may decline a change that is out of scope,
and merges once the work is ready. Only maintainers merge to `main`.

## Licensing of contributions

By submitting a contribution you confirm that you have the right to submit it and that
it is licensed under the Apache License 2.0, as described in section 5 of that license.
There is no separate contributor license agreement. Adding a `Signed-off-by:` line to
your commits (`git commit -s`) is welcome but not required.

## Conduct

Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
