resource "azurerm_monitor_autoscale_setting" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  target_resource_id  = var.target_resource_id
  tags                = var.tags

  profile {
    name = "default"
    capacity {
      minimum = var.minimum
      maximum = var.maximum
      default = var.default
    }

    dynamic "rule" {
      for_each = var.rules
      content {
        metric_trigger {
          metric_resource_id = coalesce(rule.value.metric_resource_id, var.target_resource_id)
          metric_name        = rule.value.metric_name
          metric_namespace   = rule.value.metric_namespace
          threshold          = rule.value.threshold
          operator           = rule.value.operator
          statistic          = rule.value.statistic
          time_grain         = rule.value.time_grain
          time_window        = rule.value.time_window
          time_aggregation   = rule.value.time_aggregation

          dynamic "dimensions" {
            for_each = rule.value.dimensions
            content {
              name     = dimensions.key
              operator = dimensions.value.operator
              values   = dimensions.value.values
            }
          }
        }
        scale_action {
          direction = rule.value.direction
          type      = "ChangeCount"
          value     = tostring(rule.value.change_count)
          cooldown  = rule.value.cooldown
        }
      }
    }
  }
}
