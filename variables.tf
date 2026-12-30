variable "name" {
  type        = string
  nullable    = false
  description = "Autoscale setting name."
}

variable "resource_group_name" {
  type        = string
  nullable    = false
  description = "Resource group for the setting."
}

variable "location" {
  type        = string
  nullable    = false
  description = "Region of the target."
}

variable "target_resource_id" {
  type        = string
  nullable    = false
  description = "Azure resource whose capacity changes."
}

variable "tags" {
  type        = map(string)
  nullable    = false
  description = "Tags for the setting."
  default     = {}
}

variable "minimum" {
  type        = number
  nullable    = false
  description = "Minimum instance count."
}

variable "maximum" {
  type        = number
  nullable    = false
  description = "Maximum instance count."
}

variable "default" {
  type        = number
  nullable    = false
  description = "Fallback instance count."
  validation {
    condition     = var.minimum <= var.default && var.default <= var.maximum && alltrue([for n in [var.minimum, var.default, var.maximum] : n >= 0 && floor(n) == n])
    error_message = "Use nonnegative whole counts with minimum <= default <= maximum."
  }
}


variable "rules" {
  description = "Named metric triggers and their instance count changes."
  nullable    = false
  type = map(object({
    metric_name        = string
    metric_namespace   = optional(string)
    metric_resource_id = optional(string)
    threshold          = number
    direction          = string
    operator           = string
    statistic          = optional(string, "Average")
    time_grain         = optional(string, "PT1M")
    time_window        = optional(string, "PT5M")
    time_aggregation   = optional(string, "Average")
    cooldown           = optional(string, "PT5M")
    change_count       = optional(number, 1)
    dimensions = optional(map(object({
      operator = optional(string, "Equals")
      values   = set(string)
    })), {})
  }))
  validation {
    condition = length(var.rules) > 0 && alltrue([for r in var.rules : try(
      trimspace(r.metric_name) != "" && r.threshold != null &&
      contains(["Increase", "Decrease"], r.direction) &&
      contains(["GreaterThan", "GreaterThanOrEqual", "LessThan", "LessThanOrEqual", "Equal", "NotEqual"], r.operator) &&
    r.change_count >= 1 && floor(r.change_count) == r.change_count, false)])
    error_message = "Supply at least one named metric with a threshold, comparison operator, Increase or Decrease direction and positive whole change_count."
  }
}
