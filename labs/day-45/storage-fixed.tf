resource "azurerm_storage_account" "bad" {
  name                              = "labstoragebad001"
  resource_group_name               = "lab-rg"
  location                          = "centralindia"
  account_tier                      = "Standard"
  account_replication_type          = "LRS"
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  https_traffic_only_enabled        = true
  infrastructure_encryption_enabled = true

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
}