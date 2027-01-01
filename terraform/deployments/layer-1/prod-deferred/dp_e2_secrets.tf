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

module "dp-e2-rate-limiter-elasticache-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 16
  special         = true
}

module "dp-e2-opensearch-efs-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 16
  special         = true
}

module "dp-e2-grafana-opensearch-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 15
  special         = false
}

module "dp-e2-grafana-admin-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 15
  special         = false
}

module "dp-e2-cloudwatch-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.dp-e2-cloud-watch-iam-user.cloudwatch_reader_user_iam_user_name

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-global-adapter-private-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "ga-private-key"])
  secret_string                   = module.global-adapter-certs.private_key
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-global-adapter-public-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "ga-public-key"])
  secret_string                   = module.global-adapter-certs.public_cert
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-rate-limiter-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "rate-limiter-password"])
  secret_string           = module.dp-e2-rate-limiter-elasticache-password.password
  access_principals       = [module.dp-e2-choreo-apim-iam-role.iam_role_arn, module.dp-e2-mizzen-agent-iam-role.iam_role_arn, module.dp-e2-choreo-nginx-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-mg-certs" {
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

module "dp-e2-mg-certs-private-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "mg-certs-private-key"])
  secret_string           = module.dp-e2-mg-certs.private_key
  access_principals       = [module.dp-e2-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-mg-certs-public-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "mg-certs-public-key"])
  secret_string                   = module.dp-e2-mg-certs.public_cert
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-rate-limiter-certs" {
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

module "dp-e2-rate-limiter-private-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "rate-limiter-certs-private-key"])
  secret_string           = module.dp-e2-rate-limiter-certs.private_key
  access_principals       = [module.dp-e2-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-rate-limiter-public-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "rate-limiter-certs-public-key"])
  secret_string           = module.dp-e2-rate-limiter-certs.public_cert
  access_principals       = [module.dp-e2-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-analytics-auth-token-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "analytics-auth-key"])
  secret_string           = var.dp_e2_analytics_auth_token
  access_principals       = [module.dp-e2-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-global-adapter-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "ga-password"])
  secret_string           = var.global_adapter_password_secret
  access_principals       = [module.dp-e2-choreo-apim-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-tm-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 10
}

module "dp-e2-tm-password-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "tm-password"])
  secret_string                   = module.dp-e2-tm-password.password
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-wso2-carbon-certs" {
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

module "dp-e2-wso2-carbon-certs-private-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "wso2-carbon-certs-private-key"])
  secret_string                   = module.dp-e2-wso2-carbon-certs.private_key
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-wso2-carbon-certs-public-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "wso2-carbon-certs-public-key"])
  secret_string                   = module.dp-e2-wso2-carbon-certs.public_cert
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-secret-manager-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.dp-e2-secret-manager-iam-user.secret_manager_iam_user_name

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-secret-manager-iam-user-access-key-id-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "secret-manager-iam-user-access-key-id"])
  secret_string           = module.dp-e2-secret-manager-iam-user-access-key.access_key_id
  access_principals       = [module.dp-e2-kv-resolver-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-secret-manager-iam-user-secret-access-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "secret-manager-iam-user-secret-access-key"])
  secret_string           = module.dp-e2-secret-manager-iam-user-access-key.secret_access_key
  access_principals       = [module.dp-e2-kv-resolver-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-secret-manager-region-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "secret-manager-region"])
  secret_string           = var.region
  access_principals       = [module.dp-e2-kv-resolver-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-flux-system-ssh-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "flux-ssh-key"])
  secret_string           = module.flux-ssh-key-pair.private_key
  access_principals       = [module.dp-e2-flux-source-controller-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-flux-system-known-hosts-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "flux-known-hosts"])
  secret_string           = var.flux_known_hosts
  access_principals       = [module.dp-e2-flux-source-controller-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-flux-system-notification-webhook-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "flux-notification-webhook"])
  secret_string           = var.flux_google_chat_notification_group_webhook
  access_principals       = [module.dp-e2-flux-notif-controller-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-ecr-iam-user-access-key-id-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, local.dp_e2_eks_application, "ecr-iam-user-access-key-id"])
  secret_string                   = module.ecr-iam-user-access-key.access_key_id
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-ecr-iam-user-secret-access-key-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, local.dp_e2_eks_application, "ecr-iam-user-secret-access-key"])
  secret_string                   = module.ecr-iam-user-access-key.secret_access_key
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-cloudwatch-reader-iam-user-access-key-id-secret" {
  source                          = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name                     = join("-", [var.project, var.shorthand_client_name, local.dp_e2_eks_application, "cloudwatch-reader-user-access-key-id"])
  secret_string                   = module.dp-e2-cloudwatch-iam-user-access-key.access_key_id
  create_secret_reader_iam_policy = false
  recovery_window_in_days         = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-cloudwatch-reader-iam-user-secret-access-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, local.dp_e2_eks_application, "cloudwatch-reader-secret-access-key"])
  secret_string           = module.dp-e2-cloudwatch-iam-user-access-key.secret_access_key
  access_principals       = [module.dp-e2-logging-api-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
}

