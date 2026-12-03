#!/usr/bin/env bash
set -euo pipefail

NAMESPACE=es-core-components
MANIFEST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/elasticsearch-core.yaml"
: "${EXPECTED_CONTEXT:?Set EXPECTED_CONTEXT to the reviewed production kube context}"

[[ "$(kubectl config current-context)" == "${EXPECTED_CONTEXT}" ]] || { echo "Kube context mismatch" >&2; exit 1; }
if kubectl get namespace "${NAMESPACE}" >/dev/null 2>&1; then
  echo "${NAMESPACE} already exists; refusing to change an existing deployment" >&2
  exit 1
fi

kubectl apply -f "${MANIFEST}"
kubectl rollout status statefulset/es -n "${NAMESPACE}" --timeout=30m
kubectl get pods,pvc,svc -n "${NAMESPACE}"