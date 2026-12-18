# Day 41 — Azure CLI basics on a personal account

**Week 9 · about 45 minutes · Run in: Ubuntu (WSL) terminal + browser (Azure portal)**

## Why this matters
Most Bangalore DevSecOps roles ask for one cloud. Azure fits your Azure DevOps background.

## Goal today
Install the Azure CLI, sign in to a personal subscription, and create and delete a resource group safely.

## Commands you will learn

| Command | What it does |
|---|---|
| `az login --use-device-code` | sign in |
| `az account show` | which account and tenant am I using |
| `az group create / list / delete` | manage resource groups |
| `az account list-locations -o table` | available regions |
| `Cost Management + Budgets` | set a spending alert in the portal |

## Do this (run each block, then read the output before moving on)
**Use a personal Microsoft account and a personal subscription. Do not sign in with your work account or tenant.** Create a free Azure account at `azure.microsoft.com/free` (a card is normally required for verification). Then in the portal set a **budget alert** (Cost Management → Budgets) before creating anything.

```bash
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
az version
az login --use-device-code           # follow the printed link and code
az account show -o table             # CHECK: tenant/subscription must be your personal ones
az group create --name lab-rg --location centralindia
az group list -o table
az group show --name lab-rg -o json | head -20
az group delete --name lab-rg --yes --no-wait
```

## What you should see
The account output shows your personal subscription. The group appears in the list and disappears after the delete completes.

## Your exercise (type it yourself, don't copy)
1. Create two resource groups with tags: `az group create ... --tags env=lab owner=you`. List them with `--query` to show tags.
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ az group list --query "[?tags.env=='lab'].{Name:name, Env:tags.env, Owner:tags.owner}" -o table
Name     Env    Owner
-------  -----  -------
lab-rg1  lab    kuldeep
lab-rg2  lab    kuldeep
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ az group list -o table
Name                                                 Location      Status
---------------------------------------------------  ------------  ---------
VisualStudioOnline-9CD2337E36DC49059BF743622927B9DB  southindia    Succeeded
lab-rg1                                              centralindia  Succeeded
lab-rg2                                              centralindia  Succeeded
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ 


2. Delete both. Why should every lab resource live in a group you can delete in one command?
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ az group delete --name lab-rg1 --yes --no-wait
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ az group delete --name lab-rg2 --yes --no-wait
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ az group list -o table
Name                                                 Location    Status
---------------------------------------------------  ----------  ---------
VisualStudioOnline-9CD2337E36DC49059BF743622927B9DB  southindia  Succeeded
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ 

every lab resource goes in a group so one delete removes everything inside it. Nothing is left running or billing, and lab work stays apart from real work.


3. Explain what a subscription, a tenant and a resource group are.
-Tenant: your Microsoft Entra directory, the identity boundary for users, apps and sign-in rules.
-Subscription: the billing and access boundary linked to one tenant, where resources are created and paid for.
-Resource group: a container inside a subscription for related resources that share a lifecycle, tags and permissions.


## Save your evidence
Paste `az group list -o table` (before deleting) and your three definitions into **My notes**. Do not paste subscription IDs.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 41 "azure cli basics"
```

## My notes (fill in before you commit)
- Commands I ran:curl installer for Azure CLI, az version, az login (browser flow), az account show, az account list-locations, az group create/list/show/delete, tagged groups with --tags and --query; set a ₹5 monthly budget in Cost Management.

- What I learned:tenant = identity directory, subscription = billing and access boundary, resource group = container with one lifecycle. Deleting the group removes everything in it, so every lab resource lives in a group I can delete in one command.
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ az group list -o table
Name                                                 Location    Status
---------------------------------------------------  ----------  ---------
VisualStudioOnline-9CD2337E36DC49059BF743622927B9DB  southindia  Succeeded

- What went wrong and how I fixed it:az login --use-device-code failed with AADSTS530035 because security defaults in my tenant block device code flow; my personal @outlook.com account also can't register Entra MFA, so I created a second user (Lab Admin) with Owner on my personal subscription, registered MFA for it and logged in with the browser flow (az login) instead. WSL could not open a browser (gio: Operation not supported), so I used wslu/wslview or copied the full login URL. I also typed az login show, which is not valid; the right command is az account show.
