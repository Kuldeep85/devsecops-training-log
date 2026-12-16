# Day 36 — OpenShift: the free Developer Sandbox and the oc client

**Week 8 · about 60 minutes · Run in: Ubuntu (WSL) terminal + browser (Red Hat)**

## Why this matters
OpenShift appears in your work already. Practising on Red Hat's free sandbox lets you learn the same `oc` commands safely, on a cluster that belongs to you.

## Goal today
Create a Red Hat account, start the Developer Sandbox, install `oc`, and log in from your Ubuntu terminal using a separate kubeconfig.

## Commands you will learn

| Command | What it does |
|---|---|
| `oc login --token=... --server=...` | log in to a cluster |
| `oc whoami` | who am I logged in as |
| `oc project` | which project (namespace) am I in |
| `oc status` | summary of what runs in the project |
| `export KUBECONFIG=file` | keep each cluster's credentials in a separate file |

## Do this (run each block, then read the output before moving on)
1. Go to `developers.redhat.com/developer-sandbox`, create a free Red Hat account and start the sandbox. (Red Hat describes it as a free cluster for 30 days with one project and small resource limits; it may ask you to verify a phone number.)
2. In the OpenShift web console click your name (top right) → **Copy login command** → **Display Token** and keep that page open.

```bash
mkdir -p ~/lab/day36 && cd ~/lab/day36
# Download the oc client: in the console use the ? menu -> Command line tools, or:
curl -LO https://mirror.openshift.com/pub/openshift-v4/clients/ocp/stable/openshift-client-linux.tar.gz
tar xzf openshift-client-linux.tar.gz oc
sudo mv oc /usr/local/bin/
oc version --client

# Keep this cluster's credentials separate from kind and from anything work-related
mkdir -p ~/.kube
export KUBECONFIG=~/.kube/sandbox-config
# Paste the "oc login --token=... --server=..." line you copied from the console
oc whoami
oc project
oc status
oc get all
```

**Never** paste the token into GitHub, notes or screenshots. It expires, but treat it like a password.

## What you should see
`oc whoami` prints your sandbox user name, `oc project` shows something like `<user>-dev`, and `oc status` says there is nothing deployed yet.

## Your exercise (type it yourself, don't copy)
1. Open a **new** terminal (without the `KUBECONFIG` export) and run `oc whoami` to see that it is *not* logged in. Explain why separate kubeconfig files reduce the risk of running a command against the wrong cluster.
-Each cluster's server address and token live in their own file, so a terminal only reaches a cluster if I deliberately point it there with export KUBECONFIG=....
-A mistaken command, such as delete or apply, can only hit the cluster in that terminal's file, not a client or work cluster that happens to be the "current context" in a shared file.
-Opening a new terminal without the variable puts me back on a safe default, and I can see which cluster I'm on by running oc whoami --show-server.

2. Run `oc get projects`. How many projects do you see?
3 projects
kuldeepyadav@IN-LT-PF5GKA9R:~/lab/day36$ oc get projects
NAME                                 DISPLAY NAME      STATUS
kuldeep2183-dev                      kuldeep2183-dev   Active
openshift-virtualization-os-images                     Active
sandbox-shared-models                                  Active

3. Write down the differences you notice between `oc` and `kubectl` commands you know (`oc login`, `oc project`).
-oc login --token --server logs in to the cluster and writes the kubeconfig for you. With kubectl I set up a context from a file.
-oc project <name> switches the working namespace. With kubectl I used kubectl config set-context --current --namespace=... or -n.
-oc has OpenShift extras: Projects, Routes, DeploymentConfigs (deprecated, per the warning) and oc new-app.
-oc whoami shows the login. kubectl has no direct equivalent (it was kubectl auth whoami on newer versions).
-oc also accepts the usual get, describe, apply and logs, so what I learned on kind transfers.

## Save your evidence
Paste `oc whoami` and `oc status` (redact the user name if you like) and your separate-kubeconfig explanation into **My notes**. Not the token.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 36 "openshift sandbox and oc login"
```

## My notes (fill in before you commit)
- Commands I ran:curl and tar to download oc, sudo mv oc /usr/local/bin, oc version --client, export KUBECONFIG=~/.kube/sandbox-config, oc login (token redacted), oc whoami, oc project, oc status, oc get all, oc get projects, new terminal without KUBECONFIG.

- What I learned:the Red Hat Developer Sandbox is a free OpenShift cluster; the login command comes from the OpenShift web console, not from the sandbox catalog page. oc version 5.0.4, user <redacted>, project <redacted>-dev, oc status shows no resources yet. Using a separate kubeconfig keeps the sandbox login away from kind and work clusters, so a command can only hit the cluster I deliberately selected.

kuldeepyadav@IN-LT-PF5GKA9R:~/lab/day36$ oc get projects
NAME                                 DISPLAY NAME      STATUS
kuldeep2183-dev                      kuldeep2183-dev   Active
openshift-virtualization-os-images                     Active
sandbox-shared-models                                  Active

- What went wrong and how I fixed it: I looked for Copy login command on the sandbox catalog page; it only appears in the OpenShift console after clicking Try it on the OpenShift card. 

