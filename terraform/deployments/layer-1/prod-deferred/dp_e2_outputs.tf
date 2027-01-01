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

output "environment_2_aws_account_id" {
  value = data.aws_caller_identity.dpe2.account_id
}
output "environment_2_autoscaler_arn" {
  value = module.dp-e2-eks-cluster.autoscaler_role_arn
}
output "environment_2_loadbalancer_arn" {
  value = module.dp-e2-lb-controller-iam-role.iam_role_arn
}
output "environment_2_cloudwatch_fluentbit_arn" {
  value = module.dp-e2-eks-cluster.cloudwatch_fluent_bit_agent_role_arn
}
output "environment_2_cloudwatch_agent_arn" {
  value = module.dp-e2-eks-cluster.cloudwatch_agent_role_arn
}
output "environment_2_ebs_csi_arn" {
  value = module.dp-e2-eks-cluster.ebs_csi_driver_role_arn
}
output "environment_2_cluster_name" {
  value = module.dp-e2-eks-cluster.eks_cluster_name
}
output "environment_2_description" {
  value = var.dp_e2_description
}
output "environment_2_display_name" {
  value = var.dp_e2_display_name
}
output "environment_2_kv_resolver_client_app" {
  value = module.dp-e2-secret-manager-iam-user.secret_manager_iam_user_arn
}
output "environment_2_internal_dns_zone_name" {
  value = var.dp_e2_dns_internal_apis_dns_zone_name
}
output "environment_2_webapps_dns_zone_name" {
  value = var.dp_e2_webapps_dns_zone_name
}
output "environment_2_name" {
  value = var.dp_e2_environment_name
}
output "environment_2_dns_zone_name" {
  value = var.dp_e2_dns_external_apis_dns_zone_name
}
output "environment_2_critical" {
  value = var.dp_e2_criticality
}
output "environment_2_wildcard_dns_zone_name" {
  value = "*.${var.dp_e2_dns_external_apis_dns_zone_name}"
}
output "environment_2_wildcard_internal_dns_zone_name" {
  value = "*.${var.dp_e2_dns_internal_apis_dns_zone_name}"
}
output "environment_2_wildcard_webapps_dns_zone_name" {
  value = "*.${var.dp_e2_webapps_dns_zone_name}"
}
output "environment_2_external_apis_loadbalancer_backend_target_group_ips" {
  value = var.dp_e2_eks_external_apis_lb_ip
}
output "environment_2_internal_apis_loadbalancer_backend_target_group_ips" {
  value = var.dp_e2_eks_internal_apis_lb_ip
}
output "environment_2_webapps_loadbalancer_backend_target_group_ips" {
  value = var.dp_e2_eks_webapps_lb_ip
}
output "environment_2_loadbalancer_subnet_names" {
  value = [module.hub-az1-protected-subnet.subnet_id, module.hub-az2-protected-subnet.subnet_id]
}
output "environment_2_enable_observability" {
  value = var.dp_e2_enable_observability
}
output "environment_2_enable_observability_logs" {
  value = var.dp_e2_enable_observability_logs
}
output "environment_2_flux_controller_role_name" {
  value = module.dp-e2-flux-source-controller-iam-role.iam_role_name
}
output "environment_2_flux_ssh_key_secret_version" {
  value = module.dp-e2-flux-system-ssh-key-secret.secret_version
}
output "environment_2_flux_ssh_key_secret_name" {
  value = module.dp-e2-flux-system-ssh-key-secret.secret_arn
}
output "environment_2_flux_known_hosts_secret_version" {
  value = module.dp-e2-flux-system-known-hosts-secret.secret_version
}
output "environment_2_flux_known_hosts_secret_name" {
  value = module.dp-e2-flux-system-known-hosts-secret.secret_arn
}
output "environment_2_flux_notification_controller_role_name" {
  value = module.dp-e2-flux-notif-controller-iam-role.iam_role_name
}
output "environment_2_flux_chat_webhook_url_secret_version" {
  value = module.dp-e2-flux-system-notification-webhook-secret.secret_version
}
output "environment_2_flux_chat_webhook_url_secret_name" {
  value = module.dp-e2-flux-system-notification-webhook-secret.secret_arn
}

output "environment_2_dp_mizzen_role_name" {
  value = module.dp-e2-mizzen-agent-iam-role.iam_role_name
}

output "environment_2_kv_resolver_role_name" {
  value = module.dp-e2-kv-resolver-iam-role.iam_role_name
}
output "environment_2_kv_resolver_region_secret_version" {
  value = module.dp-e2-secret-manager-region-secret.secret_version
}
output "environment_2_kv_resolver_region_secret_name" {
  value = module.dp-e2-secret-manager-region-secret.secret_arn
}
output "environment_2_kv_resolver_access_key_id_secret_version" {
  value = module.dp-e2-secret-manager-iam-user-access-key-id-secret.secret_version
}
output "environment_2_kv_resolver_access_key_id_secret_name" {
  value = module.dp-e2-secret-manager-iam-user-access-key-id-secret.secret_arn
}
output "environment_2_kv_resolver_secret_access_key_secret_version" {
  value = module.dp-e2-secret-manager-iam-user-secret-access-key-secret.secret_version
}
output "environment_2_kv_resolver_secret_access_key_secret_name" {
  value = module.dp-e2-secret-manager-iam-user-secret-access-key-secret.secret_arn
}
output "environment_2_flux_kustomization_configs_path" {
  value = var.dp_e2_flux_kustomization_configs_path
}
output "environment_2_flux_configs_branch" {
  value = var.dp_e2_flux_configs_branch
}
output "environment_2_external_apis_custom_domain_usage_flag" {
  value = var.dp_e2_external_apis_custom_domain_usage_flag
}
output "environment_2_internal_apis_custom_domain_usage_flag" {
  value = var.dp_e2_internal_apis_custom_domain_usage_flag
}
output "environment_2_webapps_custom_domain_usage_flag" {
  value = var.dp_e2_webapps_custom_domain_usage_flag
}

