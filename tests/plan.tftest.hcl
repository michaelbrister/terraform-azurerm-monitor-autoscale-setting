mock_provider "azurerm" {}
variables {
  name                = "orders-scale"
  resource_group_name = "rg-orders"
  location            = "eastus"
  target_resource_id  = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Web/serverfarms/asp-orders"
  minimum             = 1
  maximum             = 5
  default             = 2
  rules = {
    out = { metric_name = "CpuPercentage", threshold = 75, direction = "Increase", operator = "GreaterThan" }
    in  = { metric_name = "CpuPercentage", threshold = 30, direction = "Decrease", operator = "LessThan", cooldown = "PT15M" }
  }
}

run "cpu_pair" {
  command = plan
  assert {
    condition = azurerm_monitor_autoscale_setting.this.profile[0].capacity[0].maximum == 5 && length(azurerm_monitor_autoscale_setting.this.profile[0].rule) == 2 && alltrue([for r in azurerm_monitor_autoscale_setting.this.profile[0].rule :
    r.metric_trigger[0].metric_resource_id == var.target_resource_id && (r.scale_action[0].direction == "Increase" ? r.metric_trigger[0].threshold == 75 && r.scale_action[0].cooldown == "PT5M" : r.metric_trigger[0].threshold == 30 && r.scale_action[0].cooldown == "PT15M")])
    error_message = "Unexpected CPU profile, source or cooldown."
  }
}
run "external_metric" {
  command = plan
  variables {
    rules = {
      backlog = {
        metric_resource_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.ServiceBus/namespaces/orders"
        metric_name        = "ActiveMessages"
        dimensions         = { EntityName = { values = ["orders"] } }
        threshold          = 100
        direction          = "Increase"
        operator           = "GreaterThan"
        change_count       = 2
      }
    }
  }
  assert {
    condition     = azurerm_monitor_autoscale_setting.this.profile[0].rule[0].metric_trigger[0].dimensions[0].name == "EntityName" && azurerm_monitor_autoscale_setting.this.profile[0].rule[0].metric_trigger[0].metric_resource_id == var.rules.backlog.metric_resource_id && tostring(azurerm_monitor_autoscale_setting.this.profile[0].rule[0].scale_action[0].value) == "2"
    error_message = "Expected external metric, filter and two-worker increase."
  }
}
