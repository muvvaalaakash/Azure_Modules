# ──────────────────────────────────────
# Log Analytics Workspace
# ──────────────────────────────────────
resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.project_name}-law"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# ──────────────────────────────────────
# Application Insights
# ──────────────────────────────────────
resource "azurerm_application_insights" "this" {
  name                = "${var.project_name}-appinsights"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"
}

# ──────────────────────────────────────
# Action Group: Critical
# ──────────────────────────────────────
resource "azurerm_monitor_action_group" "critical" {
  name                = "${var.project_name}-critical-ag"
  resource_group_name = var.resource_group_name
  short_name          = "CritAlert"

  email_receiver {
    name                    = "DevOps-Team"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}

# ──────────────────────────────────────
# Action Group: Warning
# ──────────────────────────────────────
resource "azurerm_monitor_action_group" "warning" {
  name                = "${var.project_name}-warning-ag"
  resource_group_name = var.resource_group_name
  short_name          = "WarnAlert"

  email_receiver {
    name                    = "DevOps-Team"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}

# ──────────────────────────────────────
# Alert: High CPU
# ──────────────────────────────────────
resource "azurerm_monitor_metric_alert" "cpu_alert" {
  name                = "${var.project_name}-high-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.vmss_id]
  description         = "CPU exceeds ${var.cpu_threshold}%"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = var.cpu_threshold
  }

  action {
    action_group_id = azurerm_monitor_action_group.critical.id
  }
}

# ──────────────────────────────────────
# Alert: Critical CPU > 95%
# ──────────────────────────────────────
resource "azurerm_monitor_metric_alert" "critical_cpu" {
  name                = "${var.project_name}-critical-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.vmss_id]
  description         = "CRITICAL: CPU exceeds 95%"
  severity            = 0
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 95
  }

  action {
    action_group_id = azurerm_monitor_action_group.critical.id
  }
}

# ──────────────────────────────────────
# Alert: High Memory
# ──────────────────────────────────────
resource "azurerm_monitor_metric_alert" "memory_alert" {
  name                = "${var.project_name}-high-memory"
  resource_group_name = var.resource_group_name
  scopes              = [var.vmss_id]
  description         = "Available Memory below 1GB"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1073741824
  }

  action {
    action_group_id = azurerm_monitor_action_group.warning.id
  }
}

# ──────────────────────────────────────
# Alert: Service Bus Dead Letters
# ──────────────────────────────────────
resource "azurerm_monitor_metric_alert" "servicebus_dlq" {
  name                = "${var.project_name}-sb-deadletter"
  resource_group_name = var.resource_group_name
  scopes              = [var.servicebus_namespace_id]
  description         = "Dead letter messages exceed 100"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.ServiceBus/namespaces"
    metric_name      = "DeadletteredMessages"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 100
  }

  action {
    action_group_id = azurerm_monitor_action_group.warning.id
  }
}

# ──────────────────────────────────────
# Alert: LB Health Probe
# ──────────────────────────────────────
resource "azurerm_monitor_metric_alert" "lb_health" {
  name                = "${var.project_name}-lb-health"
  resource_group_name = var.resource_group_name
  scopes              = [var.lb_id]
  description         = "LB health probe below 90%"
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "DipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 90
  }

  action {
    action_group_id = azurerm_monitor_action_group.critical.id
  }
}

# ──────────────────────────────────────
# Diagnostics: VMSS
# ──────────────────────────────────────
resource "azurerm_monitor_diagnostic_setting" "vmss" {
  name                       = "${var.project_name}-vmss-diag"
  target_resource_id         = var.vmss_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# ──────────────────────────────────────
# Diagnostics: Service Bus
# ──────────────────────────────────────
resource "azurerm_monitor_diagnostic_setting" "servicebus" {
  name                       = "${var.project_name}-sb-diag"
  target_resource_id         = var.servicebus_namespace_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "OperationalLogs"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# ──────────────────────────────────────
# Diagnostics: Load Balancer
# ──────────────────────────────────────
resource "azurerm_monitor_diagnostic_setting" "lb" {
  name                       = "${var.project_name}-lb-diag"
  target_resource_id         = var.lb_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  # NOTE: Standard SKU LB does not support legacy log categories
  # (LoadBalancerAlertEvent / LoadBalancerProbeHealthStatus).
  # Use AllMetrics for Standard LB monitoring.

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}