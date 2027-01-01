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

output "environment_1_aws_account_id" {
  value = data.aws_caller_identity.dpe1.account_id
}
output "environment_1_autoscaler_arn" {
  value = module.dp-e1-eks-cluster.autoscaler_role_arn
}
output "environment_1_loadbalancer_arn" {
  value = module.dp-e1-lb-controller-iam-role.iam_role_arn
}
output "environment_1_cloudwatch_fluentbit_arn" {
  value = module.dp-e1-eks-cluster.cloudwatch_fluent_bit_agent_role_arn
}
output "environment_1_cloudwatch_agent_arn" {
  value = module.dp-e1-eks-cluster.cloudwatch_agent_role_arn
}
output "environment_1_ebs_csi_arn" {
  value = module.dp-e1-eks-cluster.ebs_csi_driver_role_arn
}
output "environment_1_cluster_name" {
  value = module.dp-e1-eks-cluster.eks_cluster_name
}
output "environment_1_description" {
  value = var.dp_e1_description
}
output "environment_1_display_name" {
  value = var.dp_e1_display_name
}
output "environment_1_kv_resolver_client_app" {
  value = module.dp-e1-secret-manager-iam-user.secret_manager_iam_user_arn
}
output "environment_1_internal_dns_zone_name" {
  value = var.dp_e1_dns_internal_apis_dns_zone_name
}
output "environment_1_webapps_dns_zone_name" {
  value = var.dp_e1_webapps_dns_zone_name
}
output "environment_1_name" {
  value = var.dp_e1_environment_name
}
output "environment_1_dns_zone_name" {
  value = var.dp_e1_dns_external_apis_dns_zone_name
}
output "environment_1_critical" {
  value = var.dp_e1_criticality
}
output "environment_1_wildcard_dns_zone_name" {
  value = "*.${var.dp_e1_dns_external_apis_dns_zone_name}"
}
output "environment_1_wildcard_internal_dns_zone_name" {
  value = "*.${var.dp_e1_dns_internal_apis_dns_zone_name}"
}
output "environment_1_wildcard_webapps_dns_zone_name" {
  value = "*.${var.dp_e1_webapps_dns_zone_name}"
}
output "environment_1_external_apis_loadbalancer_backend_target_group_ips" {
  value = var.dp_e1_eks_external_apis_lb_ip
}
output "environment_1_internal_apis_loadbalancer_backend_target_group_ips" {
  value = var.dp_e1_eks_internal_apis_lb_ip
}
output "environment_1_webapps_loadbalancer_backend_target_group_ips" {
  value = var.dp_e1_eks_webapps_lb_ip
}
output "environment_1_loadbalancer_subnet_names" {
  value = [module.hub-az1-protected-subnet.subnet_id, module.hub-az2-protected-subnet.subnet_id]
}
output "environment_1_enable_observability" {
  value = var.dp_e1_enable_observability
}
output "environment_1_enable_observability_logs" {
  value = var.dp_e1_enable_observability_logs
}
output "environment_1_flux_controller_role_name" {
  value = module.dp-e1-flux-source-controller-iam-role.iam_role_name
}
output "environment_1_flux_ssh_key_secret_version" {
  value = module.dp-e1-flux-system-ssh-key-secret.secret_version
}
output "environment_1_flux_ssh_key_secret_name" {
  value = module.dp-e1-flux-system-ssh-key-secret.secret_arn
}
output "environment_1_flux_known_hosts_secret_version" {
  value = module.dp-e1-flux-system-known-hosts-secret.secret_version
}
output "environment_1_flux_known_hosts_secret_name" {
  value = module.dp-e1-flux-system-known-hosts-secret.secret_arn
}
output "environment_1_flux_notification_controller_role_name" {
  value = module.dp-e1-flux-notif-controller-iam-role.iam_role_name
}
output "environment_1_flux_chat_webhook_url_secret_version" {
  value = module.dp-e1-flux-system-notification-webhook-secret.secret_version
}
output "environment_1_flux_chat_webhook_url_secret_name" {
  value = module.dp-e1-flux-system-notification-webhook-secret.secret_arn
}

output "environment_1_dp_mizzen_role_name" {
  value = module.dp-e1-mizzen-agent-iam-role.iam_role_name
}

output "environment_1_kv_resolver_role_name" {
  value = module.dp-e1-kv-resolver-iam-role.iam_role_name
}
output "environment_1_kv_resolver_region_secret_version" {
  value = module.dp-e1-secret-manager-region-secret.secret_version
}
output "environment_1_kv_resolver_region_secret_name" {
  value = module.dp-e1-secret-manager-region-secret.secret_arn
}
output "environment_1_kv_resolver_access_key_id_secret_version" {
  value = module.dp-e1-secret-manager-iam-user-access-key-id-secret.secret_version
}
output "environment_1_kv_resolver_access_key_id_secret_name" {
  value = module.dp-e1-secret-manager-iam-user-access-key-id-secret.secret_arn
}
output "environment_1_kv_resolver_secret_access_key_secret_version" {
  value = module.dp-e1-secret-manager-iam-user-secret-access-key-secret.secret_version
}
output "environment_1_kv_resolver_secret_access_key_secret_name" {
  value = module.dp-e1-secret-manager-iam-user-secret-access-key-secret.secret_arn
}
output "environment_1_flux_kustomization_configs_path" {
  value = var.dp_e1_flux_kustomization_configs_path
}
output "environment_1_flux_configs_branch" {
  value = var.dp_e1_flux_configs_branch
}
output "environment_1_external_apis_custom_domain_usage_flag" {
  value = var.dp_e1_external_apis_custom_domain_usage_flag
}
output "environment_1_internal_apis_custom_domain_usage_flag" {
  value = var.dp_e1_internal_apis_custom_domain_usage_flag
}
output "environment_1_webapps_custom_domain_usage_flag" {
  value = var.dp_e1_webapps_custom_domain_usage_flag
}

