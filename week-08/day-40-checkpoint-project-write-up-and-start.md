# Day 40 — Checkpoint: project write-up and start applying

**Week 8 · about 90 minutes · Run in: VS Code + browser**

## Why this matters
Week 8 is when you start applying. Evidence beats claims, so today you polish what a recruiter will actually open.

## Goal today
Finish the project README, update your CV placeholders honestly, and run the ready-to-apply checklist.

## Do this (run each block, then read the output before moving on)
Work through this list on the project repo `devsecops-pipeline-lab`:

1. **README top box:** replace the status text with one honest sentence (personal learning project, deliberately vulnerable app).
2. **Pipeline diagram:** a simple box diagram of the stages (secrets → SAST → SCA → container → DAST) added as an image or Mermaid block.
3. **Before/after table:** findings before, findings after, fix commit links.
4. **Screenshots:** baseline run, enforced failure, final green run (no client or personal data).
5. **What I would do next:** 4 bullet points (Terraform scanning, signed images, secrets in a vault, policy as code).
6. **Pin** `devsecops-training-log` and `devsecops-pipeline-lab` on your GitHub profile.
7. **CV:** open `Kuldeep_Yadav_DevSecOps_Engineer_CV.docx`, replace each yellow placeholder with real numbers and links, and **delete every line you cannot demonstrate live**.

**Ready-to-apply checklist** — answer yes/no to each:
- I can write and explain a short Bash script.
- I can explain each stage of my pipeline and what each tool catches.
- I have a screenshot of an enforced pipeline failing, then passing.
- I built and hardened a Docker image and can explain every change.
- I ran the hardened manifest on kind and OpenShift.
- Every claim on my CV is demonstrable.

## What you should see
If all six checklist answers are yes, start applying to Tier 1 employers from the roadmap page. If not, list the gaps and fix them first.

## Your exercise (type it yourself, don't copy)
1. Have a friend or a recording of yourself explain the project in 2 minutes without notes.
I built a deliberately vulnerable Node app and a pipeline with five security stages: gitleaks for secrets, Semgrep for code, npm audit for dependencies, Trivy for the container image and Kubernetes manifest, and ZAP for the running app. The first scan found one secret, four code issues, eight vulnerable dependencies and 422 high or critical image findings. I fixed them one commit per fix, took the image down to 42, and made the dependency step block the build. I also hardened the manifest and ran it on kind and on OpenShift, where I learned that OpenShift runs containers as a random non-root user, so images need numeric users, writable folders and ports above 1024. Next I would add IaC scanning, signed images and a vault.

2. Send the repo link to one person and ask what was unclear.
Hi, I built a security-pipeline project. Could you spend 5 minutes on the README and tell me what is unclear?

3. Start your application log in the tracker workbook.

## Save your evidence
Commit the updated READMEs. In **My notes** write the checklist with yes/no and the gaps you found.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 40 "week 8 checkpoint"
```

## My notes (fill in before you commit)
- Commands I ran:git log --oneline, README rewrite (status line, Mermaid diagram, before/after table with commit links, screenshots, next steps), pinned two repos, updated CV, checklist.

- What I learned: evidence and honest numbers matter more than claims; I corrected my own earlier "0 misconfigurations" to 20 to 4, and noted that the secret is still in git history and ZAP did not change.

- What went wrong and how I fixed it:the README had a duplicated pasted table, a literal <hash> and a stale 0 to 0 manifest row; I cleaned them up. 

- Checklist: Bash script yes, pipeline stages yes, enforce fail/pass screenshots yes (day-30-enforce-fail.png and day-30-enforce-pass.png), hardened image yes, manifest on kind and OpenShift yes (changed image and port on OpenShift), CV claims demonstrable yes. Gaps: ZAP header warnings not fixed (helmet is planned); only the SCA step is enforced; the old demo secret is still in git history; the 2-minute explanation and the feedback from a friend are still to do.