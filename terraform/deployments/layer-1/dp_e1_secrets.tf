# -------------------------------------------------------------------------------------
#
# Copyright (c) 2025, WSO2 LLC. (http://www.wso2.com). All Rights Reserved.
#
# This software is the property of WSO2 LLC. and its suppliers, if any.
# Dissemination of any information or reproduction of any material contained
# herein in any form is strictly forbidden, unless permitted by WSO2 expressly.
# You may not alter or remove any copyright or other notice from copies of this content.
#
# --------------------------------------------------------------------------------------

module "dp-e1-rate-limiter-elasticache-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 16
  special         = true
}

module "dp-e1-opensearch-efs-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 16
  special         = true
}

module "dp-e1-grafana-opensearch-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 15
  special         = false
}

module "dp-e1-grafana-admin-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 15
  special         = false
}

module "dp-e1-cloudwatch-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.dp-e1-cloud-watch-iam-user.cloudwatch_reader_user_iam_user_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-redis-s3-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.dp-e1-redis-s3-bucket-iam-user.iam_user_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-global-adapter-private-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "ga-private-key"])
  secret_string                   = module.global-adapter-certs.private_key
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-global-adapter-public-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "ga-public-key"])
  secret_string                   = module.global-adapter-certs.public_cert
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "rate-limiter-password"])
  secret_string           = module.dp-e1-rate-limiter-elasticache-password.password
  access_principals       = [module.dp-e1-choreo-apim-iam-role.iam_role_arn, module.dp-e1-mizzen-agent-iam-role.iam_role_arn, module.dp-e1-choreo-nginx-iam-role.iam_role_arn, module.dp-e1-system-secrets.service_account_iam_role_arns["redis/redis"]]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-mg-certs" {
  source               = "./modules/common-terraform-modules/modules/tls/Self-Signed-Cert-Key-Pair-RSA"
  private_key_rsa_bits = 2048
  subject = {
    common_name         = "localhost"
    country             = "US"
    province            = "CA"
    locality            = "Mountain View"
    organization        = "WSO2"
    organizational_unit = "WSO2 Inc"
  }
  dns_names             = ["enforcer", "adapter", "router", "localhost"]
  allowed_uses          = ["any_extended"]
  validity_period_hours = 262800
  early_renewal_hours   = 720
}

module "dp-e1-mg-certs-private-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "mg-certs-private-key"])
  secret_string           = module.dp-e1-mg-certs.private_key
  access_principals       = [module.dp-e1-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-mg-certs-public-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "mg-certs-public-key"])
  secret_string                   = module.dp-e1-mg-certs.public_cert
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-certs" {
  source               = "./modules/common-terraform-modules/modules/tls/Self-Signed-Cert-Key-Pair-RSA"
  private_key_rsa_bits = 2048
  subject = {
    common_name         = "localhost"
    country             = "US"
    province            = "CA"
    locality            = "Mountain View"
    organization        = "WSO2"
    organizational_unit = "WSO2 Inc"
  }
  dns_names             = ["rate-limiter", "choreo-connect"]
  allowed_uses          = ["any_extended"]
  validity_period_hours = 262800
  early_renewal_hours   = 720
}

module "dp-e1-rate-limiter-private-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "rate-limiter-certs-private-key"])
  secret_string           = module.dp-e1-rate-limiter-certs.private_key
  access_principals       = [module.dp-e1-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-public-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "rate-limiter-certs-public-key"])
  secret_string           = module.dp-e1-rate-limiter-certs.public_cert
  access_principals       = [module.dp-e1-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-analytics-auth-token-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "analytics-auth-key"])
  secret_string           = var.dp_e1_analytics_auth_token
  access_principals       = [module.dp-e1-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-global-adapter-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "ga-password"])
  secret_string           = var.global_adapter_password_secret
  access_principals       = [module.dp-e1-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-tm-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 10
}

module "dp-e1-tm-password-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "tm-password"])
  secret_string                   = module.dp-e1-tm-password.password
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-wso2-carbon-certs" {
  source               = "./modules/common-terraform-modules/modules/tls/Self-Signed-Cert-Key-Pair-RSA"
  private_key_rsa_bits = 2048
  subject = {
    common_name         = "localhost"
    country             = "US"
    province            = "CA"
    locality            = "Mountain View"
    organization        = "WSO2"
    organizational_unit = "WSO2 Inc"
  }
  dns_names             = ["choreo-eventhub-service", "choreo-eventhub-1-service", "choreo-eventhub-3-service", "choreo-tm-1-service", "choreo-tm-2-service"]
  allowed_uses          = ["any_extended"]
  validity_period_hours = 262800
  early_renewal_hours   = 720
}

