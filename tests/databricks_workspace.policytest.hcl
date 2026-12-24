policytest {
  targets = ["databricks_workspace.policy.hcl"]
}

# What the module builds when only the required inputs are given.
resource "azurerm_databricks_workspace" "module_defaults" {
  attrs = {
    public_network_access_enabled = false
  }
}

# The provider's own default, which is what a resource block without the argument plans.
resource "azurerm_databricks_workspace" "public" {
  expect_failure = true
  attrs = {
    public_network_access_enabled = true
  }
}

# Azure's default is a public workspace, so leaving it open is not enough.
resource "azurerm_databricks_workspace" "not_set" {
  expect_failure = true
  attrs = {
    public_network_access_enabled = null
  }
}
