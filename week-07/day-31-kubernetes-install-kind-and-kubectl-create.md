# Day 31 — Kubernetes: install kind and kubectl, create a cluster

**Week 7 · about 45 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Kubernetes is the platform most containers run on, and OpenShift is Kubernetes with extra security. You will build a private cluster on your laptop in a few minutes.

## Goal today
Install kubectl and kind, create a local cluster, and read its basic status.

## Commands you will learn

| Command | What it does |
|---|---|
| `kind create cluster --name lab` | create a Kubernetes cluster in Docker |
| `kubectl get nodes` | list cluster nodes |
| `kubectl get pods -A` | all pods in all namespaces |
| `kubectl config get-contexts` | which clusters kubectl can talk to |
| `kubectl config current-context` | which cluster the next command will hit |

## Do this (run each block, then read the output before moving on)
```bash
# kubectl (official method)
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
kubectl version --client

# kind: check the current version number at kind.sigs.k8s.io/docs/user/quick-start and put it in place of vX.Y.Z
curl -Lo ./kind https://kind.sigs.k8s.io/dl/vX.Y.Z/kind-linux-amd64
chmod +x ./kind && sudo mv ./kind /usr/local/bin/kind
kind version

kind create cluster --name lab
kubectl cluster-info --context kind-lab
kubectl config current-context
kubectl get nodes -o wide
kubectl get pods -A
```

**Safety habit from day one:** always run `kubectl config current-context` before changing anything. This shell must only ever point at your own `kind-lab` cluster, never at a client or work cluster.

## What you should see
One node in `Ready` state and system pods running in `kube-system`. The current context is `kind-lab`.

## Your exercise (type it yourself, don't copy)
1. Run `docker ps` and find the container that is your Kubernetes 'node'.
2. Create a second cluster named `lab2`, list contexts, switch between them with `kubectl config use-context`, then delete `lab2`.
3. Write in your own words: what is a node, a pod and a namespace?

Node: a machine (physical or virtual) that runs your workloads. In your lab the node is a Docker container; in a real cluster it's a server or VM. The control-plane node also runs the cluster's management components (API server, scheduler, etcd).

Pod: the smallest unit Kubernetes runs. It wraps one or more containers that share a network address and storage, and it lives on a node. Pods are temporary, so if one dies, Kubernetes can replace it.

Namespace: a named partition inside a cluster that groups and separates resources (for example kube-system for the cluster's own pods, default for yours). It's used to organize teams and apply access limits.

## Save your evidence
Paste `kubectl get nodes` and your three definitions into **My notes**.

kuldeepyadav@IN-LT-PF5GKA9R:~$ kubectl get nodes
NAME                STATUS   ROLES           AGE   VERSION
lab-control-plane   Ready    control-plane   25h   v1.37.0

kuldeepyadav@IN-LT-PF5GKA9R:~$ kubectl get nodes -o wide
NAME                STATUS   ROLES           AGE    VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                       KERNEL-VERSION                              CONTAINER-RUNTIME
lab-control-plane   Ready    control-plane   103s   v1.37.0   172.18.0.2    <none>        Debian GNU/Linux 13 (trixie)   6.18.58.1-microsoft-standard-WSL2 (amd64)   containerd://2.3.4

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 31 "kubernetes kind and kubectl"
```

## My notes (fill in before you commit)
- Commands I ran: curl and sudo install for kubectl, kubectl version --client, curl for kind, kind version, kind create cluster --name lab, kubectl cluster-info, kubectl config current-context, kubectl get nodes -o wide, kubectl get pods -A, docker ps, kind create cluster --name lab2, kubectl config get-contexts, kubectl config use-context, kind delete cluster --name lab2.

- What I learned: kind runs a Kubernetes node as a Docker container (lab-control-plane, image kindest/node:v1.37.0). kubectl get nodes: lab-control-plane Ready, control-plane, v1.37.0. Node = a machine that runs workloads. Pod = the smallest unit, containers sharing network and storage on a node. Namespace = a named partition of the cluster (kube-system holds the cluster's own pods). The same kubectl command hits a different cluster depending on the context, so always run kubectl config current-context first.

- What went wrong and how I fixed it: I used the placeholder URL vX.Y.Z for kind, so curl saved the text "Not Found" as the kind file and moved it into /usr/local/bin, which gave "Not: command not found". I removed it and downloaded the real version (found with the GitHub releases API, v0.33.0). The 59 MB kubectl download had landed inside my repo folder, so I deleted it before committing.