module "dp-e1-wso2-carbon-certs-private-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "wso2-carbon-certs-private-key"])
  secret_string                   = module.dp-e1-wso2-carbon-certs.private_key
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-wso2-carbon-certs-public-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "wso2-carbon-certs-public-key"])
  secret_string                   = module.dp-e1-wso2-carbon-certs.public_cert
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-secret-manager-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.dp-e1-secret-manager-iam-user.secret_manager_iam_user_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-secret-manager-iam-user-access-key-id-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "secret-manager-iam-user-access-key-id"])
  secret_string           = module.dp-e1-secret-manager-iam-user-access-key.access_key_id
  access_principals       = [module.dp-e1-kv-resolver-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-secret-manager-iam-user-secret-access-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "secret-manager-iam-user-secret-access-key"])
  secret_string           = module.dp-e1-secret-manager-iam-user-access-key.secret_access_key
  access_principals       = [module.dp-e1-kv-resolver-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-secret-manager-region-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "secret-manager-region"])
  secret_string           = var.region
  access_principals       = [module.dp-e1-kv-resolver-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-flux-system-ssh-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "flux-ssh-key"])
  secret_string           = module.flux-ssh-key-pair.private_key
  access_principals       = [module.dp-e1-flux-source-controller-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-flux-system-known-hosts-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "flux-known-hosts"])
  secret_string           = var.flux_known_hosts
  access_principals       = [module.dp-e1-flux-source-controller-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-flux-system-notification-webhook-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "flux-notification-webhook"])
  secret_string           = var.flux_google_chat_notification_group_webhook
  access_principals       = [module.dp-e1-flux-notif-controller-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-ecr-iam-user-access-key-id-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, local.dp_e1_eks_application, "ecr-iam-user-access-key-id"])
  secret_string                   = module.ecr-iam-user-access-key.access_key_id
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-ecr-iam-user-secret-access-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, local.dp_e1_eks_application, "ecr-iam-user-secret-access-key"])
  secret_string                   = module.ecr-iam-user-access-key.secret_access_key
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-cloudwatch-reader-iam-user-access-key-id-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, local.dp_e1_eks_application, "cloudwatch-reader-user-access-key-id"])
  secret_string                   = module.dp-e1-cloudwatch-iam-user-access-key.access_key_id
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-cloudwatch-reader-iam-user-secret-access-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, local.dp_e1_eks_application, "cloudwatch-reader-secret-access-key"])
  secret_string           = module.dp-e1-cloudwatch-iam-user-access-key.secret_access_key
  access_principals       = [module.dp-e1-logging-api-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
}

module "dp-e1-opensearch-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, local.dp_e1_eks_application, "opensearch-password"])
  secret_string           = module.dp-e1-opensearch-password.password
  access_principals       = [module.dp-e1-logging-api-iam-role.iam_role_arn, module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-fluentbit-iam-role.iam_role_arn, module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.dp-e1-opensearch-iam-user.iam_user_name
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-iam-user-access-key-id-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "opensearch-s3-access-key-id"])
  secret_string           = module.dp-e1-opensearch-iam-user-access-key.access_key_id
  access_principals       = [module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-iam-user-secret-access-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "opensearch-s3-secret-access-key"])
  secret_string           = module.dp-e1-opensearch-iam-user-access-key.secret_access_key
  access_principals       = [module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-admin-username" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "opensearch-admin-username"])
  secret_string           = "admin"
  access_principals       = [module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn, module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-fluentbit-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-logging-api-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e1-opensearch-logging-api-user-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "opensearch-logging-api-user-password"])
  secret_string           = module.dp-e1-opensearch-logging-api-user-password.password
  access_principals       = [module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-logging-api-iam-role.iam_role_arn, module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-fluent-bit-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e1-fluent-bit-user-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "fluent-bit-user-password"])
  secret_string           = module.dp-e1-fluent-bit-user-password.password
  access_principals       = [module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-fluentbit-iam-role.iam_role_arn, module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e1
  }
}

# Redis
module "dp-e1-redis-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 16
  special         = true
}

module "dp-e1-redis-user-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "redis-user-password"])
  secret_string           = module.dp-e1-redis-user-password.password
  access_principals       = [module.dp-e1-system-secrets.service_account_iam_role_arns["redis/redis"]]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e1
  }
}

# App-dev STS secret
module "dp-e1-app-dev-sts-redis-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 16
  special         = true
}
module "dp-e1-app-dev-sts-client-secret-encryption-key" {
  source = "./modules/common-terraform-modules/modules/random/Random-Hex-String"
  length = 16
}

module "dp-e1-opensearch-log-enricher-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e1-opensearch-log-enricher-user-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "opensearch-log-enricher-user-password"])
  secret_string           = module.dp-e1-opensearch-log-enricher-user-password.password
  access_principals       = [module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e1
  }
}

# Alerting API secrets
module "dp-e1-alerting-api-opensearch-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e1-alerting-api-redis-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e1-alerting-api-opensearch-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "obs-opensearch-dp-alerting-api-user-password"])
  secret_string           = module.dp-e1-alerting-api-opensearch-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-alerting-api-iam-role.iam_role_arn, module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-alerting-api-redis-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "obs-redisdb-dp-alerting-api-user-password"])
  secret_string           = module.dp-e1-alerting-api-redis-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-alerting-api-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

