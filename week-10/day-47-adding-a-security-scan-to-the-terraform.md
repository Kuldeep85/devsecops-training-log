# Day 47 — Adding a security scan to the Terraform pipeline

**Week 10 · about 45 minutes · Run in: Ubuntu (WSL) terminal + browser (GitHub)**

## Why this matters
Adding a scanner that fails on serious findings turns a formatting check into a real security gate.

## Goal today
Add Trivy config scanning to the workflow and watch it block an insecure change.

## Commands you will learn

| Command | What it does |
|---|---|
| `trivy config --exit-code 1 --severity HIGH,CRITICAL infra` | fail on serious IaC findings |
| `workflow steps` | install then run the scanner |
| `branch protection` | require the check before merge |

## Do this (run each block, then read the output before moving on)
```bash
cd ~/repos/terraform-lab
git switch -c add-security-scan
cp ~/lab/day45/storage.tf infra/storage.tf              # the INSECURE version
```

Add these steps to the end of the job in `.github/workflows/terraform.yml`:

```yaml
      - name: Install Trivy
        run: curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sudo sh -s -- -b /usr/local/bin v0.74.0
        working-directory: .
      - name: Scan infrastructure code
        run: trivy config --severity HIGH,CRITICAL --exit-code 1 infra
```

```bash
git add . && git commit -m "Add insecure storage example and Trivy scan"
git push -u origin add-security-scan
```

Open a PR: the scan should fail. Fix `storage.tf` (TLS 1.2, no public access), push again, and confirm it turns green, then merge.

## What you should see
The first run fails at the scan step with the storage findings; after the fix it passes.

## Your exercise (type it yourself, don't copy)
1. Screenshot the failing and the passing PR checks.
![day-47-scan-failing](../labs/day-47/day-47-scan-failing.png)
![day-47-scan-passing](../labs/day-47/day-47-scan-passing.png)

2. Add an ignore for one finding using a `.trivyignore` file and write why it is acceptable (or why you would never do that).
- An ignore is acceptable when it covers one specific finding, with a reason, an owner and a review date, and a reviewer approves it in a PR.
- I would never ignore the critical TLS or open-network findings just to get a green check.
- I ignored AZU-0058 (storage not geo-redundant) in .trivyignore. LRS is deliberate to keep the lab free, the owner is me, and I will review it by 2027-03-31 or before any production use.

3. Write a 5-line note: what should happen when a scan is flaky or produces a false positive?
1. First read the log and decide whether the scan is flaky (a download, registry or network failure) or a real finding. Don't just re-run until it goes green.
2. If it is a tool or network failure, re-run once, pin the tool version, and fix the pipeline if it keeps happening. Don't remove or bypass the required check.
3. If it is a false positive, confirm it by reading the rule and the code.
4. Then add a narrow ignore (one ID) with a comment giving the reason, owner and review date, approved in a PR.
5. Review ignores regularly so exceptions don't pile up, and report the false positive to the scanner's maintainers.

## Save your evidence
Save the failing/passing screenshots in `labs/day-47/`, and link the PR in **My notes**.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 47 "terraform security scan in ci"
```

## My notes (fill in before you commit)
- Commands I ran: git switch -c add-security-scan, cp of the insecure storage.tf into infra/, trivy config --severity HIGH,CRITICAL --exit-code 1 infra, terraform fmt -check, terraform init -backend=false, terraform validate (on the insecure and the fixed file), edited terraform.yml to add Install Trivy and Scan infrastructure code steps, git add, commit and push, opened a PR, cp of the fixed storage.tf, trivy config infra, created .trivyignore, merged the PR, copied terraform.yml and .trivyignore into labs/day-47.

- What I learned: A scanner step that exits 1 on HIGH and CRITICAL findings turns the pipeline into a security gate. With the insecure storage account the Scan infrastructure code step failed with 3 findings (AZU-0011 and AZU-0012 critical, AZU-0059 high); after setting TLS 1.2 and adding network rules with default Deny it passed with exit code 0. The job has a default working-directory of infra, so the scan step needs working-directory: . to scan the infra path. Provider validation and the scanner catch different things: azurerm v5.16.0 rejected TLS1_0 at terraform validate, but only the scanner flagged the open network default. Committing .terraform.lock.hcl pins the provider version so CI installs the same one I tested. A .trivyignore entry should cover one finding, with a reason, an owner and a review date, approved in a PR; I ignored AZU-0058 (LRS kept for lab cost) and would never ignore the critical TLS or network findings just to get a green check. PR: [paste PR URL]

- What went wrong and how I fixed it: I first copied the fixed storage.tf from Day 45, which would have passed the scan, so I used the saved insecure version instead. The scan step would have looked in infra/infra because of the job's default working directory, so I added working-directory: . to it. terraform validate rejected the insecure file under azurerm v5.16.0 (min_tls_version only allows TLS1_2), which would have failed CI before the scan; I moved the Trivy steps before init and validate so the failure shows on the scan step. The Trivy warning about the missing "environment" variable value is harmless.