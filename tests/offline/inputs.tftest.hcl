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

run "valid" {
  command = plan
}
run "invalid_capacity" {
  command = plan
  variables { maximum = 1 }
  expect_failures = [var.default]
}
run "invalid_step" {
  command = plan
  variables {
    rules = { out = { metric_name = "CpuPercentage", threshold = 75, direction = "Increase", operator = "GreaterThan", change_count = 0.5 } }
  }
  expect_failures = [var.rules]
}
