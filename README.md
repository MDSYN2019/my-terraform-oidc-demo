# Terraform Basics: S3 "Hello World"

This tiny repo creates an S3 bucket with safe defaults (blocked public access, versioning, SSE-S3).

## Prereqs
- Terraform >= 1.6
- AWS CLI configured with a profile that **assumes** your admin role (e.g., `tf-admin`)

## Quickstart
```bash
terraform init
terraform plan
terraform apply -auto-approve
```

Outputs include a ready-to-click S3 Console URL.

Upload a test file:
```bash
aws s3 cp README.md s3://$(terraform output -raw bucket_name)/ --profile tf-admin
```

Tear down:
```bash
terraform destroy -auto-approve
```
