# Day 50 — Supply chain basics: SBOMs, pinned versions and digests

**Week 10 · about 45 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Software supply-chain security is a headline topic. Pinning versions and producing SBOMs are simple, demonstrable controls.

## Goal today
Generate an SBOM, scan it, pin an image by digest, and understand lockfiles.

## Commands you will learn

| Command | What it does |
|---|---|
| `trivy image --format cyclonedx` | produce an SBOM |
| `trivy sbom sbom.json` | scan an SBOM |
| `docker inspect --format '{{index .RepoDigests 0}}'` | get an image's digest |
| `npm ci` | install exactly what the lockfile says |
| `image@sha256:...` | pin by content, not by a movable tag |

## Do this (run each block, then read the output before moving on)
```bash
mkdir -p ~/lab/day50 && cd ~/lab/day50
docker pull nginx:1.27-alpine
trivy image --format cyclonedx --output sbom.json nginx:1.27-alpine
trivy sbom --severity HIGH,CRITICAL sbom.json | tail -15

DIGEST=$(docker inspect --format '{{index .RepoDigests 0}}' nginx:1.27-alpine)
echo "$DIGEST"
docker run --rm "$DIGEST" nginx -v

# Lockfiles: npm ci installs exactly what package-lock.json says
cd ~/repos/devsecops-pipeline-lab/app
npm ci
npm ls --depth=0
```

## What you should see
The SBOM can be scanned later without re-pulling the image. Running by digest always gives the exact same image bytes, unlike a tag that can move.

## Your exercise (type it yourself, don't copy)
1. Explain in two sentences why `latest` is risky in production.
latest is a tag that moves, so the same Dockerfile or manifest can pull a different image tomorrow than it did today, which makes builds and rollbacks unrepeatable and lets an untested or even compromised version reach production. Pin a specific version, or a digest for the strongest guarantee, so production runs exactly what was tested and scanned.

2. Explain why `npm ci` is preferred over `npm install` in pipelines.
-npm ci installs exactly what package-lock.json says. It deletes node_modules first, fails if the lockfile and package.json disagree, and never changes the lockfile, so every pipeline run gets identical dependencies and the versions you scanned are the ones you ship. 
-npm install can pick newer versions within the allowed ranges and rewrite the lockfile, so builds can silently differ.

3. In one paragraph, describe what image signing (for example cosign) would add.
A digest proves the bytes are unchanged, but not who built them. Signing an image with cosign adds a signature, stored next to the image in the registry, that ties it to a key or to the CI pipeline's identity. At deploy time a policy (for example in Kubernetes) can verify the signature and refuse any image that wasn't built and signed by my pipeline. That stops a swapped or tampered image from running even if someone can push to the registry. Signatures can also carry attestations such as the SBOM.

## Save your evidence
Paste the digest line (it is public information) and your three explanations into **My notes**.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 50 "supply chain basics"
```

## My notes (fill in before you commit)
- Commands I ran: mkdir ~/lab/day50, docker pull nginx:1.27-alpine, trivy image --format cyclonedx --output sbom.json nginx:1.27-alpine, trivy sbom --severity HIGH,CRITICAL sbom.json, DIGEST=$(docker inspect --format '{{index .RepoDigests 0}}' nginx:1.27-alpine), docker run --rm "$DIGEST" nginx -v, npm ci, npm ls --depth=0.

- What I learned: An SBOM is a list of what is inside an image (68 Alpine packages for nginx:1.27-alpine), and it can be scanned later without pulling the image again; the scan found 80 HIGH or CRITICAL issues, for example in zlib and tiff, with fixed versions available. Trivy also warned that Alpine 3.21.3 is no longer supported, so pinning a version gives reproducibility but not safety: pinned bases still need regular updates. Digest: nginx@sha256:65645c7bb6a0661892a8b03b89d0743208a18dd2f3f17a54ef4b76fb8e2f2a10. Running by digest gave nginx 1.27.5, the exact same bytes every time, unlike a tag that can move. npm ci installed 66 packages from the lockfile with 0 vulnerabilities (express 5.3.0, lodash 4.18.1). Exercise 154: [your answer]. 

- What went wrong and how I fixed it: Nothing failed. The first trivy sbom run downloaded the vulnerability database (about 150 MiB), and tail -15 hid the total count so I counted it separately with jq. npm ls showed a Windows path, so npm was the Windows version running through WSL. I installed Node with nvm inside WSL and re-ran npm ci with the same result