#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="es-core-components"
MANIFEST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/elasticsearch-core-test.yaml"
: "${EXPECTED_CONTEXT:?Set EXPECTED_CONTEXT to the reviewed test kube context}"

[[ "$(kubectl config current-context)" == "${EXPECTED_CONTEXT}" ]] || { echo "Kube context mismatch" >&2; exit 1; }
namespaces="$(kubectl get namespaces -o name)"
if grep -Fxq "namespace/${NAMESPACE}" <<< "${namespaces}"; then
  echo "${NAMESPACE} already exists; refusing to change an existing deployment" >&2
  exit 1
fi

echo "Deploying core-component TEST Elasticsearch"
kubectl apply -f "${MANIFEST}"

kubectl rollout status statefulset/es -n "${NAMESPACE}" --timeout=30m
kubectl get pods -n "${NAMESPACE}" -o wide
kubectl get ingress -n "${NAMESPACE}" -o wide
