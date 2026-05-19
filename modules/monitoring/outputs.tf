output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID"
  value       = azurerm_log_analytics_workspace.this.id
}

output "log_analytics_workspace_key" {
  description = "Log Analytics Primary Key"
  value       = azurerm_log_analytics_workspace.this.primary_shared_key
  sensitive   = true
}

output "application_insights_id" {
  description = "Application Insights ID"
  value       = azurerm_application_insights.this.id
}

output "instrumentation_key" {
  description = "App Insights Instrumentation Key"
  value       = azurerm_application_insights.this.instrumentation_key
  sensitive   = true
}

output "critical_action_group_id" {
  description = "Critical Action Group ID"
  value       = azurerm_monitor_action_group.critical.id
}

output "warning_action_group_id" {
  description = "Warning Action Group ID"
  value       = azurerm_monitor_action_group.warning.id
}