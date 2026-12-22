resource "azurerm_storage_account" "bad" {
  name                            = "labstoragebad001"
  resource_group_name             = "lab-rg"
  location                        = "centralindia"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_0"
  allow_nested_items_to_be_public = true
}
