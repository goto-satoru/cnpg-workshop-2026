#!/bin/sh

if [ -f ./.env ]; then
    source ./.env
elif [ -f ../.env ]; then
    source ../.env
fi

NS_PG=$NS_EPAS

helm repo add minio https://charts.min.io/
helm repo update minio

helm upgrade --install silo minio/minio \
  --namespace $NS_PG --create-namespace \
  --set mode=standalone \
  --set replicas=1 \
  --set image.repository=pgsty/silo \
  --set image.tag=latest \
  --set mcImage.repository=pgsty/mc \
  --set mcImage.tag=latest \
  --set rootUser=$SILO_USER \
  --set rootPassword=$SILO_PASSWD \
  --set persistence.size=5Gi \
  --set resources.requests.memory=256Mi \
  --set resources.limits.memory=512Mi
