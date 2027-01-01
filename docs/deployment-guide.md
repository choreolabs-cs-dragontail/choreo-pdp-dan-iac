# Deployment guide

This guide covers deploying the AWS infrastructure for a Choreo Private Data Plane (PDP) with the Terraform in this repository (layer 1). Installing the PDP and its cluster add-ons on the EKS cluster is a separate step and is not covered here.

## 1. Architecture

The PDP uses three AWS accounts in one AWS Organization, in a single region with two Availability Zones:

| Account | Role | In this repository |
|---|---|---|
| Hub | Shared networking for all environments: VPC, internet gateway, NAT gateways, Network Firewall, Transit Gateway, bastion hosts, ECR, and the load balancer controller IAM roles (the API load balancers are created in the Hub) | Deployed |
| Non-Production | One EKS cluster hosting the non-production environments, with ElastiCache, VPC endpoints, S3 backup buckets, Secrets Manager secrets and monitoring | Deployed |
| Production | One EKS cluster for production | Deferred: files in `terraform/deployments/layer-1/prod-deferred/` |

The environment VPCs connect to the Hub through the Transit Gateway, which the Hub shares with them through AWS RAM. Each environment has its own Transit Gateway route table with a default route to the Hub, so environments cannot reach each other directly. All internet traffic enters and leaves through the Hub and its Network Firewall. Backups (S3 buckets, ECR replica) are kept in a secondary region.

## 2. Prerequisites

**Accounts and organization**
- Hub and environment accounts in the same AWS Organization, with resource sharing with AWS Organizations enabled in AWS RAM (the Transit Gateway share relies on it).
- Organization guardrails (service control policies, permission boundaries) must allow: creating IAM roles, policies, identity providers and service-linked roles; an internet gateway, public subnets, Elastic IPs and internet-facing load balancers in the Hub; and the RAM share from the Hub to the environment accounts.

**Access**
- An AWS CLI profile per account that reaches a deployment role in it. With cross-account access, each profile assumes the role (`role_arn`, `source_profile`, and `external_id` if required) in `~/.aws/config`.
- The deployment role needs administrator-level access while the infrastructure is built: the code creates many IAM roles, policies and identity providers. It can be narrowed after the first installation.
- Terraform cannot prompt for an MFA code. Complete MFA when signing in to the source account (for example through SSO) before running it.
- Sessions that assume a role from another role are limited to 1 hour. Credentials are refreshed automatically while the source session is valid; confirm this on a long apply.

**Service quotas (primary region)**
- On-demand standard EC2 vCPUs in each environment account, enough for the node groups at their maximum size plus headroom.
- Elastic IP addresses in the Hub account (at least 2 for the NAT gateways).

**Tools** on the machine that runs the deployment: Terraform 1.11 or later, AWS CLI v2, git and yq (version 4).

**Terraform state bucket** in the Hub account: versioning and default encryption on, all public access blocked, and replication to the secondary region. State locking uses the S3 lock file (`use_lockfile`).

## 3. Configuration

### 3.1 Placeholders

Replace every `CHANGE-ME-*` value before the first run:

```bash
grep -rn CHANGE-ME terraform/
```

| Placeholder | Where | Value |
|---|---|---|
| `CHANGE-ME-tfstate-bucket` | `terraform/deployments/layer-1/versions.tf` (backend) | Name of the state bucket. The backend `region` is the bucket's region. Backend blocks cannot read variables, so these are written directly |
| `CHANGE-ME-hub-profile`, `CHANGE-ME-hub-account-id` | same backend block | The Hub profile and 12-digit Hub account ID (same values as in the configuration file). Terraform refuses to read or write the state in any other account |
| `CHANGE-ME-hub-profile`, `CHANGE-ME-nonprod-profile` | `terraform/conf/choreo.layer1.conf.tfvars` | AWS CLI profiles for the Hub and Non-Production accounts |
| `CHANGE-ME-hub-account-id`, `CHANGE-ME-nonprod-account-id` | same file (`hub_account_id`, `dp_e1_account_id`) | 12-digit account IDs. Each AWS provider refuses to run if its profile resolves to a different account (`allowed_account_ids`), so a wrong or leftover profile stops Terraform before any change |
| `CHANGE-ME-org-uuid`, `CHANGE-ME-org-handle` | same file | Choreo organization UUID and handle. The UUID also names the ECR repository |
| `CHANGE-ME-ssh-source-cidr` | same file (`bastion_access_security_group_rules`) | Address range allowed to reach the bastion over SSH |
| `CHANGE-ME-flux-configs-*` | same file | Git repository, branch and path of the cluster's Flux configuration |

