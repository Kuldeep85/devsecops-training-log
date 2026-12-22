# Day 45 — Scanning Terraform for misconfigurations

**Week 9 · about 45 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Infrastructure-as-code scanning is a headline DevSecOps skill, and it needs no cloud account: scanners read the files.

## Goal today
Scan an intentionally insecure Terraform file, fix it, and scan again.

## Commands you will learn

| Command | What it does |
|---|---|
| `trivy config .` | scan Terraform, Kubernetes and Docker files |
| `--severity HIGH,CRITICAL` | show serious findings only |
| `--exit-code 1` | fail when findings exist (for pipelines) |

## Do this (run each block, then read the output before moving on)
```bash
mkdir -p ~/lab/day45 && cd ~/lab/day45
cat > storage.tf <<'EOF'
resource "azurerm_storage_account" "bad" {
  name                            = "labstoragebad001"
  resource_group_name             = "lab-rg"
  location                        = "centralindia"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_0"
  allow_nested_items_to_be_public = true
}
EOF
trivy config .
trivy config --severity HIGH,CRITICAL --exit-code 1 . ; echo "exit code: $?"
```

Now fix the file (set `min_tls_version = "TLS1_2"` and `allow_nested_items_to_be_public = false`, and try adding `https_traffic_only_enabled = true`), then:

```bash
trivy config .
```

**Nothing is applied to Azure today.** The scanner only reads the file.

## What you should see
The first scan lists misconfigurations (old TLS version, public access). The exit code is 1. After the fix, findings drop or disappear.

## Your exercise (type it yourself, don't copy)
1. Record before/after finding counts in a small table.
2. Write two more insecure settings you would expect a scanner to catch in a storage account or virtual machine.
Two more insecure settings a scanner should catch:
  -a network security group rule that allows SSH (22) or RDP (3389) from 0.0.0.0/0, meaning the whole internet
  -a virtual machine with password authentication enabled (disable_password_authentication = false), or an unencrypted OS disk. (Storage alternatives: public   network access enabled, or shared key access left on.)
3. Explain why catching this in a pull request is better than finding it in production.
catching it in a pull request is better than in production because the fix is a one-line change before anything exists, there's no window in which data or systems are exposed, and the reviewer sees the context. In production the same fix means an incident, possible downtime or a data leak, and rework on live resources.

## Save your evidence
Save the insecure and fixed `storage.tf` files under `labs/day-45/` with your before/after table in `labs/day-45/results.md`.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 45 "scanning terraform"
```

## My notes (fill in before you commit)
- Commands I ran: mkdir ~/lab/day45, wrote storage.tf with an insecure azurerm_storage_account, trivy config ., trivy config --severity HIGH,CRITICAL --exit-code 1 . ; echo "exit code: $?", fixed the file twice, re-ran trivy config ., terraform fmt -check, copied the insecure and fixed files and results.md into labs/day-45.

- What I learned: Trivy scans Terraform files without any cloud account, so nothing was applied to Azure. The insecure storage account had 6 findings (2 critical, 1 high, 2 medium, 1 low); with --severity HIGH,CRITICAL --exit-code 1 it showed 3 and the exit code was 1, which is how a pipeline fails a pull request. One bad line, min_tls_version = "TLS1_0", produced two findings (AZU-0011 and AZU-0059). My first fix (TLS1_2, https only, infrastructure encryption, network_rules Deny) removed both criticals but left one HIGH, AZU-0010, which needed bypass = ["AzureServices"] so trusted Microsoft services still work when the default is Deny. After that the HIGH/CRITICAL scan exited 0 and only a medium (logging) and a low (no geo-redundancy) remained, which I accepted for the lab. A scanner is not complete: allow_nested_items_to_be_public = true was not reported by this version, so scanning does not replace review. Catching issues in a pull request is cheaper and safer than finding them in production.

- What went wrong and how I fixed it: After my first fix a HIGH finding (AZU-0010) was still there, because denying all network traffic by default also blocks trusted Azure services; I added bypass = ["AzureServices"]. The "public access" finding the manual mentions did not appear, so I noted it as a scanner gap.