# RCA service secrets
module "dp-e1-rca-service-opensearch-password" {
  source           = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length  = 30
  special          = true
  override_special = "!@#$%^&*()_+-="
}

module "dp-e1-rca-service-opensearch-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "obs-opensearch-rca-service-user-password"])
  secret_string           = module.dp-e1-rca-service-opensearch-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-rca-service-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

# Grafana secrets
module "dp-e1-grafana-admin-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "obs-grafana-admin-password"])
  secret_string           = module.dp-e1-grafana-admin-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-grafana-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-grafana-opensearch-user-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "obs-grafana-opensearch-user-password"])
  secret_string           = module.dp-e1-grafana-opensearch-user-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-grafana-iam-role.iam_role_arn, module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

# Cost optimizer secrets
module "dp-e1-cost-optimizer-redis-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e1-cost-optimizer-redis-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "ai-redisdb-dp-cost-optimizer-user-password"])
  secret_string           = module.dp-e1-cost-optimizer-redis-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-cost-optimizer-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

## APK
# APK Rate Limiter secrets

module "dp-e1-apk-rate-limiter-redis-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e1-apk-rate-limiter-redis-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apkRatelimiterRedisCredentials"])
  secret_string           = join(":", ["apk_rate_limit_user", module.dp-e1-apk-rate-limiter-redis-password.password])
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-apk-server-key-store-private-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apkServerKeyStorePrivateKey"])
  secret_string           = base64decode(var.dp_e1_apk_server_key_store_pvt_key)
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-apk-server-key-store-certificate-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apkServerKeyStoreCertificate"])
  secret_string           = base64decode(var.dp_e1_apk_server_key_store_certificate)
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-apk-enforcer-jwks-key-store-private-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apkEnforcerJWKSKeyStorePrivateKey"])
  secret_string           = base64decode(var.dp_e1_apk_enforcer_jwks_key_store_pvt_key)
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-apk-enforcer-jwks-key-store-certificate-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apkEnforcerJWKSKeyStoreCertificate"])
  secret_string           = base64decode(var.dp_e1_apk_enforcer_jwks_key_store_certificate)
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-apk-system-api-listener-key-store-private-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apkSystemAPIListenerKeyStorePrivateKey"])
  secret_string           = base64decode(var.dp_e1_apk_system_api_listener_key_store_pvt_key)
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-apk-system-api-listener-key-store-certificate-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apkSystemAPIListenerKeyStoreCertificate"])
  secret_string           = base64decode(var.dp_e1_apk_system_api_listener_key_store_certificate)
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

# Choreo API Manager internal intermediate CA asymmetric key pair
module "dp-e1-apim-internal-intermediate-ca-certificate-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "apimInternalIntermediateCACertificate"])
  secret_string           = base64decode(var.choreo_apim_internal_pki_certificate_issuer_certificate)
  recovery_window_in_days = 0
  access_principals       = [module.dp-e1-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-system-secrets" {
  source                     = "./modules/aws-terraform-modules/modules/aws/Secrets-Manager-K8s-Secrets"
  secrets                    = local.choreo_system_secrets_dp_e1
  secret_access_bindings     = local.choreo_system_secret_access_bindings_dp_e1
  aws_account_id             = data.aws_caller_identity.dpe1.account_id
  oidc_provider_url          = module.dp-e1-eks-cluster.oidc_provider_url
  shortened_application_name = var.dp_e1_environment_name
  shortened_environment_name = var.shorthand_client_name
  shortened_region_name      = "use1"
  shortened_project_name     = var.project
  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-redis-user-access-list" {
  source                  = "git::https://github.com/wso2/aws-terraform-modules.git//modules/aws/Secret-Manager-Secret?ref=v1.14.2"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "redis-user-access-list"])
  secret_string           = join("", ["user cost_optimizer_user on >", module.dp-e1-cost-optimizer-redis-password.password, " ~cost-optimizer:* +@all -@dangerous -@admin"])
  access_principals       = [module.dp-e1-cost-optimizer-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-redis-s3-iam-user-access-key-id-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "redis-s3-iam-user-access-key-id"])
  secret_string                   = module.dp-e1-redis-s3-iam-user-access-key.access_key_id
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-redis-s3-iam-user-access-secret-access-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "redis-s3-iam-user-access-secret-access-key-secret"])
  secret_string                   = module.dp-e1-redis-s3-iam-user-access-key.secret_access_key
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-obs-opensearch-dp-insights-api-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = false
}

module "dp-e1-obs-opensearch-dp-insights-api-user-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "obs-opensearch-dp-insights-api-user-password"])
  secret_string           = module.dp-e1-obs-opensearch-dp-insights-api-user-password.password
  access_principals       = [module.dp-e1-insights-query-api-iam-role.iam_role_arn, module.dp-e1-opensearch-iam-role.iam_role_arn, module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e1
  }
}
