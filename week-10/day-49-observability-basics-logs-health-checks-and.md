# Day 49 — Observability basics: logs, health checks and alert scripts

**Week 10 · about 45 minutes · Run in: Ubuntu (WSL) terminal**

## Why this matters
DevOps roles are also about knowing when something is wrong. You will practise the fundamentals with logs and health checks, before tools like Prometheus and Grafana.

## Goal today
Read container logs and stats, and write a health-check script with proper exit codes.

## Commands you will learn

| Command | What it does |
|---|---|
| `docker stats --no-stream` | CPU and memory now |
| `docker logs --since 5m name` | recent logs |
| `curl -fsS --max-time 3 URL` | fail cleanly on errors or timeouts |
| `jq` | parse JSON logs |
| `exit codes 0/1/2` | OK / CRITICAL / UNKNOWN |

## Do this (run each block, then read the output before moving on)
```bash
mkdir -p ~/lab/day49 && cd ~/lab/day49
docker run -d --name obs-web -p 8090:80 nginx:alpine
curl -s localhost:8090 >/dev/null && curl -s localhost:8090/missing >/dev/null
docker stats --no-stream obs-web
docker logs --since 5m obs-web

cat > healthcheck.sh <<'EOF'
#!/usr/bin/env bash
set -uo pipefail
url="${1:?Usage: $0 <url>}"
tries="${2:-3}"
for i in $(seq 1 "$tries"); do
  if curl -fsS --max-time 3 -o /dev/null "$url"; then
    echo "OK: $url is healthy (attempt $i)"
    exit 0
  fi
  echo "attempt $i failed"
  sleep 1
done
echo "CRITICAL: $url is not healthy after $tries attempts"
exit 1
EOF
chmod +x healthcheck.sh
./healthcheck.sh http://localhost:8090 ; echo "exit code: $?"
docker stop obs-web
./healthcheck.sh http://localhost:8090 2 ; echo "exit code: $?"
docker rm obs-web

# JSON logs with jq
echo '{"level":"error","msg":"db down"}
{"level":"info","msg":"ok"}
{"level":"error","msg":"timeout"}' > app.jsonl
jq -r 'select(.level=="error") | .msg' app.jsonl
```

## What you should see
Healthy: exit 0. After stopping the container: CRITICAL and exit 1. `jq` prints only the two error messages.

## Your exercise (type it yourself, don't copy)
1. Make the script send its result as JSON (`{"status":"ok"}`).
2. Explain the difference between logs, metrics and traces in three lines.
-Logs are timestamped records of individual events, such as nginx writing a 404 for /missing. They answer "what happened?".
-Metrics are numbers measured over time, such as CPU, memory, error rate and latency. They are cheap to store and good for dashboards and alerts.
-Traces follow a single request across several services and show the time spent in each step. They answer "where is it slow or broken?".

3. Describe what you would alert on for a web app (availability, error rate, latency) and why.
-Availability: alert when the health check fails several times in a row, like my script's CRITICAL. If the app is down, users can't do anything, and this is the first thing to page on.
-Error rate: alert when the percentage of 5xx responses over about 5 minutes goes above a threshold such as 1 to 2%. It catches partial failures and bad deploys that a simple up/down check misses.
-Latency: alert when the p95 or p99 response time stays high for several minutes. A very slow app is effectively broken, and slowness often shows up before an outage.
-I'd alert on what users feel, with a time window so it doesn't fire on every blip. Resource usage such as CPU or disk would be a warning, not a page.

## Save your evidence
Save the script as `labs/day-49/healthcheck.sh` and paste both runs into **My notes**.

Then commit and push (from the training repo):

```bash
cd ~/repos/devsecops-training-log
tools/finish-day.sh 49 "observability basics"
```

## My notes (fill in before you commit)
- Commands I ran: mkdir ~/lab/day49, docker run -d --name obs-web -p 8090:80 nginx:alpine, curl to / and /missing, docker stats --no-stream obs-web, docker logs --since 5m obs-web, wrote healthcheck.sh with cat and a heredoc, chmod +x, ran it healthy, docker stop, ran it again with 2 tries, docker rm, wrote app.jsonl and filtered it with jq, changed the script to print JSON, re-ran both cases.

- What I learned: docker stats shows CPU and memory right now (obs-web used about 18 MiB and 0% CPU); docker logs shows the nginx access log (200 for / and 404 for /missing) and an error log line for the missing file. A health check script should return a proper exit code (0 healthy, 1 critical) so a pipeline or monitor can act on it, and curl -fsS --max-time 3 fails cleanly on errors or timeouts. 
Run 1 (healthy): OK: http://localhost:8090 is healthy (attempt 1), exit code 0. 

(.venv-tools) kuldeepyadav@IN-LT-PF5GKA9R:~/lab/day49$ ./healthcheck.sh http://localhost:8090 ; echo "exit code: $?"
{"status":"ok","url":"http://localhost:8090","attempt":1}
exit code: 0
Run 2 (stopped): attempt 1 failed, attempt 2 failed, CRITICAL: http://localhost:8090 is not healthy after 2 attempts, exit code 1. JSON version: 
{"status":"critical","url":"http://localhost:8090","tries":2}. jq -r 'select(.level=="error") | .msg' printed only the two error messages. 
Logs are events, metrics are numbers over time, traces follow one request across services. I would alert on availability, error rate and latency because those are what users feel.

- What went wrong and how I fixed it: I typed docker stats --no-stram and got "unknown flag"; I re-ran it as --no-stream. The heredoc looked garbled in the terminal (EOFt 1) but the script worked, and exit code 1 showed exit 1 was in the file. 
