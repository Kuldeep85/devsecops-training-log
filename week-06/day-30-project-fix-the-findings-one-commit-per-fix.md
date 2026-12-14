# Day 30 — Project: fix the findings, one commit per fix

**Week 6 · about 90 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Finding problems is half the job. Fixing them cleanly, with one commit per fix and a clear message, shows engineering discipline.

## Goal today
Fix the secret, SQL injection and XSS in the demo app, and re-run the scans.

## Commands you will learn

| Command | What it does |
|---|---|
| `process.env.API_KEY` | read a secret from the environment |
| `db.query(sql, [params])` | parameterised query |
| `res.json({...})` | return data, not raw HTML |
| `git commit per fix` | small, reviewable changes |
| `.gitleaksignore` | record a fingerprint of a known, already-rotated finding |

## Do this (run each block, then read the output before moving on)
```bash
cd ~/repos/devsecops-pipeline-lab
git switch -c fix/security-findings
code app/server.js
```

Make these edits, **committing after each one**:

```js
// 1. Secret: read from the environment (add .env to .gitignore, never commit it)
const API_KEY = process.env.API_KEY;

// 2. SQL injection: parameterised query (update the stub so it accepts params)
const db = { query: (sql, params) => ({ sql, params, rows: [] }) };
app.get('/user', (req, res) => {
  const result = db.query('SELECT * FROM users WHERE name = ?', [req.query.name]);
  res.json(result);
});

// 3. XSS: return JSON instead of building HTML from user input
app.get('/hello', (req, res) => {
  res.json({ message: 'Hello ' + String(req.query.name || 'guest') });
});
```

```bash
git commit -am "Fix: read API key from environment"    # after edit 1, and so on for 2 and 3
make sast
make secrets        # still flags the OLD commit: that is expected
```

The secret is still in Git **history**. Copy the `Fingerprint` from the gitleaks output into a `.gitleaksignore` file and commit it, and write in the findings log that a *real* key would have been **rotated** first. Then open a pull request and squash-merge it.

## What you should see
Semgrep no longer reports the SQL injection or XSS. `make secrets` reports nothing new after the fingerprint is ignored. Your PR history shows one commit per fix.

## Your exercise (type it yourself, don't copy)
1. Weekend: update dependencies (`cd app && npm install express@latest lodash@latest`), commit the lockfile, re-run `make sca`, and record anything left.
Done: upgraded express and lodash to the latest versions and committed the lockfile (66e5131). make sca now reports 0 vulnerabilities (before: 8, 3 low and 5 high). Nothing left.

2. Weekend: copy `app/Dockerfile.hardened` over `app/Dockerfile`, re-run `make container`, record the 'after' numbers.
Done: copied Dockerfile.hardened over Dockerfile (825f3c7: node:22-alpine, non-root user, npm ci --omit=dev). make container after: 42 HIGH/CRITICAL (41 HIGH, 1 CRITICAL) versus 422 before. All 35 Node.js findings are in the npm bundled with the base image, and none are in app/node_modules.

3. Weekend: set `ENFORCE` to `true`, open a PR that re-introduces a vulnerable dependency, and screenshot the pipeline failing; then revert and screenshot it passing.
3. Done: I enforced only the SCA step (ENFORCE=true on the npm audit step in both pipelines) because the container scan still has 42 base-image findings. A PR that re-introduced lodash 4.17.15 turned the check red with "found issues and ENFORCE=true -> failing the build". Reverting it turned the check green. Screenshots: evidence/day-30-enforce-fail.png and evidence/day-30-enforce-pass.png.

## Save your evidence
Merge the PR. Your repo now contains the before/after evidence. Update `docs/findings-log.md` with fix commits and re-scan results.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 30 "project fix findings"
```

## My notes (fill in before you commit)
- Commands I ran: git switch -c, code, git commit -am (one per fix), make sast, make secrets, python3 json read of the gitleaks fingerprint, git push, PR squash-merge, npm install express@latest lodash@latest, make sca, make container, make dast

- What I learned: deleting a secret from code doesn't remove it from Git history, so gitleaks still flags the old commit. For a real key you rotate it first, then record the fingerprint in .gitleaksignore. One commit per fix keeps reviews small. Upgrading dependencies took npm audit from 8 to 0, and a hardened non-root Alpine image took Trivy from 422 to 42. The remaining 42 are in the base image's own tools (npm), not my app's code. Both Azure Pipelines and GitHub Actions ran automatically on the pull request. the ZAP baseline said "clean" while showing 4 warnings, and it only crawled 3 URLs, so DAST needs a proper target to prove anything. Enforce gates one scan at a time: turn them on once that scan is clean, otherwise the pipeline blocks everyone

- What went wrong and how I fixed it: git switch main was blocked by an uncommitted comment edit, fixed with git stash and then git stash pop on a new branch; I was stuck in the git pager (the ":" prompt) until I pressed q; I committed the SQL stub fix twice (the squash-merge tidied it); express@latest needs a newer Node than node:16, so the hardened node:22 image was needed.
