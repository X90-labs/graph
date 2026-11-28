# Governance

This document describes how GRAPH is run today and how that is meant to grow. It is a
starting point written for a young project, and it will change as the project does.

## Today: one maintainer

GRAPH is maintained by one person, [@misbahul45](https://github.com/misbahul45), under
X90 Research Labs. The maintainer decides what is merged, what the scope is, and what the
roadmap is. This is the same as the code owner in [`.github/CODEOWNERS`](.github/CODEOWNERS).

Anyone may use, modify, and redistribute the code under the
[Apache License 2.0](LICENSE), including by forking it. A fork is a legitimate way to take
the project in a different direction, and the license does not require the maintainer's
permission for it.

## Roles

| Role | Who | What they can do |
| --- | --- | --- |
| **Contributor** | Anyone who opens an issue, a discussion, or a pull request | Propose changes and take part in review discussions. Contributors have no write access. |
| **Maintainer** | People with write access, listed in `CODEOWNERS` | Review and merge, triage issues, cut releases, and take part in decisions. |

## How decisions are made

- Day-to-day changes are decided in the pull request or issue. If no maintainer objects,
  the change goes ahead.
- Decisions that shape the project (a platform's stack, service boundaries and the call
  graph, datastores, the public API contract, the license) are recorded as an
  [architecture decision record](docs/adr/README.md). An ADR is proposed in a pull
  request, discussed there, and accepted by the maintainers.
- With one maintainer, that maintainer has the final say. With several, decisions are
  made by agreement among the maintainers, and the maintainers settle a disagreement by
  majority.
- Changing the license is the largest decision there is. It needs an ADR and, because
  contributors keep the copyright in what they contribute, the agreement of the people
  whose contributions would be relicensed.

## Becoming a maintainer

Maintainer access is earned through the work, not requested by asking:

1. A sustained record of good contributions: changes that were merged with little rework,
   and a sound grasp of the boundaries and conventions in `AGENTS.md`.
2. Helpful review of other people's pull requests and thoughtful answers in issues.
3. Nomination by an existing maintainer, and agreement among the maintainers.

A new maintainer is added to `CODEOWNERS` and given write access, ideally through a
GitHub team such as `@X90-labs/maintainers`, so access is managed in one place. There is
no fixed timeline.

A maintainer may step down at any time. Access held by someone who has been inactive for
a long time may be removed to keep the repository safe, and can be restored on return.

## Repository rules

The `main` branch is protected:

- Force pushes and deletion are blocked, and history stays linear.
- Review conversations must be resolved before a pull request is merged.
- A pull request needs the `all-checks` result to succeed (see
  [CI](docs/development/ci.md)), and its commits must be signed off (`dco`).
- Pull requests from first-time contributors wait for a maintainer to approve their
  workflow run.

While there is one maintainer, the repository owner is exempt from these rules so the
project is not blocked on itself, and a pull request does not require an approving
review. When a second maintainer joins, the rules are meant to tighten: pull requests
required for everyone, one approving review, and review by a code owner.

## Why more than one maintainer matters

A single maintainer is a single point of failure for reviews, releases, and access to the
repository. Adding a second maintainer is a goal of the project. Until then the
repository owner holds the credentials, and anyone may fork if the project stalls.

## Changing this document

Propose a change to this file in a pull request. Changes to the decision process or the
maintainer model are decided by the maintainers.
