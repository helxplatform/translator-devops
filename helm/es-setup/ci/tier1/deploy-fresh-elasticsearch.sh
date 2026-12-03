#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="es-tier1"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${EXPECTED_CONTEXT:?Set EXPECTED_CONTEXT to the reviewed CI kube context}"

[[ "$(kubectl config current-context)" == "${EXPECTED_CONTEXT}" ]] || { echo "Kube context mismatch" >&2; exit 1; }
namespaces="$(kubectl get namespaces -o name)"
if grep -Fxq "namespace/${NAMESPACE}" <<< "${namespaces}"; then
  echo "${NAMESPACE} already exists; refusing to change an existing deployment" >&2
  exit 1
fi

kubectl apply -f "${DIR}/elasticsearch-namespace.yaml"
kubectl apply -f "${DIR}/elasticsearch-storage-class.yaml"
kubectl apply -f "${DIR}/elasticsearch-storage-class-16k.yaml"
kubectl apply -f "${DIR}/elasticsearch-config-v8.yaml"
kubectl apply -f "${DIR}/elasticsearch-unified.yaml"
kubectl rollout status statefulset/es -n "${NAMESPACE}" --timeout=30m
kubectl get pods,pvc,svc -n "${NAMESPACE}"
