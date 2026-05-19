# CI/CD Architecture – David Ferreiro López

## The idea

The goal was to design a CI/CD pipeline that two engineers can actually maintain
without burning out. No over engineering, no obscure tools that only one person
understands. Everything here is boring on purpose but well documented, widely used,
and replaceable if something better comes along.

---

## What's in the stack and why

| Concern | Choice |
|---|---|
| Git hosting | Gitea |
| CI/CD runner | Forgejo Actions + act_runner |
| Scheduling | k3s |
| Artifact storage | MinIO |
| Container registry | Zot |
| Metrics & logs | Prometheus + Grafana + Loki |
| Deployments | Flux CD |

**Gitea** replaces GitLab. GitLab is powerful but heavy, it needs 6 – 8 GB of RAM
just to run. Gitea is a single binary and does everything we need.

**Forgejo Actions** means developers write the same GitHub Actions YAML they already
know. No new syntax to learn, no XML, no plugin madness like Jenkins.

**k3s** is Kubernetes, but the lightweight version. We need it mainly for GPU
scheduling, since GPU nodes are reserved for ML jobs, while CPU nodes for everything else.
It also handles restarts automatically if something crashes.

**MinIO** gives us S3 compatible artifact storage. Every tool already speaks S3,
so nothing needs special configuration.

**Flux CD** means all infrastructure changes go through a pull request. No one is
SSH-ing into servers and making manual changes that nobody else knows about.

**Grafana** is the single place to look when something goes wrong. Logs, metrics,
alerts, all in one UI.

---

## What's good about this setup

- Swap any piece without touching the rest
- Developers don't need to learn new tools
- Everything is in git, meaning no hidden state, full audit trail
- Low resource footprint

## What's not perfect

Forgejo Actions is newer and less battle tested than Jenkins or GitLab CI. That's
a real trade off. The mitigation is that runners are stateless. If one breaks,
it just restarts. And if Forgejo ever becomes a problem, we can swap the runner
layer for Woodpecker CI without touching anything else.

k3s adds some learning curve. It's only justified here because GPU scheduling is
a hard requirement, otherwise it would be overkill.

---

## Day to day

Two engineers own everything. All changes go through the infra repo as pull
requests. Grafana handles monitoring. Most of the time nobody needs to touch
the cluster directly.

There's a weekly maintenance window for upgrades and quarterly disaster recovery
drills.

---

## If everything breaks

Restore target is under 2 hours for a total cluster loss:

1. Run `bootstrap.sh` = k3s is back in ~5 minutes
2. Restore the etcd snapshot
3. Flux applies again all the workloads automatically
4. Restore the database from backup

I deliberately accepted some single points of failure (one control plane node,
one MinIO instance). Running full high availability adds operational overhead
that doesn't make sense for a two person team. If the team grows, promoting to
HA is a single config change.

---

## Backup summary

| What | How often | Recovery point |
|---|---|---|
| Cluster state (etcd) | Every 6 hours | 6 hours |
| Database | Continuous + nightly dump | 1 hour |
| Git repositories | Nightly offsite mirror | 24 hours |
| Artifacts (MinIO) | Continuous (erasure coding) | ~0 |