output "environment_2_choreo_apim_role_name" {
  value = module.dp-e2-choreo-apim-iam-role.iam_role_name
}
output "environment_2_rate_limiter_keystore_secret_version" {
  value = module.dp-e2-rate-limiter-private-key-secret.secret_version
}
output "environment_2_rate_limiter_keystore_secret_name" {
  value = module.dp-e2-rate-limiter-private-key-secret.secret_arn
}
output "environment_2_rate_limiter_cert_secret_version" {
  value = module.dp-e2-rate-limiter-public-key-secret.secret_version
}
output "environment_2_rate_limiter_cert_secret_name" {
  value = module.dp-e2-rate-limiter-public-key-secret.secret_arn
}
output "environment_2_rate_limiter_auth_key_secret_version" {
  value = module.dp-e2-rate-limiter-password-secret.secret_version
}
output "environment_2_rate_limiter_auth_key_secret_name" {
  value = module.dp-e2-rate-limiter-password-secret.secret_arn
}
output "environment_2_mg_key_secret_version" {
  value = module.dp-e2-mg-certs-private-key-secret.secret_version
}
output "environment_2_mg_key_secret_name" {
  value = module.dp-e2-mg-certs-private-key-secret.secret_arn
}
output "environment_2_private_ga_password_secret_version" {
  value = module.dp-e2-global-adapter-password-secret.secret_version
}
output "environment_2_private_ga_password_secret_name" {
  value = module.dp-e2-global-adapter-password-secret.secret_arn
}
output "environment_2_analytics_auth_token_secret_version" {
  value = module.dp-e2-analytics-auth-token-secret.secret_version
}
output "environment_2_analytics_auth_token_secret_name" {
  value = module.dp-e2-analytics-auth-token-secret.secret_arn
}
output "environment_2_mizzen_agent_role_arn" {
  value = module.dp-e2-mizzen-agent-iam-role.iam_role_arn
}
output "environment_2_choreo_apim_role_arn" {
  value = module.dp-e2-choreo-apim-iam-role.iam_role_arn
}
output "environment_2_mg_pem" {
  value = module.dp-e2-mg-certs.public_cert
}
output "environment_2_wso2_carbon_cert_pem" {
  value = module.dp-e2-wso2-carbon-certs.public_cert
}
output "environment_2_observability_logs_sidecar_enabled" {
  value = var.dp_e2_observability_logs_sidecar_enabled
}
output "environment_2_cloudwatch_logs_group_name" {
  value = module.dp-e2-eks-application-log-group.log_group_name
}
output "environment_2_observability_logs_sidecar_role_name" {
  value = module.dp-e2-logging-api-iam-role.iam_role_arn
}
output "environment_2_nginx_role_name" {
  value = module.dp-e2-choreo-nginx-iam-role.iam_role_name
}
output "environment_2_app_gateway_oauth_agent_role_name" {
  value = module.dp-e2-app-gateway-oauth-agent-iam-role.iam_role_name
}
output "environment_2_observability_iam_role_access_key_id" {
  value = module.dp-e2-cloudwatch-iam-user-access-key.access_key_id
}
output "environment_2_observability_iam_role_secret_access_key_secret_name" {
  value = module.dp-e2-cloudwatch-reader-iam-user-secret-access-key-secret.secret_id
}
output "environment_2_observability_iam_role_secret_access_key_secret_version" {
  value = module.dp-e2-cloudwatch-reader-iam-user-secret-access-key-secret.secret_version
}
output "environment_2_opensearch_password_secret_name" {
  value = module.dp-e2-opensearch-password-secret.secret_id
}
output "environment_2_opensearch_password_secret_version" {
  value = module.dp-e2-opensearch-password-secret.secret_version
}
output "environment_2_fluent_bit_yaml" {
  value = yamlencode({
    "serviceAccount" : {
      "annotations" : {
        "eks.amazonaws.com/role-arn" : module.dp-e2-fluentbit-iam-role.iam_role_arn
      }
    }
  })
}
output "environment_2_opensearch_yaml" {
  value = yamlencode({
    "rbac" : {
      "create" : true,
      "serviceAccountAnnotations" : {
        "eks.amazonaws.com/role-arn" : module.dp-e2-opensearch-iam-role.iam_role_arn
      }
    }
  })
}
output "environment_2_cilium_yaml" {
  value = yamlencode(
    {
      "cluster" : {
        "name" : "${var.dp_e2_environment_name}-${var.shorthand_client_name}",
      },
      "k8sServiceHost" : local.dp_e2_cluster_host,
  })
}
output "environment_2_opensearch_iam_role" {
  value = module.dp-e2-opensearch-iam-role.iam_role_arn
}
output "environment_2_grafana_iam_role" {
  value = module.dp-e2-grafana-iam-role.iam_role_arn
}
output "environment_2_fluentbit_iam_role" {
  value = module.dp-e2-fluentbit-iam-role.iam_role_arn
}
output "environment_2_oso_controller_role_name" {
  value = module.dp-e2-opensearch-operator-controller-manager-iam-role.iam_role_arn
}
