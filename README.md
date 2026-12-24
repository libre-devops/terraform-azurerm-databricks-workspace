```hcl
resource "azurerm_databricks_workspace" "this" {
  for_each = { for k, v in var.databricks_workspaces : k => v }


  name                = each.value.name
  resource_group_name = each.value.rg_name
  location            = each.value.location
  tags                = each.value.tags
  sku                 = lower(each.value.sku)

  load_balancer_backend_address_pool_id = each.value.load_balancer_backend_address_pool_id
  managed_services_cmk_key_vault_key_id = each.value.managed_services_cmk_key_vault_key_id
  managed_disk_cmk_key_vault_key_id     = try(each.value.managed_disk_cmk_key_vault_key_id, null)
  #   managed_disk_cmk_rotation_to_latest_version_enabled = each.value.managed_disk_cmk_rotation_to_latest_version_enabled
  customer_managed_key_enabled          = each.value.customer_managed_key_enabled
  infrastructure_encryption_enabled     = lower(each.value.sku) == "premium" ? each.value.infrastructure_encryption_enabled : false
  public_network_access_enabled         = each.value.public_network_access_enabled
  network_security_group_rules_required = each.value.network_security_group_rules_required

  dynamic "custom_parameters" {
    for_each = each.value.custom_parameters != null ? [each.value.custom_parameters] : []
    content {
      machine_learning_workspace_id                        = custom_parameters.value.machine_learning_workspace_id
      nat_gateway_name                                     = custom_parameters.value.nat_gateway_name
      public_ip_name                                       = custom_parameters.value.public_ip_name
      no_public_ip                                         = custom_parameters.value.no_public_ip
      public_subnet_name                                   = custom_parameters.value.public_subnet_name
      public_subnet_network_security_group_association_id  = custom_parameters.value.public_subnet_network_security_group_association_id
      private_subnet_name                                  = custom_parameters.value.private_subnet_name
      private_subnet_network_security_group_association_id = custom_parameters.value.private_subnet_network_security_group_association_id
      storage_account_name                                 = custom_parameters.value.storage_account_name
      storage_account_sku_name                             = custom_parameters.value.storage_account_sku_name
      virtual_network_id                                   = custom_parameters.value.virtual_network_id
      vnet_address_prefix                                  = custom_parameters.value.vnet_address_prefix
    }
  }

  dynamic "enhanced_security_compliance" {
    for_each = each.value.enhanced_security_compliance != null ? [each.value.enhanced_security_compliance] : []
    content {
      compliance_security_profile_enabled   = enhanced_security_compliance.value.compliance_security_profile_enabled
      automatic_cluster_update_enabled      = enhanced_security_compliance.value.automatic_cluster_update_enabled
      compliance_security_profile_standards = enhanced_security_compliance.value.compliance_security_profile_standards
      enhanced_security_monitoring_enabled  = enhanced_security_compliance.value.enhanced_security_monitoring_enabled
    }
  }
}
```
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azurerm_databricks_workspace.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/databricks_workspace) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_databricks_workspaces"></a> [databricks\_workspaces](#input\_databricks\_workspaces) | The databricks workspaces to create | <pre>list(object({<br/>    name                                                = string<br/>    sku                                                 = string<br/>    rg_name                                             = string<br/>    location                                            = optional(string, "uksouth")<br/>    tags                                                = map(string)<br/>    load_balancer_backend_address_pool_id               = optional(string, null)<br/>    managed_services_cmk_key_vault_key_id               = optional(string, null)<br/>    managed_disk_cmk_key_vault_key_id                   = optional(string, null)<br/>    managed_disk_cmk_rotation_to_latest_version_enabled = optional(bool, false)<br/>    customer_managed_key_enabled                        = optional(bool, false)<br/>    infrastructure_encryption_enabled                   = optional(bool, false)<br/>    public_network_access_enabled                       = optional(bool, false)<br/>    network_security_group_rules_required               = optional(string, "NoAzureDatabricksRules")<br/>    enhanced_security_compliance = optional(object({<br/>      automatic_cluster_update_enabled      = optional(bool, false)<br/>      compliance_security_profile_enabled   = optional(bool, false)<br/>      compliance_security_profile_standards = optional(list(string))<br/>      enhanced_security_monitoring_enabled  = optional(bool, false)<br/>    }))<br/>    custom_parameters = optional(object({<br/>      machine_learning_workspace_id                        = optional(string)<br/>      nat_gateway_name                                     = optional(string)<br/>      public_ip_name                                       = optional(string)<br/>      no_public_ip                                         = optional(bool)<br/>      public_subnet_name                                   = optional(string)<br/>      public_subnet_network_security_group_association_id  = optional(string)<br/>      private_subnet_name                                  = optional(string)<br/>      private_subnet_network_security_group_association_id = optional(string)<br/>      storage_account_name                                 = optional(string)<br/>      storage_account_sku_name                             = optional(string)<br/>      virtual_network_id                                   = optional(string)<br/>      vnet_address_prefix                                  = optional(string)<br/>    }))<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_databricks_workspace_details"></a> [databricks\_workspace\_details](#output\_databricks\_workspace\_details) | n/a |

## Terraform policy

[`policies`](./policies) holds a [Terraform policy](https://developer.hashicorp.com/terraform/policy) for
the resource this module manages. In an HCP Terraform or Terraform Enterprise policy set it checks every
plan, whichever module or resource block a resource comes from.

| Policy | Resource | What it asks for |
|--------|----------|------------------|
| `workspace_not_public` | `azurerm_databricks_workspace` | Set `public_network_access_enabled` to false, so that people reach the workspace through a private endpoint and not from the internet. Ignore this for a workspace that has to be public. |

It warns and never stops a run, and the module works the same without it. To use it, copy the folder at a
release tag into the repository behind your policy set, and raise `enforcement_level` if it should stop a
run. It needs Terraform 1.17 or later. The
[Terraform policy standards](https://libredevops.org/docs/documents/terraform-policy-standards) say how
it is written.
