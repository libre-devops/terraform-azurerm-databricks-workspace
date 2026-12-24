# The secure default of this module's Databricks workspaces. In an HCP Terraform or Terraform Enterprise
# policy set it checks every azurerm_databricks_workspace in a plan, whichever module or resource block it
# comes from.
policy {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0.0, < 6.0.0"
    }
  }
}

resource_policy "azurerm_databricks_workspace" "workspace_not_public" {
  enforcement_level = "advisory"

  enforce {
    condition     = attrs.public_network_access_enabled == false
    error_message = "Set public_network_access_enabled to false, so that people reach the workspace through a private endpoint and not from the internet. Ignore this for a workspace that has to be public."
  }
}