Other values in the same file to check: `shorthand_client_name` (used in resource names, the state key and default domains; keep it on its own line, as `env-create.sh` reads it from the file), `region` and `secondary_region`, the DNS zone names (`dp_e1_*_dns_zone_name`), the node group sizes, and `default_tags`.

### 3.2 Network ranges

The configuration needs one base range per VPC. All subnets and fixed addresses are derived from them:

| Base range | Size | Subnets and addresses derived from it |
|---|---|---|
| Hub VPC (`hub_vpc_cidr_block`) | /23 | Transit Gateway attachment (2 x /28), firewall (2 x /28), protected / load balancer (2 x /26), VPC endpoints (2 x /27), bastion (/28 and its fixed IP) |
| Environment VPC (`dp_e1_vpc_cidr_block`) | /22 | VPC endpoints (2 x /26), Transit Gateway attachment (2 x /28), ElastiCache (2 x /28), EKS (2 x /24), internal load balancer (2 x /26 and the fixed load balancer target IPs) |
| Environment secondary range (`dp_e1_additional_vpc_cidr_block`) | /22 | Additional EKS subnets (2 x /24) |
| Kubernetes service range (`dp_e1_eks_service_ipv4_cidr`) | /16 | In-cluster service addresses; not routed |

The ranges must not overlap each other, any other VPC attached to the Transit Gateway, or any network the PDP needs to reach. When a base range changes, recalculate every subnet and fixed IP derived from it (the load balancer target IPs sit inside the internal load balancer subnets of their Availability Zone).

### 3.3 Secrets file

Create `terraform/conf/choreo.layer1.conf.secrets.tfvars` from `choreo.layer1.conf.secrets.tfvars.sample` and fill in the values (certificates and keys base64-encoded). The file is ignored by git and must never be committed.

## 4. Review before applying

Some settings are marked for review in the code. Resolve each one before the first apply:

```bash
grep -rn "REVIEW BEFORE APPLYING" terraform/
```

They cover the Kubernetes versions of the control plane and node groups, the node group schedule, the Network Firewall rules (which pass all traffic until restricted), the number of Availability Zones for the VPC endpoints, and Prometheus backups.

## 5. Deploy

From the repository root:

```bash
# 1. Check each profile resolves to the right account
aws sts get-caller-identity --profile <hub profile>
aws sts get-caller-identity --profile <non-production profile>

# 2. Fetch modules, initialise the backend, validate and plan (no changes made)
bash env-create.sh -i -p -l 1 -c terraform/conf/choreo.layer1.conf.tfvars

# 3. Apply (shows the plan and waits for approval)
bash env-create.sh -l 1 -c terraform/conf/choreo.layer1.conf.tfvars
```

On the first `init`, confirm the state is empty before planning. Review the plan: every resource must be in the expected account, and no Production resources should appear.

`env-create.sh` flags: `-c` configuration file (required), `-l` layer number, `-i` fetch modules and run `terraform init`, `-p` plan only, `-a` apply without approval (not recommended), `-h` help.

Terraform writes the layer outputs to `outputs/output_1.json`. They include sensitive values (generated passwords, access keys): handle them as secrets and do not commit them.

**Verify:** the apply completes without errors; the VPCs, Transit Gateway attachments and route tables exist; the EKS cluster is active and its node groups reach the Active state; the bastion host is running and reachable.

## 6. Bastion access

The bastion host runs in a private subnet in the Hub with no public IP address. It is reached through AWS Systems Manager Session Manager; `scripts/onboard-users.sh` gives named users Session Manager access, using the files in `templates/`. The EKS API endpoint is private and is reached from the bastion host, which can only route to its own environment's VPC.

## 7. Adding Production

Production files are kept in `terraform/deployments/layer-1/prod-deferred/`, and the Production parts of shared files are commented out and marked `PROD-DEFERRED`:

```bash
grep -rn PROD-DEFERRED terraform/
```

Read `prod-deferred/README.md` first. Decide whether Production shares this state or gets its own layer before it is first applied, and fix the known Production issues listed there.

## 8. Removing the environment

First remove the load balancers and volumes created from inside the cluster and uninstall the cluster add-ons; otherwise AWS resources are left behind and the VPCs cannot be deleted. Then:

```bash
bash env-destroy.sh -i -l 1 -c terraform/conf/choreo.layer1.conf.tfvars
```

`env-destroy.sh` flags: `-c` configuration file (required), `-l` layer number, `-i` fetch modules and run `terraform init` (needed on a fresh checkout), `-h` help. The script asks for confirmation before destroying.