output "environment_1_choreo_apim_role_name" {
  value = module.dp-e1-choreo-apim-iam-role.iam_role_name
}
output "environment_1_rate_limiter_keystore_secret_version" {
  value = module.dp-e1-rate-limiter-private-key-secret.secret_version
}
output "environment_1_rate_limiter_keystore_secret_name" {
  value = module.dp-e1-rate-limiter-private-key-secret.secret_arn
}
output "environment_1_rate_limiter_cert_secret_version" {
  value = module.dp-e1-rate-limiter-public-key-secret.secret_version
}
output "environment_1_rate_limiter_cert_secret_name" {
  value = module.dp-e1-rate-limiter-public-key-secret.secret_arn
}
output "environment_1_rate_limiter_auth_key_secret_version" {
  value = module.dp-e1-rate-limiter-password-secret.secret_version
}
output "environment_1_rate_limiter_auth_key_secret_name" {
  value = module.dp-e1-rate-limiter-password-secret.secret_arn
}
output "environment_1_mg_key_secret_version" {
  value = module.dp-e1-mg-certs-private-key-secret.secret_version
}
output "environment_1_mg_key_secret_name" {
  value = module.dp-e1-mg-certs-private-key-secret.secret_arn
}
output "environment_1_private_ga_password_secret_version" {
  value = module.dp-e1-global-adapter-password-secret.secret_version
}
output "environment_1_private_ga_password_secret_name" {
  value = module.dp-e1-global-adapter-password-secret.secret_arn
}
output "environment_1_analytics_auth_token_secret_version" {
  value = module.dp-e1-analytics-auth-token-secret.secret_version
}
output "environment_1_analytics_auth_token_secret_name" {
  value = module.dp-e1-analytics-auth-token-secret.secret_arn
}
output "environment_1_mizzen_agent_role_arn" {
  value = module.dp-e1-mizzen-agent-iam-role.iam_role_arn
}
output "environment_1_choreo_apim_role_arn" {
  value = module.dp-e1-choreo-apim-iam-role.iam_role_arn
}
output "environment_1_mg_pem" {
  value = module.dp-e1-mg-certs.public_cert
}
output "environment_1_wso2_carbon_cert_pem" {
  value = module.dp-e1-wso2-carbon-certs.public_cert
}
output "environment_1_observability_logs_sidecar_enabled" {
  value = var.dp_e1_observability_logs_sidecar_enabled
}
output "environment_1_cloudwatch_logs_group_name" {
  value = module.dp-e1-eks-application-log-group.log_group_name
}
output "environment_1_observability_logs_sidecar_role_name" {
  value = module.dp-e1-logging-api-iam-role.iam_role_arn
}
output "environment_1_nginx_role_name" {
  value = module.dp-e1-choreo-nginx-iam-role.iam_role_name
}
output "environment_1_app_gateway_oauth_agent_role_name" {
  value = module.dp-e1-app-gateway-oauth-agent-iam-role.iam_role_name
}
output "environment_1_observability_iam_role_access_key_id" {
  value = module.dp-e1-cloudwatch-iam-user-access-key.access_key_id
}
output "environment_1_observability_iam_role_secret_access_key_secret_name" {
  value = module.dp-e1-cloudwatch-reader-iam-user-secret-access-key-secret.secret_id
}
output "environment_1_observability_iam_role_secret_access_key_secret_version" {
  value = module.dp-e1-cloudwatch-reader-iam-user-secret-access-key-secret.secret_version
}
output "environment_1_opensearch_password_secret_name" {
  value = module.dp-e1-opensearch-password-secret.secret_id
}
output "environment_1_opensearch_password_secret_version" {
  value = module.dp-e1-opensearch-password-secret.secret_version
}
output "environment_1_fluent_bit_yaml" {
  value = yamlencode({
    "serviceAccount" : {
      "annotations" : {
        "eks.amazonaws.com/role-arn" : module.dp-e1-fluentbit-iam-role.iam_role_arn
      }
    }
  })
}
output "environment_1_opensearch_yaml" {
  value = yamlencode({
    "rbac" : {
      "create" : true,
      "serviceAccountAnnotations" : {
        "eks.amazonaws.com/role-arn" : module.dp-e1-opensearch-iam-role.iam_role_arn
      }
    }
  })
}
output "environment_1_cilium_yaml" {
  value = yamlencode(
    {
      "cluster" : {
        "name" : "${var.dp_e1_environment_name}-${var.shorthand_client_name}",
      },
      "k8sServiceHost" : local.dp_e1_cluster_host,
  })
}
output "environment_1_opensearch_iam_role" {
  value = module.dp-e1-opensearch-iam-role.iam_role_arn
}
output "environment_1_grafana_iam_role" {
  value = module.dp-e1-grafana-iam-role.iam_role_arn
}
output "environment_1_fluentbit_iam_role" {
  value = module.dp-e1-fluentbit-iam-role.iam_role_arn
}
output "environment_1_rate_limiter_redis_url" {
  value = "${module.dp-e1-rate-limiter-elasticache.primary_endpoint_address}:6379"
}
output "environment_1_oso_controller_role_name" {
  value = module.dp-e1-opensearch-operator-controller-manager-iam-role.iam_role_arn
}
