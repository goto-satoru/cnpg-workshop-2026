#!/bin/sh
# https://cloudnative-pg.io/docs/1.30/installation_upgrade

NS_OPERATOR=cnpg-system
NS_PG=edb
CNPG_VERSION=1.30.1
CNPG_MINOR_VERSION=1.30
CERT_MANAGER_VERSION=1.18.3
GHCR_USER=goto-satoru

echo "Installing cert-manager..."
# The EDB plugin chart creates cert-manager Certificate/Issuer resources,
# so cert-manager CRDs must exist before the chart is installed.
kubectl apply -f \
	https://github.com/cert-manager/cert-manager/releases/download/v$CERT_MANAGER_VERSION/cert-manager.yaml
kubectl wait --for=condition=Available deployment --all -n cert-manager --timeout=300s

echo "Creating Operator and $NS_OPERATOR and $NS_PG namespaces..."
kubectl create ns $NS_OPERATOR
kubectl create ns $NS_PG 

echo "-------------------------------------------------------------------------"
echo "Applying CNPG manifest $CNPG_VERSION..."
kubectl apply --server-side -f \
  https://raw.githubusercontent.com/cloudnative-pg/cloudnative-pg/release-$CNPG_MINOR_VERSION/releases/cnpg-$CNPG_VERSION.yaml
# https://cloudnative-pg.io/docs/1.30/installation_upgrade

echo "Waiting for operator to be ready..."
kubectl rollout status deployment/postgresql-operator-controller-manager -n $NS_OPERATOR --timeout=300s

kubectl create secret docker-registry edb-pull-secrets \
  --namespace=cnpg-system \
  --docker-server=ghcr.io \
  --docker-username=$GHCR_USER \
  --docker-password="$CR_PAT"

echo "-------------------------------------------------------------------------"
echo "Installing EDB CNPG plugin..."
helm upgrade --install edb-plugin-for-cnpg oci://ghcr.io/enterprisedb/edb-plugin-for-cnpg-chart \
  --version 0.0.6 \
  --namespace cnpg-system \
  --set plugin.image.repository=ghcr.io/enterprisedb/edb-plugin-for-cnpg \
  --wait


echo "CloudNativePG operator installation complete!"
kubectl get po -n $NS_OPERATOR

../silo/install-silo.sh

echo ""
echo "CloudNativePG $CNPG_VERSION and Silo setup complete!"
echo "---"
echo "Run following to monitor the CloudNativePG deployment:"
echo "kubectl rollout status deployment postgresql-operator-controller-manager -n $NS_OPERATOR"
echo "" 
