output "id" {
  description = "Autoscale setting id."
  value       = azurerm_monitor_autoscale_setting.this.id
}

output "name" {
  description = "Autoscale setting name."
  value       = azurerm_monitor_autoscale_setting.this.name
}

output "target_resource_id" {
  description = "Autoscale setting target_resource_id."
  value       = azurerm_monitor_autoscale_setting.this.target_resource_id
}
