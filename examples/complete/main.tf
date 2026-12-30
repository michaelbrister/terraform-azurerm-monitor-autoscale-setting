provider "azurerm" {
  features {}
}

module "scale" {
  source              = "../.."
  name                = "orders-scale"
  resource_group_name = "rg-orders"
  location            = "eastus"
  target_resource_id  = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Compute/virtualMachineScaleSets/vmss-orders"
  minimum             = 1
  maximum             = 5
  default             = 2
  rules = {
    out = { metric_name = "Percentage CPU", threshold = 75, direction = "Increase", operator = "GreaterThan", change_count = 2, time_window = "PT10M" }
    in  = { metric_name = "Percentage CPU", threshold = 30, direction = "Decrease", operator = "LessThan", cooldown = "PT15M" }
  }
}
