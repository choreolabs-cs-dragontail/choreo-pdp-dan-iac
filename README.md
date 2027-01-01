# choreo-pdp-dan-iac

Terraform for the Choreo Private Data Plane (PDP) infrastructure in DAN's AWS accounts. Phase 1 covers the **Hub** and **Non-Production** accounts in `eu-west-1`, with backups in `eu-central-1`. Production is deferred.

## What it creates

| Account | Main resources |
|---|---|
| Hub | VPC, internet gateway, NAT gateways, Network Firewall, Transit Gateway (shared to Non-Production through AWS RAM, per-environment route tables), bastion host, ECR repository (replicated to the backup region), load balancer controller IAM role for the Non-Production cluster |
| Non-Production | VPC with a secondary range, Transit Gateway attachment, EKS cluster and node groups, ElastiCache (Redis), Route 53 private zone, VPC endpoints, S3 buckets for backups and snapshots (backup region), Secrets Manager secrets, IAM roles for cluster components, CloudWatch alarms and SNS topics |

## Layout

```
env-create.sh                      Init, validate, plan and apply a layer
env-destroy.sh                     Destroy a layer
scripts/fetch_modules.sh           Fetches the module versions pinned in dependencies.yaml (called by the env scripts)
scripts/onboard-users.sh           Gives named users Session Manager access to the bastion (uses templates/)
terraform/conf/                    Layer 1 configuration and the secrets file sample
terraform/deployments/layer-1/     Layer 1 Terraform
terraform/deployments/layer-1/prod-deferred/   Production files, not loaded (see its README)
docs/deployment-guide.md           Deployment guide
```

Modules come from `github.com/wso2/aws-terraform-modules` and `github.com/wso2/common-terraform-modules`, pinned in `terraform/deployments/layer-1/dependencies.yaml`. Requires `terraform`, `aws`, `git` and `yq` (v4).

## Before the first apply

Full steps are in [docs/deployment-guide.md](docs/deployment-guide.md).

1. Create the state bucket in the Hub account (versioning and encryption on, replicated to `eu-central-1`) and set it in `terraform/deployments/layer-1/versions.tf`.
2. Replace every `CHANGE-ME-*` value: `grep -rn CHANGE-ME terraform/`.
3. Resolve every `REVIEW BEFORE APPLYING` note: `grep -rn "REVIEW BEFORE APPLYING" terraform/`.
4. If DAN's network ranges differ from the ones in the configuration, recalculate all subnets and fixed IPs from them.
5. Create `terraform/conf/choreo.layer1.conf.secrets.tfvars` from the `.sample` file. It is never committed.

## Deploy

```bash
# Init and plan only (no changes)
bash env-create.sh -i -p -l 1 -c terraform/conf/choreo.layer1.conf.tfvars

# Apply (shows the plan and asks for approval)
bash env-create.sh -l 1 -c terraform/conf/choreo.layer1.conf.tfvars
```

Terraform outputs are written to `outputs/output_1.json` (not committed).

## Production

Production (`dp-e2`) files are in `terraform/deployments/layer-1/prod-deferred/`. Prod parts of shared files are commented out and marked `PROD-DEFERRED` (`grep -rn PROD-DEFERRED terraform/`). See `prod-deferred/README.md` before adding Production.
