#!/usr/bin/env bash
# One-time cluster setup. Run with kubectl pointed at your k3s cluster.
# Tokens are read from the prompt and are never written to this repo.
set -euo pipefail

OWNER=cristianpsg
GITOPS_URL=https://github.com/$OWNER/fastapi-hello-world-gitops.git

read -rsp "Classic token with read:packages: " PACKAGES_TOKEN; echo
read -rsp "Fine-grained token, Contents read-only on the GitOps repo: " GIT_TOKEN; echo

# Image pull secret in each environment namespace
for ns in development production; do
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
  kubectl -n "$ns" create secret docker-registry ghcr-pull \
    --docker-server=ghcr.io --docker-username="$OWNER" --docker-password="$PACKAGES_TOKEN" \
    --dry-run=client -o yaml | kubectl apply -f -
done

# Argo CD access to the OCI chart registry and the GitOps repo
kubectl apply -f - <<YAML
apiVersion: v1
kind: Secret
metadata:
  name: repo-ghcr-charts
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: repository
stringData:
  type: helm
  name: ghcr-charts
  url: ghcr.io/$OWNER/charts
  enableOCI: "true"
  username: $OWNER
  password: $PACKAGES_TOKEN
---
apiVersion: v1
kind: Secret
metadata:
  name: repo-fastapi-gitops
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: repository
stringData:
  type: git
  url: $GITOPS_URL
  username: $OWNER
  password: $GIT_TOKEN
YAML

kubectl apply -f "$(dirname "$0")/applicationset.yaml" -f "$(dirname "$0")/login-mockup-applicationset.yaml"
