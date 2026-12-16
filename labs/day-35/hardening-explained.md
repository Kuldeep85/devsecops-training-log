# AFTER: hardened. Replace YOUR_GH_USER with your GitHub username (or your registry path).
{
apiVersion: apps/v1
kind: Deployment
metadata:
  name: demo-app
  labels: { app: demo-app }
spec:
  replicas: 1
  selector:
    matchLabels: { app: demo-app }
  template:
    metadata:
      labels: { app: demo-app }
    spec:
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: demo-app
          image: ghcr.io/YOUR_GH_USER/devsecops-pipeline-lab:1.0.0
          ports:
            - containerPort: 3000
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          resources:
            requests: { cpu: 50m, memory: 64Mi }
            limits: { cpu: 250m, memory: 128Mi }
          readinessProbe:
            httpGet: { path: /health, port: 3000 }
}

readOnlyRootFilesystem: true: the container can't write to its own filesystem, so an attacker can't drop tools or change files.

allowPrivilegeEscalation: false: a process can't gain more rights than it started with.

capabilities: drop: ["ALL"]: removes all special Linux powers, and you add back only what's needed.

resources: limits / requests: limits cap CPU and memory so one pod can't starve others (denial of service). Requests help the scheduler place the pod.

seccompProfile: RuntimeDefault: blocks risky system calls with the runtime's default filter.

runAsNonRoot: true (if present): refuses to start if the image would run as root.

automountServiceAccountToken: false (the pod doesn't get a Kubernetes API token it doesn't need) 

runAsNonRoot: true.