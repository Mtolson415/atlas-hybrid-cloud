# AWS current state — 2026-12-30

Sanitized read-only inventory collected before Terraform adoption. Account identifiers, resource IDs, bucket names, certificate ARNs and DNS validation values are intentionally omitted.

## Existing production website

The only deployed workload is the existing `miketolson.com` static website in `us-east-1`.

| Service | Observed state |
|---|---|
| Route 53 | One public hosted zone for `miketolson.com`; apex A and AAAA aliases point to CloudFront; standard NS/SOA records and one ACM DNS validation record; five records total |
| ACM | One issued Amazon-issued RSA-2048 certificate in `us-east-1` covering `miketolson.com` and `*.miketolson.com`; DNS validated; in use by CloudFront |
| CloudFront | One deployed distribution; custom domain alias; Origin Access Control to the S3 origin; `index.html` default root; HTTPS redirect; compression; HTTP/2; IPv6 enabled; TLS 1.2 minimum; PriceClass 100 |
| S3 | One bucket in `us-east-1`; versioning enabled; SSE-S3 default encryption; all public-access-block settings enabled; bucket-owner-enforced ownership; no static website hosting configuration; no lifecycle rules |
| Edge protections | CloudFront access logging disabled; no AWS WAF association; no cache behaviors or edge functions |

## Other compute and data services

Across all 17 enabled commercial Regions:

- No EC2 instances, EBS volumes, Elastic IPs, NAT gateways or load balancers.
- No RDS databases, Lambda functions, DynamoDB tables, ECS clusters or EKS clusters.
- No additional S3 buckets.

Atlas edge compute, remote Terraform state and backup storage do not exist yet.

## Governance and security findings

| Finding | Current state | Planned treatment |
|---|---|---|
| Cost guardrail | No AWS Budgets configured | Add baseline budgets and alerts before creating paid resources |
| API audit trail | No CloudTrail trails configured | Add an organization/account trail with protected log storage |
| Administrative identity | Human administrator uses an IAM user with `AdministratorAccess` and MFA; one active long-lived access key exists | Remove the access key if unused; move toward short-lived role or IAM Identity Center credentials |
| Machine identity | Read-only IAM user exists with no access keys | Replace with a scoped role when automation needs access |
| Password policy | No account password policy configured | Define one before relying on IAM user passwords |
| Edge logging | CloudFront access logging disabled | Enable logging to a dedicated, lifecycle-managed bucket |
| WAF | Not attached | Record a risk decision; static content has a small attack surface but WAF-managed rules can be evaluated |
| S3 lifecycle | No lifecycle rules | Add lifecycle and retention policy for logs and backups as applicable |
| Tags | Website bucket is tagged `ManagedBy=Manual` | Normalize through Terraform default tags |

## Adoption principles

1. Import existing Route 53, ACM, CloudFront and S3 resources; do not recreate them.
2. Protect production resources with Terraform `prevent_destroy` lifecycles.
3. Do not change name servers, SOA, ACM validation records or unrelated DNS records.
4. Add missing controls as separate, reviewed changes.
5. Create budgets and audit logging before creating new billable infrastructure.
