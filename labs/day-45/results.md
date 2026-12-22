# Day 45: Terraform scan results (Trivy config)

| Scan | Before (insecure) | After fix 1 | After fix 2 (final) |
|---|---|---|---|
| All severities | 6 | 3 | 2 |
| CRITICAL | 2 | 0 | 0 |
| HIGH | 1 | 1 | 0 |
| MEDIUM | 2 | 1 | 1 |
| LOW | 1 | 1 | 1 |
| HIGH+CRITICAL exit code | 1 | 1 | 0 |

Fix 1: min_tls_version TLS1_0 to TLS1_2, allow_nested_items_to_be_public false, https_traffic_only_enabled true, infrastructure_encryption_enabled true, network_rules default_action Deny.
Fix 2: bypass = ["AzureServices"] in network_rules (AZU-0010).
Accepted for the lab: AZU-0057 (no logging) and AZU-0058 (LRS kept instead of geo-redundant storage, to avoid cost).
Note: allow_nested_items_to_be_public = true was not flagged by this Trivy version.