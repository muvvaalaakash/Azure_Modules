output "namespace_id" {
  description = "Service Bus Namespace ID"
  value       = azurerm_servicebus_namespace.this.id
}

output "namespace_name" {
  description = "Service Bus Namespace name"
  value       = azurerm_servicebus_namespace.this.name
}

output "primary_connection_string" {
  description = "Primary connection string"
  value       = azurerm_servicebus_namespace.this.default_primary_connection_string
  sensitive   = true
}

output "alerts_queue_id" {
  description = "Alerts queue ID"
  value       = azurerm_servicebus_queue.alerts.id
}

output "infra_events_topic_id" {
  description = "Infrastructure events topic ID"
  value       = azurerm_servicebus_topic.infra_events.id
}

output "sender_connection_string" {
  description = "Sender connection string"
  value       = azurerm_servicebus_namespace_authorization_rule.sender.primary_connection_string
  sensitive   = true
}