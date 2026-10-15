#!/bin/bash

kubectl get po -A -w \
    -o custom-columns=NAMESPACE:.metadata.namespace,NAME:.metadata.name,STATUS:.status.phase \
    --field-selector=metadata.namespace!=kube-system
