# Security policy

## Reporting a vulnerability

Please **do not open a public issue** for a security problem. Report it privately:
open the **Security** tab of this repository, choose **Report a vulnerability**, and
describe what you found, how to reproduce it, and what it affects.

## What to expect

This is a pre-release, single-maintainer project, so responses are best effort and
there is no guaranteed response time. The maintainer will acknowledge the report,
investigate, and coordinate a fix and a disclosure date with you. Credit is given if
you want it.

## Supported versions

Nothing has been released yet. Only the `main` branch is maintained.

## Scope

The repository contains starter applications and services and no deployed instance,
so the useful reports are about the code and configuration here: committed secrets,
unsafe defaults in Docker Compose or the Kubernetes manifests, vulnerable or
malicious dependencies, and flaws in the build and CI definitions. Please do not
test against any system you do not own.
