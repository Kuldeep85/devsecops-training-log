# Day 37 — OpenShift: deploy an app, logs, shell and routes

**Week 8 · about 60 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Deploying, reading logs and opening a shell in a pod are exactly what you would do when supporting an OpenShift-hosted application.

## Goal today
Deploy a sample app, inspect it, expose it with a route and clean up.

## Commands you will learn

| Command | What it does |
|---|---|
| `oc new-app <source> --name x` | build and deploy an app |
| `oc get pods / oc logs -f pod` | list pods / follow logs |
| `oc rsh pod` | open a shell inside a pod |
| `oc expose svc/x` | create a public route |
| `oc get route` | show the URL |
| `oc delete all -l app=x` | remove everything the app created |

## Do this (run each block, then read the output before moving on)
```bash
export KUBECONFIG=~/.kube/sandbox-config      # every new terminal
oc whoami

oc new-app https://github.com/sclorg/nodejs-ex.git --name nodejs-ex
oc get pods -w                                  # wait for Running, then Ctrl+C
oc logs -f buildconfig/nodejs-ex                # the build log (Ctrl+C to leave)
oc get pods
POD=$(oc get pods -l deployment=nodejs-ex -o jsonpath='{.items[0].metadata.name}')
oc logs $POD
oc rsh $POD
#   inside: whoami ; id ; exit          <- note the user is NOT root
oc expose svc/nodejs-ex
oc get route nodejs-ex
curl -I http://$(oc get route nodejs-ex -o jsonpath='{.spec.host}')
oc delete all -l app=nodejs-ex
```

If a command or the sample repository has changed, use the current Red Hat Developer Sandbox getting-started guide; the ideas stay the same.

## What you should see
The build completes, a pod runs, and `id` inside it shows a **random non-root user id**. `curl -I` returns HTTP 200 from the route.

## Your exercise (type it yourself, don't copy)
1. Explain why the user inside the pod is not root (OpenShift assigns an arbitrary non-root UID by default).
OpenShift's default security policy (the restricted SCC) assigns each project a range of user IDs and runs every container as a random UID from it. The image doesn't choose the user, so even an image built to run as root gets a non-root user. If the container is compromised, the attacker has no root privileges on the node. The group is 0 (root group) so the app can write to the directories it needs, but that doesn't make it root.

2. Use `oc describe pod $POD` and find the image, the node and the events.
Image: image-registry.openshift-image-registry.svc:5000/kuldeep2183-dev/nodejs-ex@sha256:987f453c.... It comes from OpenShift's internal registry and is pinned by digest.
Node: ip-10-0-45-122.ec2.internal.
Events: Scheduled, AddedInterface, Pulling, Pulled (2.085s, 729 MB), Created, Started. This is a healthy start.

3. List the `oc` command you used for each of: see pods, see logs, open a shell, see the URL.
See pods: oc get pods
See logs: oc logs $POD (build logs: oc logs -f buildconfig/nodejs-ex)
Open a shell: oc rsh $POD
See the URL: oc get route nodejs-ex

## Save your evidence
Paste the `id` output from inside the pod and your explanation into **My notes**.

kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ oc exec $POD -- id
uid=1006870000(1006870000) gid=0(root) groups=0(root),1006870000

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 37 "openshift deploy logs and routes"
```

## My notes (fill in before you commit)
- Commands I ran: export KUBECONFIG=~/.kube/sandbox-config, oc whoami, oc new-app https://github.com/sclorg/nodejs-ex.git --name nodejs-ex, oc get pods -w, oc logs -f buildconfig/nodejs-ex, oc get pods, oc logs, oc rsh, oc describe pod, oc expose svc/nodejs-ex, oc get route, curl -I, oc exec $POD -- id, oc delete all -l app=nodejs-ex.

- What I learned: oc new-app built the app from source (S2I) and created an ImageStream, BuildConfig, Deployment and Service; oc expose created a public Route and curl returned HTTP/1.1 200 OK. Inside the pod, id printed: [paste your id line]. OpenShift assigns a random non-root UID from the project's range, so the pod is not root even if the image would be; a root-only image would fail. The pod ran on node ip-10-0-45-122.ec2.internal with an image from the internal registry pinned by digest (sha256:987f453c...). The app log showed ECONNREFUSED on port 5432 because the sample expects a PostgreSQL database; the pod still ran. The build printed 72 npm vulnerabilities (22 after pruning dev dependencies, 1 critical) and was not blocked, so I need my own scan gate. I deleted the app after the route test because it was a public URL for a sample app with known vulnerabilities.

- What went wrong and how I fixed it:
1. oc rsh opened a shell inside the pod and I thought the terminal was stuck; Ctrl+C does not leave it, exit does. 
2. After exit my terminal closed and I continued in a second terminal with no KUBECONFIG, so oc talked to my kind cluster (oc whoami showed kubernetes-admin) and oc expose failed with "services not found". I fixed it with export KUBECONFIG=~/.kube/sandbox-config and checked oc whoami before continuing. 
3. I deleted the app before capturing the id output (oc exec said the pod was not found), so I redeployed it, ran oc exec $POD -- id, then deleted it again.