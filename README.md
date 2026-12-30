# Atlas — Personal Hybrid Cloud

Atlas is a privacy-first personal hybrid cloud built as a production-style infrastructure project. It combines an AWS public edge, an always-on Fedora Server at home running rootless Podman, and an on-demand local AI workstation.

The project is also a Solutions Architect portfolio: every deployed capability is expected to have requirements, architecture decisions, cost evidence, security controls, operational procedures and measured results.

> **Current status:** Phase 0 complete; Phase 1 discovery in progress. The architecture below is the target design. No production resources have been created or imported through Terraform yet. Evidence is added only after it is observed.

## Architecture at a glance

```mermaid
flowchart TB
    subgraph Internet["Public Internet"]
        Visitors["Public visitors"]
        Devices["Authorized personal devices"]
    end

    subgraph AWS["AWS · public edge and control plane"]
        R53["Route 53"]
        ACM["ACM"]
        CF["CloudFront"]
        S3["S3 · static site"]
        State["S3 · Terraform state and encrypted backups"]
        EC2["EC2 · dual-stack edge"]
        Pangolin["Pangolin + Gerbil"]
        Headscale["Headscale"]
        Budgets["Budgets · CloudTrail · monitoring"]
    end

    subgraph Home["Home network · OpenWrt"]
        Router["Firewall · VLANs · DHCP"]
        Acer["Acer · Fedora Server · rootless Podman"]
        Catalyst["Catalyst · Fedora Workstation"]
    end

    subgraph AcerStack["Always-on infrastructure"]
        Newt["Newt tunnel"]
        Edge["Caddy · Authelia · Pi-hole · Unbound"]
        Data["Nextcloud · Immich · Calibre · CouchDB"]
        Ops["Backups · monitoring · job queue · n8n"]
    end

    subgraph AI["On-demand compute"]
        Jophiel["Jophiel orchestration"]
        Metatron["Metatron intelligence"]
        Models["Local AI/ML workers"]
    end

    Visitors --> R53 --> CF --> S3
    R53 --> EC2
    EC2 --> Pangolin & Headscale & Budgets
    ACM --> CF
    EC2 --> State
    Devices --> Headscale
    Router --> Acer & Catalyst
    Newt -->|outbound tunnel| Pangolin
    Acer --> Newt & Edge & Data & Ops
    Catalyst --> Jophiel & Metatron & Models
    Acer <-->|private network| Catalyst
```

## Design principles

- **Infrastructure as code from day one.** Terraform owns AWS resources; Ansible and rootless Podman Quadlets own host configuration.
- **No inbound home WAN ports.** Home services reach the public edge through outbound tunnels or a private mesh.
- **Dual-stack AWS edge.** One public IPv4 address is budgeted for compatibility rather than designing around an IPv6-only edge.
- **Bare metal over a hypervisor.** The Acer runs Fedora Server directly with rootless Podman.
- **AI stays local.** Inference, semantic indexing and heavy processing run only on Catalyst; cloud AI fallback is prohibited.
- **Adopt before replacing.** Existing production website resources are imported into Terraform and reviewed before any change.
- **Evidence over claims.** Cost, restore, capacity and security evidence must be measured and documented before being presented as complete.

## Repository layout

```text
.
├── docs/
│   ├── adr/                 # Architecture Decision Records
│   └── architecture/        # Target architecture and diagrams
├── terraform/
│   ├── environments/
│   │   └── example/         # Sanitized, non-production Terraform baseline
│   └── modules/             # Reusable AWS modules (added as capabilities land)
├── ansible/                 # Host configuration (planned)
├── podman/                  # Rootless Quadlets and container conventions (planned)
├── tests/                   # Validation and policy tests (planned)
└── .github/workflows/       # Terraform formatting and validation
```

## Terraform baseline

The `example` environment contains the provider and version baseline only. Production environment configuration, remote state settings and account-specific values remain in the private operational repository.

Requirements: Terraform 1.17.x (CI pins 1.17.3).

```bash
cd terraform/environments/example
terraform init -backend=false
terraform validate
```

No AWS credentials are required for offline validation.

## Roadmap

| Phase | Outcome | Status |
|---|---|---|
| P0 | Export source architecture, bootstrap repositories, install Terraform/AWS tooling/MCP servers | Complete |
| P1 | AWS read-only inventory, current-state diagrams, initial ADRs, cost guardrails | In progress — inventory and ADRs complete; cost guardrails and network discovery pending |
| P2 | Terraform remote state, IAM/SSO access model and adoption of existing website resources | Planned |
| P3 | Fedora Server + rootless Podman foundation on the Acer | Planned |
| P4 | Pangolin, Headscale, Newt and private access MVP | Planned |
| P5 | Identity, Vaultwarden, backups, monitoring and first restore drill | Planned |
| P6 | Personal-cloud service waves with capacity and rollback gates | Planned |
| P7 | Portfolio case study, benchmarks, cost actuals and walkthrough | Planned |

## Toolchain

| Tool | Installed state |
|---|---|
| Terraform | 1.17.3 |
| AWS CLI | 2.44.10 |
| Ansible | ansible-core 2.21.7 with Ansible community 14.7.0 |
| AWS MCP | Official managed AWS MCP Server via `mcp-proxy-for-aws-cli` 2.0.3 |
| Terraform MCP | HashiCorp `terraform-mcp-server` 1.4.1 in rootless Podman |

See the [sanitized AWS current-state inventory](./docs/aws/current-state.md) for the first discovery results.

## Public and private boundary

- **This repository** contains reusable Terraform, sanitized configuration, architecture decisions, runbooks and engineering evidence suitable for publication.
- **Private operational configuration** — live account mappings, inventory, backend settings, raw source material and encrypted secret references — stays in the private `atlas-infrastructure` repository.
- Secrets, Terraform state, private keys, account IDs, public IP addresses and raw personal data are never committed here.
