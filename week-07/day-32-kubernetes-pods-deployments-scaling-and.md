# Day 32 — Kubernetes: pods, deployments, scaling and rollouts

**Week 7 · about 45 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
Deployments, scaling and rollbacks are what Kubernetes exists to do, and they are daily topics in DevOps roles.

## Goal today
Create a deployment, scale it, inspect pods, watch self-healing, and roll an update back.

## Commands you will learn

| Command | What it does |
|---|---|
| `kubectl create deployment` | create a deployment |
| `kubectl scale --replicas=3` | change the number of copies |
| `kubectl describe / logs / exec` | inspect a pod |
| `kubectl set image` | change the image (a rollout) |
| `kubectl rollout status / history / undo` | watch and reverse rollouts |

## Do this (run each block, then read the output before moving on)
```bash
kubectl create deployment web --image=nginx:1.25 --replicas=2
kubectl get deploy,pods
kubectl scale deployment web --replicas=3
kubectl get pods
POD=$(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')
kubectl describe pod $POD | head -30
kubectl logs $POD
kubectl exec -it $POD -- sh -c 'whoami; nginx -v'

# Self-healing: delete a pod and watch a new one appear
kubectl delete pod $POD
kubectl get pods

# Rollout and rollback
kubectl set image deployment/web nginx=nginx:1.27
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
kubectl describe deployment web | grep Image
```

## What you should see
Three pods run; after you delete one, Kubernetes immediately creates a replacement. After `rollout undo` the image is back to `nginx:1.25`.

## Your exercise (type it yourself, don't copy)
1. Set an image that does not exist (`nginx:does-not-exist`), watch the pod fail (`ImagePullBackOff`), read `kubectl describe`, then fix it with `rollout undo`.
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ kubectl get pods
NAME                   READY   STATUS         RESTARTS   AGE
web-7bfb4bc78d-4hlkm   1/1     Running        0          6m13s
web-7bfb4bc78d-f8lm9   1/1     Running        0          6m12s
web-7bfb4bc78d-hw4t6   1/1     Running        0          6m12s
web-85bbdcddc7-9psgh   0/1     ErrImagePull   0          9s
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ kubectl rollout status deployment/web --timeout=30s
Waiting for deployment "web" rollout to finish: 1 out of 3 new replicas have been updated...
error: timed out waiting for the condition
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ kubectl get pods
NAME                   READY   STATUS             RESTARTS   AGE
web-7bfb4bc78d-4hlkm   1/1     Running            0          7m42s
web-7bfb4bc78d-f8lm9   1/1     Running            0          7m41s
web-7bfb4bc78d-hw4t6   1/1     Running            0          7m41s
web-85bbdcddc7-9psgh   0/1     ImagePullBackOff   0          98s
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ BAD=$(kubectl get pods | grep -E 'ErrImagePull|ImagePullBackOff' | head -1 | awk '{print $1}')
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ kubectl describe pod $BAD | tail -15
    Optional:                false
    DownwardAPI:             true
QoS Class:                   BestEffort
Node-Selectors:              <none>
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
Events:
  Type     Reason     Age                  From               Message
  ----     ------     ----                 ----               -------
  Normal   Scheduled  3m27s                default-scheduler  Successfully assigned default/web-85bbdcddc7-9psgh to lab-control-plane
  Normal   Pulling    27s (x5 over 3m27s)  kubelet            spec.containers{nginx}: Pulling image "nginx:does-not-exist"
  Warning  Failed     26s (x5 over 3m26s)  kubelet            spec.containers{nginx}: Failed to pull image "nginx:does-not-exist": rpc error: code = NotFound desc = failed to pull and unpack image "docker.io/library/nginx:does-not-exist": failed to resolve reference "docker.io/library/nginx:does-not-exist": docker.io/library/nginx:does-not-exist: not found
  Warning  Failed     26s (x5 over 3m26s)  kubelet            spec.containers{nginx}: Error: ErrImagePull
  Normal   BackOff    1s (x12 over 3m26s)  kubelet            spec.containers{nginx}: Back-off pulling image "nginx:does-not-exist"
  Warning  Failed     1s (x12 over 3m26s)  kubelet            spec.containers{nginx}: Error: ImagePullBackOff
kuldeepyadav@IN-LT-PF5GKA9R:~/repos/devsecops-training-log$ 

2. Scale to 0 and back to 2. What happens to the pods? the pods go to Terminating and then vanish (No resources found in default namespace). The deployment still exists, showing 0/0. After scaling to 2, two brand-new pods with new names appear. The old pods aren't brought back. Pods are disposable, and the Deployment is the record of what you want.

3. Explain why running `nginx` as root here is a problem you will fix on Day 35.
whoami printed root inside the nginx pod, so any attacker who gets code running in that container is root inside it.
Root can change files, install tools and read everything the container can see. If the pod also has extra rights (privileged, host mounts, many capabilities), root can help an attacker escape to the node.
It breaks least privilege. The official nginx image runs as root mainly so it can listen on port 80. On Day 35 you fix this with a security context (runAsNonRoot, a non-root user, dropped capabilities) and a non-privileged port.

## Save your evidence
Paste the `ImagePullBackOff` event message and your explanation into **My notes**.


Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 32 "kubernetes deployments and scaling"
```

## My notes (fill in before you commit)
- Commands I ran: kubectl create deployment, get deploy,pods, scale, describe, logs, exec, delete pod, set image, rollout status/history/undo, describe deployment | grep Image, plus the bad-image test (set image nginx:does-not-exist, describe pod | tail, rollout undo) and scale to 0 and back to 2.

- What I learned: a Deployment keeps the desired number of pods running, so when I deleted a pod a replacement appeared in seconds. A rolling update with a bad image leaves the old healthy pods running while the new pod sits in ImagePullBackOff, so one typo does not take the app down. rollout undo restores the previous image (and creates a new revision). Scaling to 0 removes the pods but not the Deployment, and scaling back creates new pods with new names. ImagePullBackOff event: [paste your real message from kubectl describe]. Running nginx as root is a risk because a compromised container process is root inside it; I will fix it on Day 35 with a security context.

- What went wrong and how I fixed it: I typed kubectl desctibe, and kubectl suggested describe. describe | head -30 cut off before the Events section, so I used tail. rollout status waits forever on a bad image, so I used --timeout=30s.

