---
name: manifests-update
description: >-
  Update VM-deployed infrastructure manifests. Supports per-service confirmation
  of whether and how to update, and keeps remote VM and local manifests in sync.
  Remote first, then commit and sync to local after all changes are done.
---

# Manifests Infrastructure Update Skill

## Applicable scenario

VM has deployed infrastructure manifests; local has the same path manifests.
Need to confirm per service whether to update and how, and keep remote VM and
local manifests consistent.

## Operating principles

1. **Per-service confirmation**: For each service (consul, kafka, postgres,
   redis, mysql, etc.), first confirm whether to update, then confirm the exact
   update content (image version, env vars, ports, resource limits, etc.).
2. **Two-place sync**: Changes to the same manifest must be applied identically
   on both remote VM and local.
3. **Remote first, then local**: Complete all changes on remote VM first, then
   commit and sync to local after all are done.

## Operating procedure

### Step 1: Connect to remote VM

```bash
ssh <user>@<vm-ip>
# or use SSH config alias
ssh <vm-alias>
```

### Step 2: Enter remote manifests directory

Remote manifests path should match local, e.g.:

```bash
cd ~/manifests   # or /path/to/manifests
```

### Step 3: Confirm and update each service

For each subdirectory under manifests/ (consul, kafka, postgres, redis, mysql, etc.):

1. View current pod.yaml (or other config file)
2. Confirm whether update is needed (image version, env vars, ports, resource limits, etc.)
3. If update is needed, edit the corresponding file on remote VM
4. Record the change content so the same change can be applied locally later

### Step 4: Commit all changes on remote VM after completion

On remote VM:

```bash
git add .
git commit -m "update: <service list>"
git push
```

### Step 5: Sync to local

On local:

```bash
git pull
# or manually apply the same changes to local manifests/
```

## Current manifests service list

Local `manifests/` contains the following service directories:

- cassandra
- consul
- elasticsearch
- envoy
- etcd
- jaeger
- kafka
- mysql
- nginx
- opensearch
- opentelemetry-collector
- plantuml
- postgres
- prometheus
- pyroscope
- redis
- tidb
- victoria-metrics

Each directory usually contains `pod.yaml` (Kubernetes Pod definition); some
directories have extra files (e.g. postgres has `Dockerfile`, redis has
`cluster-pod.yaml`).

## Example: Update consul image version

On remote VM, edit `manifests/consul/pod.yaml`, change the `image` field from
`docker.io/hashicorp/consul:1.22.7` to the new version, then apply the same
change locally.

## Notes

- Backup the original file before editing, or use git to track changes.
- Changes on both places must remain consistent to avoid configuration drift.
- After updating image version, redeploy the corresponding Pod for it to take effect.
