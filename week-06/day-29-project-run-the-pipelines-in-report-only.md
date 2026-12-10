# Day 29 — Project: run the pipelines in report-only mode

**Week 6 · about 75 minutes · Run in: Ubuntu (WSL) terminal + browser (GitHub and Azure DevOps personal org)**

## Why this matters
Starting in report-only mode and then enforcing is how real teams roll out security gates without blocking everyone. It is also a great interview story.

## Goal today
Run the same scans in GitHub Actions and Azure DevOps and download the reports.

## Commands you will learn

| Command | What it does |
|---|---|
| `git push` | triggers the GitHub Actions workflow |
| `Actions → run → Artifacts` | download reports |
| `Pipelines → New pipeline → azure-pipelines.yml` | create the Azure DevOps pipeline |
| `Pipelines → run → Artifacts` | download reports |

## Do this (run each block, then read the output before moving on)
```bash
cd ~/repos/devsecops-pipeline-lab
git status
git push          # if anything is unpushed
```

1. **GitHub:** open the **Actions** tab. Open the `devsecops` run and read every step. Download the `security-reports` artifact.
2. **Azure DevOps (personal org):** **Pipelines → New pipeline → GitHub → this repo → Existing Azure Pipelines YAML file → `/azure-pipelines.yml` → Run.** (Use `pool: name: Default` if you have no hosted agent.)
3. Compare: which scans behave differently on the two platforms?

Take screenshots of both run summaries (green build, with warnings in the log).

## What you should see
Both builds are green even though the scans find problems, because `ENFORCE` is `false`. The log lines say `WARNING: ... found issues (report-only mode)`.

## Your exercise (type it yourself, don't copy)
1. Fix any tool/pipeline errors that show up (path, permissions, missing Docker). Write each error and fix into the log.
Errors and fixes: (a) docker build failed at `npm ci` ("Cannot read property 'express' of undefined"): node:14 ships npm 6, which can't read my lockfile → changed the base image to node:16. (b) Trivy then crashed with "No such image: demo-app:local" but the report-only script still printed "found issues", so a crashed scan looks like a finding. (c) Windows couldn't open \\wsl$ path: my distro is Ubuntu-24.04 and the path needs two backslashes → opened the folder with `explorer.exe .` from WSL.

2. Add a README section with a small table: scan → tool → finding count.
README table added: gitleaks 1, Semgrep 4, npm audit 8, Trivy image 422 HIGH/CRITICAL, Trivy config 0, ZAP 3 alerts plus 1 informational.

3. Add the GitHub Actions status badge to the project README.
GitHub Actions badge added to the README (workflow devsecops.yml).

## Save your evidence
Put both screenshots in `evidence/`, update the README, commit and push.
![GitHub Actions run](../evidence/day-29-github-run.png)
![Azure DevOps run](../evidence/day-29-azure-run.png)


Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 29 "project pipelines report-only"
```

## My notes (fill in before you commit)
- Commands I ran: git status, git push, make dast, explorer.exe ., a GitHub Actions run and an Azure DevOps run (self-hosted agent, pool Default).

- What I learned: in report-only mode both builds stay green while the logs say "found issues (report-only mode)", so a team can switch scans on without blocking everyone, then enforce later. SAST and DAST find different things: Semgrep found SQL injection and XSS in the code, but ZAP's passive baseline only found weak headers (CSP, Permissions-Policy, X-Powered-By). GitHub took about 2m 15s and Azure about 5m on my own machine; [what else differed, e.g. where the artifacts are or which tools were installed].

- What went wrong and how I fixed it: npm ci failed on node:14 (npm 6 can't read my lockfile) so I moved to node:16; a failed Trivy scan still printed "found issues" in report-only mode; the \\wsl$ path failed because my distro is Ubuntu-24.04, fixed by running explorer.exe . from WSL.
