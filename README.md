# RoboShop EKS Platform

Terraform-managed AWS infrastructure and Kubernetes/Argo CD deployment definitions for the RoboShop microservices application.

## Architecture

- AWS infrastructure is provisioned in ordered Terraform layers under `terraform/`.
- Argo CD uses an App-of-Apps structure under `argocd/`.
- Catalogue and MongoDB are deployed from local Helm charts under `helm/`.
- Cart, Frontend, Payment, RabbitMQ, Redis, User and Debug are separate Argo CD Applications sourced from `kubernetes/<service>/`.
- Shipping is applied separately with `scripts/deploy-shipping.sh` after the RDS endpoint is published to SSM and the database is initialized.
- The frontend Service is ClusterIP. The existing NLB/TargetGroupBinding integration is maintained as an environment-specific adaptation in this repository.
- RDS is the active database endpoint for Shipping. The in-cluster MySQL manifest is retained for reference and is not part of the active RDS-backed deployment path.

## Trainer references

This repository follows the structure and service behavior of the trainer repositories:

- `daws-90s/roboshop-infra-eks-dev`
- `daws-90s/k8-roboshop`
- `daws-90s/argocd`
- `daws-90s/roboshop-helm`
- `daws-90s/workflows`

The trainer keeps application source and component CI callers in separate repositories. This repository contains the platform and deployment configuration; it does not contain all application source code.

## AWS account-specific configuration

Before any deployment, verify and configure:

- AWS account ID and region (configured region: `us-east-1`)
- Terraform state bucket: `dhanushgs7-roboshop-terraform-state-2026`
- ECR repository `roboshop/catalogue` is created by `terraform/21-cicd-tools/ecr.tf`; the CI caller must use the same repository name
- VPC, subnet and security-group SSM parameters
- ACM certificate ARN and DNS ownership/validation
- NLB target group ARN SSM parameter: `/roboshop/dev/frontend_target_group_arn`
- RDS endpoint and database initialization
- IAM permissions for Terraform, the runner and the AWS Load Balancer Controller

Do not reuse the trainer's AWS account ID, state bucket, hosted zone, certificate, target-group ARN or database endpoint.

## Terraform order

1. `terraform/bootstrap-state` (only if the state bucket does not already exist)
2. `terraform/00-vpc`
3. `terraform/10-sg`
4. `terraform/20-sg-rules`
5. `terraform/21-cicd-tools`
6. `terraform/30-eks`
7. `terraform/40-bastion`
8. `terraform/50-access-entries`
9. `terraform/51-acm` (only after the domain/certificate design is confirmed)
10. `terraform/60-frontend-alb` (directory name retained; current implementation creates an NLB)
11. `terraform/70-rds`

Each layer's remote-state inputs and outputs must be checked against the actual AWS account before use.

## Argo CD deployment model

Install Argo CD into the EKS cluster using the official installation procedure. Then apply `argocd/app-of-apps.yaml` once. The root Application creates child Applications from `argocd/applications/`.

Catalogue and MongoDB are Helm-managed. Do not also apply their raw manifests from `kubernetes/catalogue/` or `kubernetes/mongodb/`; doing so would create competing ownership.

Shipping is applied separately because its RDS endpoint is resolved from AWS SSM at deployment time. The helper renders the manifest and applies it; Argo CD does not manage Shipping in this design. The frontend TargetGroupBinding is also applied separately because its target group ARN is resolved from AWS SSM at deployment time:

```bash
./scripts/deploy-frontend-tgb.sh
```

The script requires AWS CLI credentials, kubectl context for the intended cluster, and envsubst. It is a deployment action; do not run it until the target cluster and parameter are verified.

## Shipping / RDS

Shipping expects the trainer application's database schema and application user. Initialize the RDS database using the trainer's documented sequence:

1. `schema.sql`
2. `app-user.sql`
3. `master-data.sql`

Use the AWS-managed RDS master secret for initialization. Do not commit database passwords. Configure `DB_HOST` to the destination RDS endpoint before deploying Shipping.

## Cost and safety

EKS control plane, EC2 nodes, NAT gateways, RDS, load balancers, EBS volumes and bastion resources can incur charges. The EC2 self-hosted runner is disabled by default because the Catalogue workflow uses GitHub-hosted runners. Review the AWS pricing and the Terraform plan before provisioning. This repository has not been deployed or runtime-tested as part of its preparation.

## Current limitations

- The trainer's Dispatch deployment is VM/systemd-based and has no corresponding Kubernetes manifest in the trainer's Kubernetes repository. Dispatch is not silently fabricated here.
- Application source remains in the trainer's component repositories. The reusable Catalogue CI workflow is in `.github/workflows/nodejs-eks-feature.yaml`; an example caller is in `docs/catalogue-workflow-caller.yml.example`. The other service pipelines remain in their component repositories and must be aligned to their language/build context.
- The current branch is a review branch. The Catalogue reusable workflow runs on GitHub-hosted runners and requires repository secrets `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `GH_PAT`, plus the repository variable `AWS_ACCOUNT_ID` in the calling component repository. Before merging, update Argo CD `targetRevision` values from `completion/trainer-aligned` to the intended permanent branch.
- Static code review is not a substitute for Terraform validation, Helm rendering, Kubernetes schema validation, CI execution or a deployment test.
