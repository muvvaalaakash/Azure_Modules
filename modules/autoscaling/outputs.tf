output "autoscale_setting_id" {
  description = "Autoscale Setting ID"
  value       = azurerm_monitor_autoscale_setting.this.id
}

output "autoscale_setting_name" {
  description = "Autoscale Setting name"
  value       = azurerm_monitor_autoscale_setting.this.name
}