output "vmss_id" {
  description = "VMSS Resource ID"
  value       = azurerm_linux_virtual_machine_scale_set.this.id
}

output "vmss_name" {
  description = "VMSS name"
  value       = azurerm_linux_virtual_machine_scale_set.this.name
}

output "vmss_identity_principal_id" {
  description = "VMSS System Assigned Identity Principal ID"
  value       = azurerm_linux_virtual_machine_scale_set.this.identity[0].principal_id
}