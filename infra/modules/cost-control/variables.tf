variable "resource_group_id" {
  description = "Resource group scope for the monthly budget."
  type        = string

  validation {
    condition = can(regex(
      "^/subscriptions/[^/]+/resourceGroups/[^/]+$",
      var.resource_group_id
    ))
    error_message = "resource_group_id must be a valid Azure resource group resource ID."
  }
}

variable "budget_name" {
  description = "Resource group budget name."
  type        = string

  validation {
    condition     = length(trimspace(var.budget_name)) > 0
    error_message = "budget_name must not be empty."
  }
}

variable "monthly_budget_eur" {
  description = "Monthly Azure budget in EUR."
  type        = number

  validation {
    condition     = var.monthly_budget_eur > 0
    error_message = "monthly_budget_eur must be greater than 0."
  }
}