module "dp-e2-opensearch-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, local.dp_e2_eks_application, "opensearch-password"])
  secret_string           = module.dp-e2-opensearch-password.password
  access_principals       = [module.dp-e2-logging-api-iam-role.iam_role_arn, module.dp-e2-opensearch-iam-role.iam_role_arn, module.dp-e2-fluentbit-iam-role.iam_role_arn, module.dp-e2-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.dp-e2-opensearch-iam-user.iam_user_name
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-iam-user-access-key-id-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "opensearch-s3-access-key-id"])
  secret_string           = module.dp-e2-opensearch-iam-user-access-key.access_key_id
  access_principals       = [module.dp-e2-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-iam-user-secret-access-key-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "opensearch-s3-secret-access-key"])
  secret_string           = module.dp-e2-opensearch-iam-user-access-key.secret_access_key
  access_principals       = [module.dp-e2-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-admin-username" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "opensearch-admin-username"])
  secret_string           = "admin"
  access_principals       = [module.dp-e2-opensearch-operator-controller-manager-iam-role.iam_role_arn, module.dp-e2-opensearch-iam-role.iam_role_arn, module.dp-e2-fluentbit-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-logging-api-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e2-opensearch-logging-api-user-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "opensearch-logging-api-user-password"])
  secret_string           = module.dp-e2-opensearch-logging-api-user-password.password
  access_principals       = [module.dp-e2-opensearch-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-fluent-bit-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e2-fluent-bit-user-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "fluent-bit-user-password"])
  secret_string           = module.dp-e2-fluent-bit-user-password.password
  access_principals       = [module.dp-e2-opensearch-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e2
  }
}

# App-dev STS secret
module "dp-e2-app-dev-sts-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 16
  special         = true
}

module "dp-e2-app-dev-sts-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "appdev-sts"])
  secret_string           = module.dp-e2-app-dev-sts-password.password
  access_principals       = [module.dp-e2-app-dev-sts-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-log-enricher-user-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e2-opensearch-log-enricher-user-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "opensearch-log-enricher-user-password"])
  secret_string           = module.dp-e2-opensearch-log-enricher-user-password.password
  access_principals       = [module.dp-e2-opensearch-iam-role.iam_role_arn, module.dp-e2-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  recovery_window_in_days = 0
  providers = {
    aws = aws.dp-e2
  }
}

# RCA service secrets
module "dp-e2-rca-service-opensearch-password" {
  source           = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length  = 30
  special          = true
  override_special = "!@#$%^&*()_+-="
}

module "dp-e2-rca-service-opensearch-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "obs-opensearch-rca-service-user-password"])
  secret_string           = module.dp-e2-rca-service-opensearch-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e2-rca-service-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e2
  }
}

# Grafana secrets
module "dp-e2-grafana-admin-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "obs-grafana-admin-password"])
  secret_string           = module.dp-e2-grafana-admin-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e2-grafana-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-grafana-opensearch-user-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "obs-grafana-opensearch-user-password"])
  secret_string           = module.dp-e2-grafana-opensearch-user-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e2-grafana-iam-role.iam_role_arn, module.dp-e2-opensearch-iam-role.iam_role_arn, module.dp-e2-opensearch-operator-controller-manager-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e2
  }
}

# Cost optimizer secrets
module "dp-e2-cost-optimizer-redis-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e2-cost-optimizer-redis-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "ai-redisdb-dp-cost-optimizer-user-password"])
  secret_string           = module.dp-e2-cost-optimizer-redis-password.password
  recovery_window_in_days = 0
  access_principals       = [module.dp-e2-cost-optimizer-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e1
  }
}

# APK Rate Limiter secrets

module "dp-e2-apk-rate-limiter-redis-password" {
  source          = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length = 30
  special         = true
}

module "dp-e2-apk-rate-limiter-redis-password-secret" {
  source                  = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-Secret"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "ratelimiterRedisCredentials"])
  secret_string           = join(":", ["apk_rate_limit_user", module.dp-e2-apk-rate-limiter-redis-password.password])
  recovery_window_in_days = 0
  access_principals       = [module.dp-e2-apk-rate-limiter-iam-role.iam_role_arn]
  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-redis-user-access-list" {
  source                  = "git::https://github.com/wso2/aws-terraform-modules.git//modules/aws/Secret-Manager-Secret?ref=v1.14.2"
  secret_name             = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "redis-user-access-list"])
  secret_string           = join("", ["user cost_optimizer_user on >", module.dp-e2-cost-optimizer-redis-password.password, " ~cost-optimizer:* -@dangerous -@admin"])
  access_principals       = [module.dp-e2-cost-optimizer-iam-role.iam_role_arn]
  recovery_window_in_days = 0
}
