# Day 43 — Terraform basics without any cloud cost

**Week 9 · about 45 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Infrastructure as code is the biggest skill gap in your profile. You will learn the workflow with a local provider first, so nothing costs money.

## Goal today
Install Terraform and run init, plan, apply and destroy on local files.

## Commands you will learn

| Command | What it does |
|---|---|
| `terraform init` | download providers |
| `terraform plan` | preview changes |
| `terraform apply` | make the changes |
| `terraform destroy` | remove what Terraform created |
| `terraform show` | display the state |

## Do this (run each block, then read the output before moving on)
```bash
# Install (HashiCorp's apt repository)
sudo apt update && sudo apt install -y gnupg software-properties-common
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y terraform
terraform version

mkdir -p ~/lab/day43 && cd ~/lab/day43
cat > main.tf <<'EOF'
terraform {
  required_providers {
    local = {
      source = "hashicorp/local"
    }
  }
}

resource "local_file" "greeting" {
  filename = "${path.module}/hello.txt"
  content  = "Hello from Terraform"
}
EOF
terraform init
terraform plan
terraform apply -auto-approve
cat hello.txt
terraform show
terraform destroy -auto-approve
ls
```

## What you should see
`plan` says `1 to add`, `apply` creates `hello.txt`, and `destroy` removes it. Terraform keeps a `terraform.tfstate` file recording what it manages.

## Your exercise (type it yourself, don't copy)
1. Change the content in `main.tf`, run `plan`, and read the diff it shows before applying.
2. Add a second `local_file` resource and apply.
3. Explain in one sentence what the state file is and why it can contain secrets.
the state file is Terraform's record of what it created and the current values of every resource. It can contain secrets because values such as passwords or keys given to resources are stored there in plain text. That's why you must never commit it.

## Save your evidence
Save `main.tf` as `labs/day-43/main.tf`. Do NOT commit `terraform.tfstate` or `.terraform/`.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 43 "terraform basics"
```

## My notes (fill in before you commit)
- Commands I ran: sudo apt update, wget and gpg --dearmor for HashiCorp's key, gpg --fingerprint, repo line with tee, apt install terraform, terraform version, terraform init, plan, apply -auto-approve, show, then exercises (edit main.tf, plan, add a second resource, apply), terraform destroy -auto-approve, ls.

- What I learned: Terraform's workflow is init (download the provider), plan (preview), apply (make it real), destroy (remove what it created). I used the local provider so nothing costs money. plan said 1 to add for hello.txt and apply created it. In exercise when I changed the content, plan showed "-/+ destroy and then create replacement" with "forces replacement", so I learned that some changes recreate the resource, and that reading the plan before applying is how I catch that. In following exercise with a second local_file resource, apply made 2 resources and replaced the first. The state file (terraform.tfstate) is Terraform's record of what it manages and their current values; it can contain secrets in plain text, such as passwords or keys passed to resources, so it must never be committed (I saved only main.tf in labs/day-43). A security note: local_file defaults to file_permission 0777 (world-writable); in a real config I would set file_permission = "0644".

- What went wrong and how I fixed it: The first wget ... | sudo gpg command failed with "sudo: a password is required" because the sudo password prompt got mixed into the pipeline; I ran sudo -v first and repeated it. I checked the key fingerprint against HashiCorp's published value; it matched the current key (HashiCorp changed their signing key in September 2026, so older tutorials show a different fingerprint). I committed with finish-day.sh before filling in these notes, so I am adding them in a second commit.
