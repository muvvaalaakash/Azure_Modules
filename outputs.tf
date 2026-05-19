output "resource_group_name" {
  description = "Resource Group name"
  value       = module.resource_group.name
}

output "vnet_id" {
  description = "Virtual Network ID"
  value       = module.network.vnet_id
}

output "vnet_name" {
  description = "Virtual Network name"
  value       = module.network.vnet_name
}

output "subnet_ids" {
  description = "Map of subnet names to IDs"
  value       = module.network.subnet_ids
}

output "public_ip_address" {
  description = "Public IP of Load Balancer"
  value       = module.load_balancer.public_ip_address
}

output "lb_fqdn" {
  description = "FQDN of Load Balancer"
  value       = module.load_balancer.fqdn
}

output "vmss_id" {
  description = "VMSS Resource ID"
  value       = module.vmss.vmss_id
}

output "vmss_name" {
  description = "VMSS name"
  value       = module.vmss.vmss_name
}

output "servicebus_namespace_name" {
  description = "Service Bus Namespace name"
  value       = module.servicebus.namespace_name
}

output "servicebus_connection_string" {
  description = "Service Bus connection string"
  value       = module.servicebus.primary_connection_string
  sensitive   = true
}

output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID"
  value       = module.monitoring.log_analytics_workspace_id
}

output "app_url" {
  description = "Application URL"
  value       = "http://${module.load_balancer.public_ip_address}"
}

output "app_fqdn_url" {
  description = "Application FQDN URL"
  value       = "http://${module.load_balancer.fqdn}"
}