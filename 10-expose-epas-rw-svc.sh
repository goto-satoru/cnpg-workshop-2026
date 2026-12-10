#!/bin/bash

NS=edb

kubectl patch svc epas16-rw -n $NS -p '{"spec":{"type":"NodePort","ports":[{"name":"postgres","port":5432,"targetPort":5432,"nodePort":30432}]}}'

MYGLOBAL_IP=$(curl ifconfig.me)
echo "EPAS host: $MYGLOBAL_IP"
echo "EPAS port: 5432"
echo "EPAS db: app"
echo "EPAS user: postgres"
echo "EPAS password: password"

echo ""
echo "DSN:"
echo "postgres://postgres:password@$MYGLOBAL_IP:5432/app"
