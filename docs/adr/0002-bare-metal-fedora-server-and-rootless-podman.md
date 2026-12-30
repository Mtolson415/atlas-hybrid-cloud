# ADR-0002: Bare-metal Fedora Server with rootless Podman

- Status: Accepted
- Date: 2026-12-30

## Context

The original design used Proxmox with separate VMs for Wazuh and container workloads. The finalized split removes heavy AI processing and defers full Wazuh, leaving lightweight always-on infrastructure. The Acer has only two physical CPU cores, 24 GB RAM and two drives.

## Decision

Run **Fedora Server directly on the Acer** with SELinux enforcing and systemd-managed **rootless Podman** containers using Quadlets. Do not deploy a hypervisor in the initial architecture.

Use rootless Podman wherever technically feasible. Document narrowly scoped host-native exceptions for low ports, TUN devices, storage mounts or other privileged requirements rather than granting broad container privileges.

## Consequences

- Less memory and CPU overhead than a hypervisor plus VMs.
- Fewer layers to patch and a direct path to RHCSA-relevant skills.
- Rootless networking, low-port binding, SELinux labeling and boot ordering require explicit design.
- Acer rebuild and rollback procedures must be codified as Ansible and bootstrap documentation.

## Alternatives considered

- **Proxmox with VMs:** stronger isolation but unacceptable overhead and complexity for the revised workload.
- **Debian Stable:** lower maintenance cadence but weaker alignment with the existing Fedora, SELinux and Podman environment.
- **Fedora CoreOS:** strong immutable/container story but more constrained for host-level learning and customization.
