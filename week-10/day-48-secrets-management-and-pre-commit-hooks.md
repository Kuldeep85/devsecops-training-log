# Day 48 — Secrets management and pre-commit hooks

**Week 10 · about 50 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Prevention is cheaper than cleanup. A pre-commit hook that blocks secrets before they ever enter Git is a strong, easy-to-demo control.

## Goal today
Install pre-commit with a gitleaks hook and prove it blocks a fake secret.

## Commands you will learn

| Command | What it does |
|---|---|
| `pip install pre-commit` | install the hook manager |
| `.pre-commit-config.yaml` | list the hooks to run |
| `pre-commit install` | enable the hook in a repo |
| `pre-commit run --all-files` | run hooks on everything |
| `git commit` | the hook runs automatically |

## Do this (run each block, then read the output before moving on)
```bash
sudo apt install -y python3-venv          # once
python3 -m venv ~/.venv-tools && source ~/.venv-tools/bin/activate
pip install pre-commit
# gitleaks must already be installed (Day 12): gitleaks version
mkdir -p ~/lab/day48/hookdemo && cd ~/lab/day48/hookdemo
git init -b main
cat > .pre-commit-config.yaml <<'EOF'
repos:
  - repo: local
    hooks:
      - id: gitleaks
        name: gitleaks (staged files)
        entry: gitleaks git --pre-commit --staged --redact --no-banner
        language: system
        pass_filenames: false
EOF
pre-commit install
echo "hello" > README.md && git add . && git commit -m "Add readme"      # passes
# build a fake secret from two halves so this guide contains no secret-looking text
PART_A="wJalrXUtnFEMI/K7MDENG"; PART_B="bPxRfiCYzZ9x8yLkQe"
echo "aws_secret_access_key = \"${PART_A}/${PART_B}\"" > config.txt
git add config.txt
git commit -m "Add config"                                                  # should be blocked
```

(The hook above uses the gitleaks program you installed on Day 12, so it needs no extra downloads. The official hook repository, `https://github.com/gitleaks/gitleaks` with `id: gitleaks`, also works but builds gitleaks on first use, which can take a few minutes.)

## What you should see
The first commit passes. The second is blocked by the gitleaks hook and shows the finding, so the secret never enters history.

## Your exercise (type it yourself, don't copy)
1. Add the same `.pre-commit-config.yaml` to your `devsecops-training-log` repo and run `pre-commit install` there.
2. Explain the three layers: pre-commit hook (developer machine), pipeline scan (shared), and secret rotation (response).
- Pre-commit hook (developer machine): it scans staged changes before the commit exists, so a secret never enters Git history. It gives instant feedback, but it only works locally. A developer can skip it with git commit --no-verify or never install it.
- Pipeline scan (shared): the same kind of scan runs in CI on every pull request. Nobody can skip it, and with branch protection requiring the check, an unsafe change can't merge. It also catches anything the local hook missed.
- Secret rotation (response): if a secret leaks anyway, treat it as compromised. Revoke and rotate it immediately, check logs for use, and only then clean up history. Removing it from Git is not enough, because it may already have been cloned or seen.

3. Write down how Azure DevOps handles secrets: pipeline secret variables, variable groups linked to Key Vault, and Secure Files (like `DownloadSecureFile@1` you see in your own pipelines).
- Secret pipeline variables: a variable marked secret is stored encrypted and masked as *** in logs. A script doesn't receive it automatically; you map it explicitly, for example env: MY_SECRET: $(mySecret).
- Variable groups linked to Key Vault: in Pipelines → Library, a variable group can link secrets from an Azure Key Vault through a service connection. The values are fetched at run time, so rotating a secret in Key Vault needs no pipeline edit. The service connection needs permission to read secrets (the same Key Vault idea you built on Day 42).
- Secure Files: certificates, keystores and signing keys are uploaded to Library → Secure files and stored encrypted. The DownloadSecureFile@1 task copies the file to a temporary path on the agent, which a later step uses as $(name.secureFilePath), and it is removed after the job.

## Save your evidence
Commit `.pre-commit-config.yaml` to the training repo, and paste your three-layer explanation into **My notes**.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 48 "secrets management and pre-commit"
```

## My notes (fill in before you commit)
- Commands I ran: sudo apt install -y python3-venv, python3 -m venv ~/.venv-tools, source activate, pip install pre-commit, mkdir ~/lab/day48/hookdemo, git init, wrote .pre-commit-config.yaml with a local gitleaks hook, pre-commit install, committed a README (hook passed), built a fake secret from two variables, git add config.txt, git commit (hook blocked it), cleaned up the demo, copied .pre-commit-config.yaml into the training repo and ran pre-commit install.

- What I learned: A pre-commit hook runs gitleaks on staged changes and blocks the commit, so the secret never enters Git history. 
Layers: 
(1) the pre-commit hook on the developer machine gives fast feedback but can be skipped with --no-verify; 
(2) the pipeline scan is shared and enforced by required checks, so it catches what the hook misses; 
(3) rotation is the response when a secret leaks anyway: revoke and rotate first, then clean up history. In Azure DevOps, secrets live in secret pipeline variables (masked, mapped explicitly), variable groups linked to Key Vault (fetched at run time), and Secure Files used with DownloadSecureFile@1. The hook in this repo only scans staged changes, so a full scan still needs gitleaks git .

- What went wrong and how I fixed it: I typed "pip nstall pre-commit" and got "unknown command"; I re-ran it as pip install pre-commit. 
