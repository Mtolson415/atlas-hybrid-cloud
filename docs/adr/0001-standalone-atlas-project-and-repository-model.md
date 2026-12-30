# ADR-0001: Standalone Atlas project and repository model

- Status: Accepted
- Date: 2026-12-30

## Context

The personal hybrid cloud supports DIOS, Jophiel, Metatron and future Tolsyn Technologies work, but it is a distinct engineering discipline: infrastructure, networking, identity, operations and cost management. It also needs to be presented as a Solutions Architect portfolio project with real infrastructure-as-code and AWS evidence.

## Decision

Treat the hybrid cloud as a standalone project named **Atlas**.

Maintain two repositories:

- `atlas-hybrid-cloud` — public repository containing the reusable Terraform modules, sanitized environment configuration, architecture documents, ADRs, runbooks and measured evidence.
- `atlas-infrastructure` — private repository containing live-environment configuration, detailed inventory, raw source material, backend settings and secret references.

The public repository is the canonical source for reusable code. The private repository composes it and pins reviewed revisions.

## Consequences

- Architecture and IaC can be shown publicly without leaking account-specific details.
- A synchronization and release process is required so public modules and private composition do not drift.
- Raw conversation exports and sensitive operational data never enter the public repository.
- Portfolio readers can inspect real Terraform without access to live state or credentials.

## Alternatives considered

- **Single private repository:** protects sensitive data but cannot demonstrate IaC publicly.
- **Single public repository:** simplest workflow but creates unacceptable risk of exposing account details, state or secrets.
- **Keep infrastructure inside DIOS or another project:** obscures the infrastructure portfolio story and couples unrelated lifecycles.
