# Day 42 — Azure identity, RBAC and Key Vault

**Week 9 · about 60 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Identity and secrets management are where cloud security lives. Key Vault plus RBAC is the standard Azure answer to 'where do you keep secrets?'.

## Goal today
Create a Key Vault with RBAC, store and read a secret, then delete everything.

## Commands you will learn

| Command | What it does |
|---|---|
| `az keyvault create --enable-rbac-authorization true` | create a vault that uses RBAC |
| `az role assignment create` | grant a role |
| `az keyvault secret set / show` | store / read a secret |
| `az role assignment list` | see who has access |
| `az group delete` | clean up |

## Do this (run each block, then read the output before moving on)
```bash
az login --use-device-code
UPN=$(az ad signed-in-user show --query userPrincipalName -o tsv)
SUB=$(az account show --query id -o tsv)
KV=kv-lab-$RANDOM$RANDOM           # vault names must be globally unique
az group create --name lab-kv-rg --location centralindia
az keyvault create --name $KV --resource-group lab-kv-rg --location centralindia --enable-rbac-authorization true
SCOPE=$(az keyvault show --name $KV --query id -o tsv)
az role assignment create --assignee "$UPN" --role "Key Vault Secrets Officer" --scope "$SCOPE"
sleep 30                             # role assignments take a moment
az keyvault secret set --vault-name $KV --name demo-secret --value "lab-only-value"
az keyvault secret show --vault-name $KV --name demo-secret --query value -o tsv
az role assignment list --scope "$SCOPE" -o table
az group delete --name lab-kv-rg --yes --no-wait
```

If the role assignment is refused, your account may lack permission on the subscription; note that and read the RBAC documentation instead.

## What you should see
The secret value prints back once you have the role. The assignment list shows only you. After deletion nothing is left to pay for.

## Your exercise (type it yourself, don't copy)
1. Explain in three sentences why RBAC on a vault beats sharing one connection string in a pipeline variable.
RBAC on the vault gives each identity only the permission it needs, so access can be granted, audited and removed per person or pipeline. A shared connection string in a variable lets everyone who sees it do everything and can't be revoked without breaking all users. RBAC also logs who accessed what.

2. Describe how a pipeline could read this secret without storing it (a service connection or managed identity with a role on the vault).
The pipeline uses a service connection or managed identity that has the "Key Vault Secrets User" role on the vault. It authenticates through Entra ID and reads the secret at run time, so the secret value is never stored in the pipeline or repository.

3. List two things you should never do with secrets in pipelines.
-Never print secrets in logs (for example with echo), and never hard-code or commit them in YAML, variables or code. 
-Also avoid long-lived shared tokens that nobody rotates.

## Save your evidence
Paste the role assignment table (redact the sign-in name) and your explanations into **My notes**.
Name                                                 Location      Status
---------------------------------------------------  ------------  ---------
VisualStudioOnline-9CD2337E36DC49059BF743622927B9DB  southindia    Succeeded
lab-kv-rg                                            centralindia  Succeeded

Principal                                    Role                       Scope
-------------------------------------------  -------------------------  --------------------------------------------------------------------------------------------------------------------------------
labadmin@kuldeep2183outlook.onmicrosoft.com  Key Vault Secrets Officer  /subscriptions/c9883c19-9682-49ac-8d18-88afffcf6257/resourceGroups/lab-kv-rg/providers/Microsoft.KeyVault/vaults/kv-lab-79021476

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 42 "azure rbac and key vault"
```

## My notes (fill in before you commit)
- Commands I ran:az login (browser flow), az ad signed-in-user show, az provider register --namespace Microsoft.KeyVault, az group create, az keyvault create --enable-rbac-authorization true, az keyvault show, az role assignment create ("Key Vault Secrets Officer"), az keyvault secret set / show, az role assignment list --scope, az group delete.

- What I learned:A Key Vault with RBAC authorization has no access policies; access is given with Azure roles scoped to the vault. Being Owner of the subscription lets me assign roles, but it does not by itself let me read or write secrets: I had to give my own user "Key Vault Secrets Officer" on the vault, then wait about 30 seconds. The secret value printed back after the role was in place. The role assignment list for the vault showed only my lab user:

  | Principal | Role | Scope |
  |---|---|---|
  | <redacted sign-in name> | Key Vault Secrets Officer | .../resourceGroups/lab-kv-rg/providers/Microsoft.KeyVault/vaults/<vault> |

  Deleting the resource group removed everything, and the vault stays in soft-delete for 90 days at no cost.


- What went wrong and how I fixed it:  
    1. az login --use-device-code failed with AADSTS530035 because security defaults in my tenant block the device code flow; I used the browser flow (az login) with a Lab Admin user in my own tenant instead.
    2. az keyvault create did not create the vault at first (the next commands said the vault was not found and the name could not be resolved) because the Microsoft.KeyVault resource provider was not registered on my new subscription. I ran az provider register --namespace Microsoft.KeyVault, waited until it said Registered, and created the vault again.