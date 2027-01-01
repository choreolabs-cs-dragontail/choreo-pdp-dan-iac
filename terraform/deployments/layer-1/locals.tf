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

locals {
  bastion_application     = join("-", [local.hub_application, var.dp_e1_environment_name, "bastion"])
  bastion_ami             = coalesce(var.bastion_ami, data.aws_ami.ubuntu.id)
  node_kubernetes_version = coalesce(var.node_kubernetes_version, var.kubernetes_version)
  hub_application         = join("-", [var.shared_application, "hub"])
  dp_e1_eks_application   = join("-", [var.dp_e1_environment_name, "eks"])
  # PROD-DEFERRED: Prod EKS application name
  # dp_e2_eks_application = join("-", [var.dp_e2_environment_name, "eks"])

  eks_container_insights_metrics_namespace = "ContainerInsights"
  elasticache_metrics_namespace            = "AWS/ElastiCache"

  node_cpu_utilization_metric_name    = "node_cpu_utilization"
  node_memory_utilization_metric_name = "node_memory_utilization"
  node_fs_utilization_metric_name     = "node_filesystem_utilization"
  node_failed_count_metric_name       = "cluster_failed_node_count"
  cluster_node_count_metric_name      = "cluster_node_count"
  pod_cpu_utilization_metric_name     = "pod_cpu_utilization"
  pod_memory_utilization_metric_name  = "pod_memory_utilization"
  pod_restarts_metric_name            = "pod_number_of_container_restarts"

  warning_alert_usage_suffix  = "warning"
  critical_alert_usage_suffix = "critical"

  node_cpu_utilization_metric_name_usage    = "node-cpu-usage"
  node_memory_utilization_metric_name_usage = "node-memory-usage"
  node_fs_utilization_metric_name_usage     = "node-fs-usage"
  node_failed_count_metric_name_usage       = "node-failed-count"
  cluster_node_count_metric_name_usage      = "node-count"

  cloud_watch_average_statistic_string = "Average"
  cloud_watch_sum_statistic_string     = "Sum"

  cloud_watch_gte_metrics_threshold_string = "GreaterThanOrEqualToThreshold"

  amazon_cloudwatch_namespace = "amazon-cloudwatch"
  kube_system_namespace       = "kube-system"
  choreodp_system_namespace   = "choreodp-system"
  choreo_apim_namespace       = "choreo-apim"
  cert_manager_namespace      = "cert-manager"
  flux_system_namespace       = "flux-system"
  choreo_obs_namespace        = "choreo-observability"
  choreo_redis_namespace      = "redis"
  choreodp_build_namespace    = "choreodp-build"

  cert_manager_pod_name                          = "cert-manager"
  cert_manager_cainjector_pod_name               = "cert-manager-cainjector"
  cert_manager_webhook_pod_name                  = "cert-manager-webhook"
  choreo_connect_adapter_default_p1_pod_name     = "choreo-connect-adapter-default-p1"
  choreo_connect_adapter_internal_p1_pod_name    = "choreo-connect-adapter-internal-p1"
  choreo_connect_deployment_default_p1_pod_name  = "choreo-connect-deployment-default-p1"
  choreo_connect_deployment_internal_p1_pod_name = "choreo-connect-deployment-internal-p1"
  choreo_nginx_deployment_pod_name               = "choreo-nginx-deployment"
  choreo_internal_nginx_deployment_pod_name      = "choreo-internal-nginx-deployment"
  kv_resolver_pod_name                           = "dp-kv-resolver"
  dp_mizzen_agent_pod_name                       = "dp-mizzen-agent"
  load_balancer_controller_pod_name              = "aws-load-balancer-controller"
  cluster_autoscaler_pod_name                    = "cluster-autoscaler"
  core_dns_pod_name                              = "coredns"
  ebs_csi_driver_pod_name                        = "ebs-csi-controller"
  cloudwatch_agent_pod_name                      = "cloudwatch-agent"
  fluent_bit_pod_name                            = "fluent-bit"

  cert_manager_cpu_utilization_metric_name_usage                          = "cert-manager-pod-cpu-usage"
  cert_manager_cainjector_cpu_utilization_metric_name_usage               = "cert-manager-cainjector-pod-cpu-usage"
  cert_manager_webhook_cpu_utilization_metric_name_usage                  = "cert-manager-webhook-pod-cpu-usage"
  choreo_connect_adapter_default_p1_cpu_utilization_metric_name_usage     = "choreo-connect-adapter-default-p1-pod-cpu-usage"
  choreo_connect_adapter_internal_p1_cpu_utilization_metric_name_usage    = "choreo-connect-adapter-internal-p1-pod-cpu-usage"
  choreo_connect_deployment_default_p1_cpu_utilization_metric_name_usage  = "choreo-connect-deployment-default-p1-pod-cpu-usage"
  choreo_connect_deployment_internal_p1_cpu_utilization_metric_name_usage = "choreo-connect-deployment-internal-p1-pod-cpu-usage"
  choreo_nginx_deployment_cpu_utilization_metric_name_usage               = "choreo-nginx-deployment-pod-cpu-usage"
  choreo_internal_nginx_deployment_cpu_utilization_metric_name_usage      = "choreo-internal-nginx-deployment-pod-cpu-usage"
  kv_resolver_cpu_utilization_metric_name_usage                           = "dp-kv-resolver-pod-cpu-usage"
  dp_mizzen_agent_cpu_utilization_metric_name_usage                       = "dp-mizzen-agent-pod-cpu-usage"
  load_balancer_controller_cpu_utilization_metric_name_usage              = "aws-load-balancer-controller-pod-cpu-usage"
  cluster_autoscaler_cpu_utilization_metric_name_usage                    = "cluster-autoscaler-pod-cpu-usage"
  core_dns_cpu_utilization_metric_name_usage                              = "coredns-pod-cpu-usage"
  ebs_csi_driver_cpu_utilization_metric_name_usage                        = "ebs-csi-controller-pod-cpu-usage"
  cloudwatch_agent_cpu_utilization_metric_name_usage                      = "cloudwatch-agent-pod-cpu-usage"
  fluent_bit_cpu_utilization_metric_name_usage                            = "fluent-bit-pod-cpu-usage"

  cert_manager_memory_utilization_metric_name_usage                          = "cert-manager-pod-memory-usage"
  cert_manager_cainjector_memory_utilization_metric_name_usage               = "cert-manager-cainjector-pod-memory-usage"
  cert_manager_webhook_memory_utilization_metric_name_usage                  = "cert-manager-webhook-pod-memory-usage"
  choreo_connect_adapter_default_p1_memory_utilization_metric_name_usage     = "choreo-connect-adapter-default-p1-pod-memory-usage"
  choreo_connect_adapter_internal_p1_memory_utilization_metric_name_usage    = "choreo-connect-adapter-internal-p1-pod-memory-usage"
  choreo_connect_deployment_default_p1_memory_utilization_metric_name_usage  = "choreo-connect-deployment-default-p1-pod-memory-usage"
  choreo_connect_deployment_internal_p1_memory_utilization_metric_name_usage = "choreo-connect-deployment-internal-p1-pod-memory-usage"
  choreo_nginx_deployment_memory_utilization_metric_name_usage               = "choreo-nginx-deployment-pod-memory-usage"
  choreo_internal_nginx_deployment_memory_utilization_metric_name_usage      = "choreo-internal-nginx-deployment-pod-memory-usage"
  kv_resolver_memory_utilization_metric_name_usage                           = "dp-kv-resolver-pod-memory-usage"
  dp_mizzen_agent_memory_utilization_metric_name_usage                       = "dp-mizzen-agent-pod-memory-usage"
  load_balancer_controller_memory_utilization_metric_name_usage              = "aws-load-balancer-controller-pod-memory-usage"
  cluster_autoscaler_memory_utilization_metric_name_usage                    = "cluster-autoscaler-pod-memory-usage"
  core_dns_memory_utilization_metric_name_usage                              = "coredns-pod-memory-usage"
  ebs_csi_driver_memory_utilization_metric_name_usage                        = "ebs-csi-controller-pod-memory-usage"
  cloudwatch_agent_memory_utilization_metric_name_usage                      = "cloudwatch-agent-pod-memory-usage"
  fluent_bit_memory_utilization_metric_name_usage                            = "fluent-bit-pod-memory-usage"

  cert_manager_pod_restart_count_metric_name_usage                          = "cert-manager-pod-restart-count"
  cert_manager_cainjector_pod_restart_count_metric_name_usage               = "cert-manager-cainjector-pod-restart-count"
  cert_manager_webhook_pod_restart_count_metric_name_usage                  = "cert-manager-webhook-pod-restart-count"
  choreo_connect_adapter_default_p1_pod_restart_count_metric_name_usage     = "choreo-connect-adapter-default-p1-pod-restart-count"
  choreo_connect_adapter_internal_p1_pod_restart_count_metric_name_usage    = "choreo-connect-adapter-internal-p1-pod-restart-count"
  choreo_connect_deployment_default_p1_pod_restart_count_metric_name_usage  = "choreo-connect-deployment-default-p1-pod-restart-count"
  choreo_connect_deployment_internal_p1_pod_restart_count_metric_name_usage = "choreo-connect-deployment-internal-p1-pod-restart-count"
  choreo_nginx_deployment_pod_restart_count_metric_name_usage               = "choreo-nginx-deployment-pod-restart-count"
  choreo_internal_nginx_deployment_pod_restart_count_metric_name_usage      = "choreo-internal-nginx-deployment-pod-restart-count"
  kv_resolver_pod_restart_count_metric_name_usage                           = "dp-kv-resolver-pod-restart-count"
  dp_mizzen_agent_pod_restart_count_metric_name_usage                       = "dp-mizzen-agent-pod-restart-count"
  load_balancer_controller_pod_restart_count_metric_name_usage              = "aws-load-balancer-controller-pod-restart-count"
  cluster_autoscaler_pod_restart_count_metric_name_usage                    = "cluster-autoscaler-pod-restart-count"
  core_dns_pod_restart_count_metric_name_usage                              = "coredns-pod-restart-count"
  ebs_csi_driver_pod_restart_count_metric_name_usage                        = "ebs-csi-controller-pod-restart-count"
  cloudwatch_agent_pod_restart_count_metric_name_usage                      = "cloudwatch-agent-pod-restart-count"
  fluent_bit_pod_restart_count_metric_name_usage                            = "fluent-bit-pod-restart-count"

  elasticache_capacity_utilisation_metric_name                          = "DatabaseCapacityUsagePercentage"
  elasticache_memory_utilisation_metric_name                            = "DatabaseMemoryUsagePercentage"
  elasticache_cpu_utilisation_metric_name                               = "EngineCPUUtilization"
  elasticache_cache_misses_metric_name                                  = "CacheMisses"
  elasticache_network_packets_per_second_allowance_exceeded_metric_name = "NetworkPacketsPerSecondAllowanceExceeded"
  elasticache_bandwith_out_allowance_exceeded_metric_name               = "NetworkBandwidthOutAllowanceExceeded"
  elasticache_bandwith_in_allowance_exceeded_metric_name                = "NetworkBandwidthInAllowanceExceeded"

  rate_limiter_elasticache_capacity_utilisation_metric_name_usage                          = "rate-limiter-elasticache-capacity-utilisation"
  rate_limiter_elasticache_memory_utilisation_metric_name_usage                            = "rate-limiter-elasticache-memory-utilisation"
  rate_limiter_elasticache_cpu_utilisation_metric_name_usage                               = "rate-limiter-elasticache-cpu-utilisation"
  rate_limiter_elasticache_cache_misses_metric_name_usage                                  = "rate-limiter-elasticache-cache-misses"
  rate_limiter_elasticache_network_packets_per_second_allowance_exceeded_metric_name_usage = "rate-limiter-elasticache-network-packets-per-second-allowance-exceeded"
  rate_limiter_elasticache_bandwith_out_allowance_exceeded_metric_name_usage               = "rate-limiter-elasticache-bandwith-out-allowance-exceeded"
  rate_limiter_elasticache_bandwith_in_allowance_exceeded_metric_name_usage                = "rate-limiter-elasticache-bandwith-in-allowance-exceeded"

  ecr_registry_url  = join("", [replace(data.aws_caller_identity.hub.account_id, "-", ""), ".dkr.ecr.", var.region, ".amazonaws.com"])
  ecr_registry_user = split("/", module.ecr-iam-user.ecr_user_iam_user_arn)[1]

  private_dataplane_setup_yaml_environment_information = [
    {
      "autoscaler" : { "iam_user" : { "id" : module.dp-e1-eks-cluster.autoscaler_role_arn } },
      "loadbalancer" : { "iam_user" : { "id" : module.dp-e1-lb-controller-iam-role.iam_role_arn } },
      "cloudwatch_agent" : { "iam_user" : { "id" : module.dp-e1-eks-cluster.cloudwatch_agent_role_arn } },
      "cloudwatch_fluentbit" : { "iam_user" : { "id" : module.dp-e1-eks-cluster.cloudwatch_fluent_bit_agent_role_arn } },
      "csi_driver" : { "iam_user" : { "id" : module.dp-e1-eks-cluster.ebs_csi_driver_role_arn } },
      "cluster_name" : module.dp-e1-eks-cluster.eks_cluster_name,
      "name" : var.dp_e1_environment_name
    },
    # PROD-DEFERRED: Prod cluster in the PDP setup YAML
    # {
    # "autoscaler" : { "iam_user" : { "id" : module.dp-e2-eks-cluster.autoscaler_role_arn } },
    # "loadbalancer" : { "iam_user" : { "id" : module.dp-e2-lb-controller-iam-role.iam_role_arn } },
    # "cloudwatch_agent" : { "iam_user" : { "id" : module.dp-e2-eks-cluster.cloudwatch_agent_role_arn } },
    # "cloudwatch_fluentbit" : { "iam_user" : { "id" : module.dp-e2-eks-cluster.cloudwatch_fluent_bit_agent_role_arn } },
    # "csi_driver" : { "iam_user" : { "id" : module.dp-e2-eks-cluster.ebs_csi_driver_role_arn } },
    # "cluster_name" : module.dp-e2-eks-cluster.eks_cluster_name,
    # "name" : var.dp_e2_environment_name
    # }
  ]
  environment_information = [
    {
      name                     = var.dp_e1_environment_name,
      clusterName              = module.dp-e1-eks-cluster.eks_cluster_name
      displayName              = var.dp_e1_display_name
      critical                 = var.dp_e1_criticality
      host                     = var.dp_e1_dns_external_apis_dns_zone_name
      internalHost             = var.dp_e1_dns_internal_apis_dns_zone_name
      stsHost                  = "${var.dp_e1_environment_name}.${var.shorthand_client_name}.choreosts.dev"
      webappsHost              = var.dp_e1_webapps_dns_zone_name
      description              = var.dp_e1_description
      observabilityEnabled     = var.dp_e1_enable_observability
      observabilityLogsEnabled = var.dp_e1_enable_observability_logs
      ciliumEnabled            = true
    },
    # PROD-DEFERRED: Prod environment in the PDP registration
    # {
    # name                     = var.dp_e2_environment_name,
    # clusterName              = module.dp-e2-eks-cluster.eks_cluster_name
    # displayName              = var.dp_e2_display_name
    # critical                 = var.dp_e2_criticality
    # host                     = var.dp_e2_dns_external_apis_dns_zone_name
    # internalHost             = var.dp_e2_dns_internal_apis_dns_zone_name
    # stsHost                  = "${var.dp_e2_environment_name}.${var.shorthand_client_name}.choreosts.dev"
    # webappsHost              = var.dp_e2_webapps_dns_zone_name
    # description              = var.dp_e2_description
    # observabilityEnabled     = var.dp_e2_enable_observability
    # observabilityLogsEnabled = var.dp_e2_enable_observability_logs
    # ciliumEnabled            = true
    # }
  ]

  dp_e1_cluster_host = replace(module.dp-e1-eks-cluster.eks_cluster_endpoint, "/(https://)|(/)/", "")
  # PROD-DEFERRED: Prod cluster host
  # dp_e2_cluster_host = replace(module.dp-e2-eks-cluster.eks_cluster_endpoint, "/(https://)|(/)/", "")
  choreo_system_secrets_dp_e1 = [
    {
      name  = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "appdev-sts-redis-password"])
      value = module.dp-e1-app-dev-sts-redis-password.password
    },
    {
      name = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "redis-user-access-list"])
      value = format(replace(file("templates/redis-user-access-list.txt"), "/\n/", "\n"),
        module.dp-e1-redis-user-password.password,
        module.dp-e1-app-dev-sts-redis-password.password,
        module.dp-e1-alerting-api-redis-password.password,
        module.dp-e1-cost-optimizer-redis-password.password,
        module.dp-e1-apk-rate-limiter-redis-password.password
      )
    },
    {
      name  = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "appdev-sts-client-secret-enc-key"])
      value = module.dp-e1-app-dev-sts-client-secret-encryption-key.hex_string
    },
    {
      name  = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "cp-system-apis-client-secret"])
      value = var.dp_e1_cp_system_apis_client_secret
    }
  ]

  choreo_system_secret_access_bindings_dp_e1 = [
    {
      namespace      = "choreodp-system"
      serviceAccount = "choreo-appdev-sts"
      secrets = [
        join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "appdev-sts-redis-password"]),
        join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "appdev-sts-client-secret-enc-key"]),
        join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "cp-system-apis-client-secret"])
      ]
    },
    {
      namespace      = "redis"
      serviceAccount = "redis"
      secrets = [
        join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "redis-user-access-list"]),
      ]
    }
  ]
}
