# Azure Monitor autoscale setting

Creates one enabled setting with one default profile and named metric rules. Each rule adds or removes a fixed number of instances. The caller supplies an AzureRM provider, Terraform 1.9+ and AzureRM ~> 4.81.

## App Service example

Replace the sample ID with your plan ID. If the App Service Plan module already owns the policy, use its autoscale input instead.

```hcl
module "scale" {
  source              = "../terraform-azurerm-monitor-autoscale-setting"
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
```

The minimum and maximum bound capacity. The default is a fallback when metrics are unavailable. Choose limits supported by your target SKU and avoid configuring a competing fixed capacity.

Each rule requires metric_name, threshold, operator and direction (Increase or Decrease). Defaults use Average for statistic and time_aggregation, a PT1M time_grain, PT5M time_window, PT5M cooldown and change_count of 1. Override metric_resource_id to read from another resource. Optional metric_namespace and dimensions select a metric and filters, for example `dimensions = { EntityName = { values = ["orders"] } }` with default operator Equals.

Optional tags apply to the setting. Outputs are id, name and target_resource_id. See [App Service](examples/basic) and [VM Scale Sets](examples/complete). This module does not configure scheduled profiles or notifications.

## Tests

Run `terraform fmt -check -recursive` and `(cd test && go test -count=1 ./...)` with Go 1.26+. Terratest runs input checks, mocked AzureRM plans and example validation in temporary directories. Use `TERRATEST_OFFLINE=true` for input checks only. No resources are provisioned.

## Module checks

Run `make docs` after changing the interface. Run `make check` for formatting, validation, TFLint, mocked tests, documentation drift and a Trivy configuration scan. Run `make test-integration` for the provider-backed mock suite. See the CI workflow for tool versions.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.81 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.81 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_monitor_autoscale_setting.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_autoscale_setting) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_default"></a> [default](#input\_default) | Fallback instance count. | `number` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Region of the target. | `string` | n/a | yes |
| <a name="input_maximum"></a> [maximum](#input\_maximum) | Maximum instance count. | `number` | n/a | yes |
| <a name="input_minimum"></a> [minimum](#input\_minimum) | Minimum instance count. | `number` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Autoscale setting name. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group for the setting. | `string` | n/a | yes |
| <a name="input_rules"></a> [rules](#input\_rules) | Named metric triggers and their instance count changes. | <pre>map(object({<br/>    metric_name        = string<br/>    metric_namespace   = optional(string)<br/>    metric_resource_id = optional(string)<br/>    threshold          = number<br/>    direction          = string<br/>    operator           = string<br/>    statistic          = optional(string, "Average")<br/>    time_grain         = optional(string, "PT1M")<br/>    time_window        = optional(string, "PT5M")<br/>    time_aggregation   = optional(string, "Average")<br/>    cooldown           = optional(string, "PT5M")<br/>    change_count       = optional(number, 1)<br/>    dimensions = optional(map(object({<br/>      operator = optional(string, "Equals")<br/>      values   = set(string)<br/>    })), {})<br/>  }))</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags for the setting. | `map(string)` | `{}` | no |
| <a name="input_target_resource_id"></a> [target\_resource\_id](#input\_target\_resource\_id) | Azure resource whose capacity changes. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | Autoscale setting id. |
| <a name="output_name"></a> [name](#output\_name) | Autoscale setting name. |
| <a name="output_target_resource_id"></a> [target\_resource\_id](#output\_target\_resource\_id) | Autoscale setting target\_resource\_id. |
<!-- END_TF_DOCS -->