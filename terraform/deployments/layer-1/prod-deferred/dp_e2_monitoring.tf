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
# Fluent Bit are still enabled on the cluster. Add ElastiCache (Redis) alarms here, as in dp_e1_monitoring.tf,
# when Production's ElastiCache cluster is added.


