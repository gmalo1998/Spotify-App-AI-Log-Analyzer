#!/bin/bash

set -e

# Configuration
NAMESPACE="argocd"
CHART_VERSION="9.3.0"

echo "Adding ArgoCD Helm repository..."

helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

echo "Creating namespace..."

kubectl create namespace "$NAMESPACE"

echo "Installing ArgoCD inside EKS..."

helm install argocd argo/argo-cd \
  --namespace "$NAMESPACE" \
  --version "$CHART_VERSION" \
  --wait

echo "ArgoCD installation completed!"

kubectl get pods -n argocd