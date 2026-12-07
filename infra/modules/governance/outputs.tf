output "allowed_locations_policy_definition_id" {
  description = "Allowed-locations policy definition ID."
  value       = azurerm_policy_definition.allowed_locations.id
}

output "allowed_locations_assignment_id" {
  description = "Allowed-locations resource group policy assignment ID."
  value       = azurerm_resource_group_policy_assignment.allowed_locations.id
}

output "required_tag_policy_definition_ids" {
  description = "Required-tag policy definition IDs."
  value = {
    for tag, policy in azurerm_policy_definition.required_tags :
    tag => policy.id
  }
}

output "required_tag_assignment_ids" {
  description = "Required-tag resource group policy assignment IDs."
  value = {
    for tag, assignment in azurerm_resource_group_policy_assignment.required_tags :
    tag => assignment.id
  }
}

output "managed_by_value_policy_definition_id" {
  description = "Managed-by value policy definition ID."
  value       = azurerm_policy_definition.managed_by_value.id
}

output "managed_by_value_assignment_id" {
  description = "Managed-by value resource group policy assignment ID."
  value       = azurerm_resource_group_policy_assignment.managed_by_value.id
}

output "policy_assignment_count" {
  description = "Number of governance policy assignments."
  value       = 2 + length(var.required_tags)
}