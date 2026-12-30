# ADR-0004: AI compute stays local on Catalyst

- Status: Accepted
- Date: 2026-12-30

## Context

The Acer is designed for high availability, not sustained AI or ML workloads. The Catalyst workstation has 16 cores / 32 threads, 128 GB unified memory and a Radeon 8060S. The architecture also requires that private knowledge and inference do not leave the local environment.

## Decision

Run AI inference, semantic indexing, document processing, speech-to-text and other intensive ML only on **Catalyst**. The Acer may hold a persistent job queue and wake Catalyst, but performs no AI inference and runs no resident language model.

Cloud AI fallback is prohibited. Configuration and egress controls must enforce this boundary rather than relying on a written policy alone.

## Consequences

- The Acer remains responsive for personal-cloud services.
- AI-dependent features are unavailable while Catalyst is asleep; requests may queue rather than fail or route to the cloud.
- Catalyst must operate against a local working copy of knowledge data; indexing must not depend on retrieving every document over the network.
- The job queue, wake mechanism and no-fallback controls are required parts of the design.

## Alternatives considered

- **Small models on the Acer:** consumes scarce CPU and RAM and compromises always-on services.
- **Automatic cloud AI fallback:** conflicts with the privacy requirement.
- **Move semantic databases to the Acer:** creates memory, CPU and network bottlenecks during indexing and retrieval.
