output "lb_id" {
  description = "Load Balancer ID"
  value       = azurerm_lb.this.id
}

output "backend_pool_id" {
  description = "Backend Pool ID"
  value       = azurerm_lb_backend_address_pool.this.id
}

output "public_ip_address" {
  description = "Public IP address"
  value       = azurerm_public_ip.lb.ip_address
}

output "fqdn" {
  description = "Public IP FQDN"
  value       = azurerm_public_ip.lb.fqdn
}

output "public_ip_id" {
  description = "Public IP ID"
  value       = azurerm_public_ip.lb.id
}

output "probe_id" {
  description = "Health probe ID"
  value       = azurerm_lb_probe.http.id
}