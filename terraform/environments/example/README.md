# Example environment

Sanitized Terraform baseline for the public Atlas repository. It configures the Terraform version, the AWS provider, default tags and input validation. It intentionally contains no production identifiers or mutation-capable resources yet.

```bash
terraform init -backend=false
terraform validate
```

To preview a plan against your own non-production AWS account:

```bash
cp terraform.tfvars.example terraform.tfvars
terraform plan
```

Never commit `terraform.tfvars`, state files or plan files. Live Atlas configuration, backend settings and resource adoption live in the private operational repository.
