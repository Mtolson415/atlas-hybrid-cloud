# Terraform modules

Reusable, sanitized Atlas modules will be added here as capabilities are implemented and verified.

Planned module groups:

- `aws-budgets` — cost guardrails and alerts.
- `aws-edge` — dual-stack EC2 edge, networking, IAM and instance bootstrap.
- `aws-static-site` — Route 53, ACM, CloudFront and S3 for the existing website.
- `aws-state` — encrypted remote state bucket and lock support.
- `aws-observability` — CloudTrail, CloudWatch and operational alarms.

The private operational repository composes these modules for the live environment and pins them to a reviewed commit or tag.
