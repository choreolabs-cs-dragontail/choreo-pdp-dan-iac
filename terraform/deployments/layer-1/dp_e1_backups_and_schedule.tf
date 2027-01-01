# -------------------------------------------------------------------------------------
#
# Copyright (c) 2027, WSO2 LLC. (http://www.wso2.com). All Rights Reserved.
#
# This software is the property of WSO2 LLC. and its suppliers, if any.
# Dissemination of any information or reproduction of any material contained
# herein in any form is strictly forbidden, unless permitted by WSO2 expressly.
# You may not alter or remove any copyright or other notice from copies of this content.
#
# --------------------------------------------------------------------------------------

# Node group working-hours schedule (var.dp_e1_eks_node_schedule).
# The node group module ignores scaling_config changes after creation, so these actions and the
# cluster autoscaler can change the Auto Scaling group sizes without Terraform reverting them.
locals {
  dp_e1_scheduled_node_groups = var.dp_e1_eks_node_schedule.enabled ? {
    "np05" = module.dp-e1-eks-cluster-node-group-05.autoscaling_group_name
    "np06" = module.dp-e1-eks-cluster-node-group-06.autoscaling_group_name
  } : {}
}

resource "aws_autoscaling_schedule" "dp-e1-node-group-scale-up" {
  for_each               = local.dp_e1_scheduled_node_groups
  scheduled_action_name  = join("-", [var.dp_e1_environment_name, each.key, "scale-up"])
  autoscaling_group_name = each.value
  recurrence             = var.dp_e1_eks_node_schedule.scale_up_recurrence
  time_zone              = var.dp_e1_eks_node_schedule.time_zone
  min_size               = var.dp_e1_eks_default_nodepool_min_size
  max_size               = var.dp_e1_eks_default_nodepool_max_size
  desired_capacity       = var.dp_e1_eks_default_nodepool_desired_size

  provider = aws.dp-e1
}

resource "aws_autoscaling_schedule" "dp-e1-node-group-scale-down" {
  for_each               = local.dp_e1_scheduled_node_groups
  scheduled_action_name  = join("-", [var.dp_e1_environment_name, each.key, "scale-down"])
  autoscaling_group_name = each.value
  recurrence             = var.dp_e1_eks_node_schedule.scale_down_recurrence
  time_zone              = var.dp_e1_eks_node_schedule.time_zone
  min_size               = 0
  max_size               = 0
  desired_capacity       = 0

  provider = aws.dp-e1
}

# REVIEW BEFORE APPLYING: Prometheus backups are not provisioned (no bucket or IAM role). The pricing estimate assumes
# Prometheus backups in the backup region, kept 1 month. Confirm how Prometheus is backed up and add a bucket here if needed.

# Velero (cluster backups) bucket in the backup region. Backup retention (1 month) is set with the
# Velero backup TTL (720h), not S3 lifecycle rules, since Velero tracks its own objects.
module "dp-e1-velero-s3-bucket" {
  source                  = "./modules/aws-terraform-modules/modules/aws/S3-Account"
  project                 = var.project
  environment             = var.shorthand_client_name
  region                  = var.secondary_region
  application             = join("-", [var.dp_e1_environment_name, "velero"])
  tags                    = var.default_tags
  block_public_acls       = true
  restrict_public_buckets = true
  server_side_encryption = {
    algorithm = "AES256"
  }
  versioning_enabled = true

  providers = {
    aws = aws.dp-e1-region2
  }
}

module "dp-e1-velero-s3-iam-policy" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Policy"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [var.dp_e1_environment_name, "velero-s3"])
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Action" : [
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:ListBucketMultipartUploads",
          "s3:ListBucketVersions"
        ],
        "Effect" : "Allow",
        "Resource" : [
          module.dp-e1-velero-s3-bucket.s3_account_arn
        ]
      },
      {
        "Action" : [
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:PutObject",
          "s3:PutObjectTagging",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "${module.dp-e1-velero-s3-bucket.s3_account_arn}/*"
        ]
      },
      {
        "Action" : [
          "ec2:DescribeVolumes",
          "ec2:DescribeSnapshots",
          "ec2:CreateTags",
          "ec2:CreateVolume",
          "ec2:CreateSnapshot",
          "ec2:DeleteSnapshot"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "*"
        ]
      }
    ],
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

# Versioning is on for the backup buckets: expire old (noncurrent) object versions after 30 days,
# so data deleted by Velero / OpenSearch snapshot retention does not stay forever.
resource "aws_s3_bucket_lifecycle_configuration" "dp-e1-backup-buckets" {
  for_each = {
    "velero"     = module.dp-e1-velero-s3-bucket.s3_account_id
    "opensearch" = module.dp-e1-opensearch-s3-bucket.s3_account_id
  }
  bucket = each.value

  rule {
    id     = "expire-noncurrent-versions"
    status = "Enabled"
    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  provider = aws.dp-e1-region2
}
