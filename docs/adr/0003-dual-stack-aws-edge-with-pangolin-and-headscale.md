# ADR-0003: Dual-stack AWS edge with Pangolin and Headscale

- Status: Accepted
- Date: 2026-12-30

## Context

Public web traffic can be proxied through Cloudflare to an IPv6-only origin, but Pangolin's UDP tunnel requirements and Headscale's coordination protocol are not compatible with ordinary Cloudflare web proxying. Avoiding a public IPv4 address would add architectural complexity and compatibility risk.

## Decision

Use an AWS dual-stack edge with one budgeted public IPv4 address. Run Pangolin (with Gerbil) for public reverse-proxy and outbound Newt tunnels, and Headscale as the self-hosted coordination server for compatible Tailscale clients on private devices.

Cloudflare remains optional rather than a required part of the network path. Home services keep zero inbound WAN ports.

## Consequences

- Broad compatibility for tunnel and private-mesh connectivity.
- A known public IPv4 charge of roughly $3.65 per average month must be represented in the cost model and AWS Budgets.
- Two networking systems must be operated with clear responsibilities: Pangolin for public application routing, Headscale for private mesh connectivity.
- Internal DNS, Caddy and Authelia complement rather than duplicate those responsibilities.

## Alternatives considered

- **IPv6-only EC2:** removes IPv4 cost but risks client and tunnel compatibility.
- **Cloudflare proxy for everything:** unsuitable for the required UDP and coordination protocols.
- **Pangolin only with no Headscale:** fewer systems but weaker private mesh and administrative access story.
- **Tailscale SaaS coordination:** simpler operation but conflicts with the self-hosted objective.
