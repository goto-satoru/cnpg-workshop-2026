#!/bin/sh

MONITORING_NS="edb"
DASHBOARD_URL="https://raw.githubusercontent.com/cloudnative-pg/grafana-dashboards/main/charts/cluster/grafana-dashboard.json"

helm repo add prometheus https://prometheus-community.github.io/helm-charts
helm repo update prometheus

helm upgrade --install -n postgresql-operator-system \
  -f https://raw.githubusercontent.com/EnterpriseDB/docs/main/product_docs/docs/postgres_for_kubernetes/1/samples/monitoring/kube-stack-config.yaml \
  prometheus prometheus/kube-prometheus-stack

# load grafana dashboad json to configmap
curl -fsSL "$DASHBOARD_URL" \
  | sed 's/cnpg_/cnp_/g' \
  | kubectl create configmap cnpg-cluster-dashboard -n "$MONITORING_NS" \
      --from-file=cnpg-cluster.json=/dev/stdin \
      --dry-run=client -o yaml \
  | kubectl label --local -f - grafana_dashboard=1 -o yaml \
  | kubectl apply --server-side --force-conflicts -f - 

