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

# Kubernetes cluster and pod monitoring (Container Insights metric alarms and pod log alarms) is handled by
# Prometheus and OpenSearch, so those CloudWatch alarms are not created here. The CloudWatch agent and
# Fluent Bit are still enabled on the cluster. Only the ElastiCache (Redis) alarms remain in this file.

module "dp-e1-rate-limiter-elasticache-cache-misses-warning-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_cache_misses_metric_name
  alarm_description   = "This alarm monitors the cache misses in the rate limiter elasticache cluster and triggers a warning alert"
  alarm_actions       = [module.dp-e1-warning-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_cache_misses_warning_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_cache_misses_metric_name_usage, local.warning_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_sum_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-cache-misses-critical-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_cache_misses_metric_name
  alarm_description   = "This alarm monitors the cache misses in the rate limiter elasticache cluster and triggers a critical alert"
  alarm_actions       = [module.dp-e1-critical-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_cache_misses_critical_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_cache_misses_metric_name_usage, local.critical_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_sum_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-cpu-utilisation-warning-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_cpu_utilisation_metric_name
  alarm_description   = "This alarm monitors the cpu utilisation in the rate limiter elasticache cluster and triggers a warning alert"
  alarm_actions       = [module.dp-e1-warning-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_cpu_utilisation_warning_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_cpu_utilisation_metric_name_usage, local.warning_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_average_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-cpu-utilisation-critical-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_cpu_utilisation_metric_name
  alarm_description   = "This alarm monitors the cpu utilisation in the rate limiter elasticache cluster and triggers a critical alert"
  alarm_actions       = [module.dp-e1-critical-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_cpu_utilisation_critical_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_cpu_utilisation_metric_name_usage, local.critical_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_average_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-memory-utilisation-warning-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_memory_utilisation_metric_name
  alarm_description   = "This alarm monitors the memory utilisation in the rate limiter elasticache cluster and triggers a warning alert"
  alarm_actions       = [module.dp-e1-warning-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_memory_utilisation_warning_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_memory_utilisation_metric_name_usage, local.warning_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_average_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-memory-utilisation-critical-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_memory_utilisation_metric_name
  alarm_description   = "This alarm monitors the memory utilisation in the rate limiter elasticache cluster and triggers a critical alert"
  alarm_actions       = [module.dp-e1-critical-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_memory_utilisation_critical_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_memory_utilisation_metric_name_usage, local.critical_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_average_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-capacity-utilisation-warning-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_capacity_utilisation_metric_name
  alarm_description   = "This alarm monitors the capacity utilisation in the rate limiter elasticache cluster and triggers a warning alert"
  alarm_actions       = [module.dp-e1-warning-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_capacity_utilisation_warning_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_capacity_utilisation_metric_name_usage, local.warning_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_average_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-capacity-utilisation-critical-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_capacity_utilisation_metric_name
  alarm_description   = "This alarm monitors the capacity utilisation in the rate limiter elasticache cluster and triggers a critical alert"
  alarm_actions       = [module.dp-e1-critical-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = var.rate_limiter_elasticache_capacity_utilisation_critical_threshold
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_capacity_utilisation_metric_name_usage, local.critical_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_average_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-network-packets-per-second-allowance-exceeded-critical-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_network_packets_per_second_allowance_exceeded_metric_name
  alarm_description   = "This alarm monitors the network packets per second allowance exceeded in the rate limiter elasticache cluster and triggers a critical alert"
  alarm_actions       = [module.dp-e1-critical-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = 1
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_network_packets_per_second_allowance_exceeded_metric_name_usage, local.critical_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_sum_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-bandwith-in-allowance-exceeded-critical-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_bandwith_in_allowance_exceeded_metric_name
  alarm_description   = "This alarm monitors the bandwith in allowance exceeded in the rate limiter elasticache cluster and triggers a critical alert"
  alarm_actions       = [module.dp-e1-critical-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = 1
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_bandwith_in_allowance_exceeded_metric_name_usage, local.critical_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_sum_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rate-limiter-elasticache-bandwith-out-allowance-exceeded-critical-alert" {
  source              = "./modules/aws-terraform-modules/modules/aws/Metric-Alarm"
  enabled             = var.common_resources_enable_monitoring_global_flag
  metric_namespace    = local.elasticache_metrics_namespace
  metric_name         = local.elasticache_bandwith_out_allowance_exceeded_metric_name
  alarm_description   = "This alarm monitors the bandwith out allowance exceeded in the rate limiter elasticache cluster and triggers a critical alert"
  alarm_actions       = [module.dp-e1-critical-alert-group.topic_arn]
  comparison_operator = local.cloud_watch_gte_metrics_threshold_string
  threshold           = 1
  metric_usage_prefix = join("-", [local.rate_limiter_elasticache_bandwith_out_allowance_exceeded_metric_name_usage, local.critical_alert_usage_suffix])
  dimensions = {
    CacheClusterId = module.dp-e1-rate-limiter-elasticache.node_id
  }
  statistic   = local.cloud_watch_sum_statistic_string
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e1_environment_name

  providers = {
    aws = aws.dp-e1
  }
}
