# Day 38 — OpenShift: port-forward, events and why root images fail

**Week 8 · about 60 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
You already use `oc port-forward` at work. Today you master it on your own app, plus the debugging commands you reach for when a pod will not start.

## Goal today
Use port-forward, events and describe to debug, and see OpenShift refuse a root container.

## Commands you will learn

| Command | What it does |
|---|---|
| `oc port-forward pod/x 8080:8080` | tunnel a pod port to your laptop |
| `oc get events --sort-by=.lastTimestamp` | recent cluster events |
| `oc describe pod x` | details and events of one pod |
| `oc logs --previous pod` | logs of the crashed container |
| `oc get pod x -o yaml` | full pod spec |

## Do this (run each block, then read the output before moving on)
```bash
export KUBECONFIG=~/.kube/sandbox-config
oc new-app https://github.com/sclorg/nodejs-ex.git --name nodejs-ex
oc get pods -w
POD=$(oc get pods -l deployment=nodejs-ex -o jsonpath='{.items[0].metadata.name}')

oc port-forward pod/$POD 8081:8080 &
sleep 2 && curl -I http://localhost:8081
kill %1

oc get events --sort-by=.lastTimestamp | tail -10
oc get pod $POD -o yaml | grep -A6 securityContext

# Try a root-only image: OpenShift's default security policy should stop it
oc create deployment root-test --image=nginx:1.27
sleep 15
oc get pods
oc describe pod -l app=root-test | tail -15
oc logs -l app=root-test --tail=5
oc delete deployment root-test
oc delete all -l app=nodejs-ex
```

## What you should see
The port-forward works exactly like the one you use at work. The plain `nginx` deployment fails or crash-loops with a permission error (for example writing to `/var/cache/nginx`), because OpenShift runs it as a random non-root user.

## Your exercise (type it yourself, don't copy)
1. Explain in three sentences why an image that works on plain Docker can fail on OpenShift, and what you would change in the Dockerfile (numeric non-root USER, writable folders, ports above 1024).
An image that runs on plain Docker often assumes it runs as root, so it writes to folders like /var/cache/nginx and binds to port 80. OpenShift runs containers as a random non-root user, so the same image fails with permission errors, as my root-test did. To fix it I would set a numeric non-root USER in the Dockerfile, make the writable folders owned by group 0 and group-writable (chgrp -R 0 and chmod -R g=u), and use a port above 1024 such as 8080.

2. Write the steps you take when a pod is `CrashLoopBackOff` (events → describe → logs → previous logs).
-oc get pods to see the status and restart count.
-oc get events --sort-by=.lastTimestamp | tail to see recent cluster events.
-oc describe pod <pod> to check the image, node, state and events (look for BackOff or failed probes).
-oc logs <pod> for the current container's output.
-oc logs --previous <pod> for the crashed container's output, which is the one that usually has the error.
-oc get pod <pod> -o yaml to check the security context, volumes, resources and environment.
-Fix the cause, such as the image, the permissions or a missing config, then redeploy and check again.

3. Note which commands were denied (`Forbidden`) in the sandbox. Being denied is expected and is itself a good security lesson.
I did not get any Forbidden errors from the API in the commands I ran. The "denial" I hit was at the container level: the root-test pod was refused the permissions it expected (Permission denied on /var/cache/nginx) because OpenShift runs it as a random non-root user.

## Save your evidence
Save your troubleshooting steps as `labs/day-38/pod-troubleshooting.md` and paste the security-policy explanation into **My notes**.

curl -I http://localhost:8081
Handling connection for 8081
HTTP/1.1 200 OK
X-Powered-By: Express
Accept-Ranges: bytes
Cache-Control: public, max-age=0
Last-Modified: Fri, 18 Dec 2026 06:13:22 GMT
ETag: W/"12f4-1a287c89fd0"
Content-Type: text/html; charset=UTF-8
Content-Length: 4852
Date: Fri, 18 Dec 2026 06:31:38 GMT
Connection: keep-alive
Keep-Alive: timeout=5

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 38 "openshift port-forward and events"
```

## My notes (fill in before you commit)
- Commands I ran:export KUBECONFIG=~/.kube/sandbox-config, oc login (token redacted), oc new-app, oc get pods -w, oc port-forward pod/$POD 8081:8080 &, curl -I http://localhost:8081, kill %1, oc get events --sort-by=.lastTimestamp, oc get pod -o yaml | grep -A6 securityContext, oc create deployment root-test --image=nginx:1.27, oc describe pod -l app=root-test, oc logs -l app=root-test, oc delete deployment, oc delete all -l app=nodejs-ex, oc logout.

- What I learned:oc port-forward with & runs the tunnel in the background, so the prompt returns and the tunnel stays open until kill %1. A plain nginx image went to Error/BackOff on OpenShift because it ran as a random non-root user and could not write /var/cache/nginx (Permission denied). For a CrashLoopBackOff I check events, describe, logs, then logs --previous. To make an image work on OpenShift: numeric non-root USER, group-writable folders, port above 1024. No Forbidden errors from the API this time; the denial was Permission denied inside the container.

- What went wrong and how I fixed it:oc new-app failed with "You must be logged in to the server (Unauthorized)" because the sandbox token had expired; I logged in again with a new login command. I accidentally pasted a full login command with the token into a chat log, so I ran oc logout to invalidate it and will redact tokens as "..." in future.