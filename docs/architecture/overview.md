# Atlas target architecture

> Status: target design, not yet deployed or validated. This document is sanitized for public presentation.

## Context

Atlas is a personal hybrid cloud that provides always-on private services from home, a controlled public edge in AWS, and on-demand AI/ML compute on a local workstation. It is deliberately designed around constrained hardware, clear trust boundaries, observable costs and reproducible infrastructure.

## Requirements and constraints

| Area | Requirement or constraint |
|---|---|
| Availability | DNS, authentication, remote access and private data must remain available while the AI workstation is asleep |
| Privacy | Sensitive knowledge and AI processing stay local; no automatic cloud AI fallback |
| Network | No inbound home WAN ports; public services terminate at the AWS edge |
| Cost | AWS recurring cost is budgeted and monitored; one dual-stack public IPv4 address is accepted |
| Hardware | The Acer has 2 cores / 4 threads, 24 GB RAM, a 256 GB NVMe and a 1 TB HDD |
| Operations | Fedora Server, SELinux, rootless Podman, systemd Quadlets and infrastructure as code |
| Resilience | Encrypted backups and tested restores are required before claiming a service is complete |

## Trust boundaries

```mermaid
flowchart TB
    WAN["Untrusted internet"]

    subgraph AWSEdge["AWS public edge"]
        CF["CloudFront + S3"]
        Edge["EC2: Pangolin + Headscale + CrowdSec"]
    end

    subgraph HomeLAN["Home LAN"]
        FW["OpenWrt firewall and VLAN policy"]
        Acer["Acer: always-on private cloud"]
        Catalyst["Catalyst: on-demand AI compute"]
    end

    WAN --> CF
    WAN --> Edge
    FW --> Acer
    FW --> Catalyst
    Acer -->|outbound Newt tunnel| Edge
    Edge -->|private mesh and reverse proxy policy| Acer
    Catalyst <-->|private mesh and local network| Acer
```

- Only explicitly approved HTTP(S) resources are exposed through the public edge.
- Personal cloud services are reachable through the private mesh or authenticated reverse-proxy resources, not public security-group openings at home.
- Administrative access should use SSO, MFA and short-lived credentials.

## Workload placement

| Tier | Host | Responsibilities |
|---|---|---|
| Public edge | AWS | Route 53, ACM, CloudFront, S3 static site, dual-stack EC2 running Pangolin, Newt tunnel termination, Headscale, CrowdSec, cost and audit controls |
| Always-on infrastructure | Acer · Fedora Server · rootless Podman | Newt, Caddy, Authelia, Pi-hole, Unbound, Vaultwarden, CouchDB/LiveSync, Nextcloud, Immich, Jellyfin, Calibre-Web, ntfy, Uptime Kuma, Restic, n8n, persistent job queue |
| On-demand intelligence | Catalyst · Fedora Workstation · local containers | Jophiel orchestration, Metatron semantic indexing and API, local models, Whisper, document processing, batch AI workers |
| Network | OpenWrt | VLAN segmentation, DHCP, DNS advertisement, inter-VLAN firewall policy and logging |

## Key decisions

- [ADR-0001](../adr/0001-standalone-atlas-project-and-repository-model.md): standalone Atlas identity with public IaC and private operations.
- [ADR-0002](../adr/0002-bare-metal-fedora-server-and-rootless-podman.md): bare-metal Fedora Server with rootless Podman, no Proxmox.
- [ADR-0003](../adr/0003-dual-stack-aws-edge-with-pangolin-and-headscale.md): dual-stack AWS edge with Pangolin and Headscale, budgeted public IPv4.
- [ADR-0004](../adr/0004-ai-compute-locally-on-catalyst.md): AI/ML runs only on Catalyst with no cloud fallback.

## Open design work

- Read-only inventory of the existing AWS account and `miketolson.com` resources.
- OpenWrt, VLAN-capable switching/access-point and Acer hardware inventory.
- Network and service dependency map with ports, DNS names, storage mounts and trust boundaries.
- Cost model, RTO/RPO targets and observability design.
- Host-versus-rootless-Podman decisions for low ports, TUN devices and SELinux-sensitive workloads.
