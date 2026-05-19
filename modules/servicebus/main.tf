resource "azurerm_servicebus_namespace" "this" {
  name                = "${var.project_name}-sbns"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.servicebus_sku
  minimum_tls_version = "1.2"
}

resource "azurerm_servicebus_queue" "alerts" {
  name         = "alert-notifications"
  namespace_id = azurerm_servicebus_namespace.this.id

#   enable_partitioning                  = true
  max_delivery_count                   = 10
  default_message_ttl                  = "P14D"
  dead_lettering_on_message_expiration = true
  lock_duration                        = "PT1M"
  max_size_in_megabytes                = 5120
}

resource "azurerm_servicebus_queue" "scaling" {
  name         = "scaling-events"
  namespace_id = azurerm_servicebus_namespace.this.id

#   enable_partitioning                  = true
  max_delivery_count                   = 5
  default_message_ttl                  = "P7D"
  dead_lettering_on_message_expiration = true
  lock_duration                        = "PT30S"
  max_size_in_megabytes                = 1024
}

resource "azurerm_servicebus_topic" "infra_events" {
  name         = "infrastructure-events"
  namespace_id = azurerm_servicebus_namespace.this.id

#   enable_partitioning   = true
  default_message_ttl   = "P7D"
  max_size_in_megabytes = 5120
}

resource "azurerm_servicebus_subscription" "email_alerts" {
  name                = "email-alert-subscription"
  topic_id            = azurerm_servicebus_topic.infra_events.id
  max_delivery_count  = 10
  lock_duration       = "PT1M"
  default_message_ttl = "P3D"
}

resource "azurerm_servicebus_subscription_rule" "critical" {
  name            = "critical-alerts-filter"
  subscription_id = azurerm_servicebus_subscription.email_alerts.id
  filter_type     = "SqlFilter"
  sql_filter      = "severity = 'critical' OR severity = 'error'"
}

resource "azurerm_servicebus_namespace_authorization_rule" "sender" {
  name         = "alert-sender"
  namespace_id = azurerm_servicebus_namespace.this.id
  listen       = false
  send         = true
  manage       = false
}

resource "azurerm_servicebus_namespace_authorization_rule" "listener" {
  name         = "alert-listener"
  namespace_id = azurerm_servicebus_namespace.this.id
  listen       = true
  send         = false
  manage       = false
}