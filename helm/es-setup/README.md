# Elasticsearch deployment snapshots

These are Kubernetes manifests, not Helm charts. CI and TEST files capture
the corresponding live Translator blue EKS resources as observed on
2026-12-03. PROD remains copied from `../prod/`. The original CI and TEST
source directories outside this folder were not updated.

The exports omit server-managed metadata, allocated Service IPs, status, and
rollout-restart timestamps. The CI core StatefulSet also omits its plaintext
AWS credential environment variables; it is therefore **not a complete
deployment manifest**. Rotate those credentials and replace them with an
approved workload identity or secret-backed configuration. Never put credential
values in these files.

Do not blindly apply these snapshots to an existing cluster: applying the CI
core StatefulSet could remove its omitted credentials, and other changes could
restart pods or affect storage. Review the Kubernetes context, configuration,
data, and recovery plan first. No live resources were modified by this export.

## Important details

- The CI core StatefulSet, its three per-node Services, and the live CI ingress
  have been added or updated. `elasticsearch-image-upgrade.patch.yaml` is a
  partial historical patch, not a standalone resource.
- CI tier1 uses the live data mount and node selector. Its existing data PVCs
  use a mix of storage classes; a StatefulSet template cannot reproduce that
  history. Do not delete or recreate PVCs to make them match.
- TEST tier1 now has one `es` Service, as deployed. The live Service has only
  port 9200 even though the previous file also specified port 9300. This
  snapshot does not change the live Service.
- Core StatefulSets reference the cluster-provided `gp2` StorageClass. It is
  shared infrastructure and is not included here. Existing PVCs and their data
  are not backed up by these files.
- The CI tier1 and TEST scripts require `EXPECTED_CONTEXT` and refuse existing
  namespaces. They are for reviewed fresh deployments, not in-place updates or
  data restoration. Storage classes, node selectors, ingress security groups,
  and instrumentation settings must be reviewed for the target cluster.
- PROD scripts also refuse existing namespaces. See `../prod/README.md` for
  production prerequisites and data-loading status.

During the 2026-12-03 read-only check, all six Elasticsearch clusters were green
with three nodes and zero unassigned shards. All three tier1 pods in each
environment were on one worker, so a worker failure could affect all three.
