#!/bin/bash

if [ -f ./.env ]; then
  set -a
  source ./.env
  set +a
fi

NS_OPERATOR="${NS_OPERATOR:-postgresql-operator-system}"

echo "Deleting CNPG operator deployment and webhook service in namespace '$NS_OPERATOR'..."
kubectl delete deployment postgresql-operator-controller-manager -n "$NS_OPERATOR" --ignore-not-found=true
kubectl delete service postgresql-operator-webhook-service -n "$NS_OPERATOR" --ignore-not-found=true

echo "Waiting for operator pod(s) to terminate..."
kubectl wait --for=delete pod -l app.kubernetes.io/name=cloud-native-postgresql -n "$NS_OPERATOR" --timeout=60s 2>/dev/null || true

echo "Remaining pods and services in '$NS_OPERATOR':"
kubectl get po,svc -n "$NS_OPERATOR"
