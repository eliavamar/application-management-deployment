#!/bin/bash

# Deploy Full Stack Application to Minikube
# This script automates the deployment process

set -e

echo "=========================================="
echo "Full Stack Application - Minikube Deployment"
echo "=========================================="
echo ""

# Check if minikube is running
echo "Checking Minikube status..."
if ! minikube status &> /dev/null; then
    echo "Minikube is not running. Starting Minikube..."
    minikube start
else
    echo "✓ Minikube is running"
fi
echo ""

# Enable ingress addon
echo "Enabling Ingress addon..."
minikube addons enable ingress
echo "✓ Ingress addon enabled"
echo ""

# Enable metrics-server addon
echo "Enabling Metrics Server addon..."
minikube addons enable metrics-server
echo "✓ Metrics Server addon enabled"
echo ""

# Set Docker environment to use Minikube's Docker daemon
echo "Setting Docker environment to Minikube..."
eval $(minikube docker-env)
echo "✓ Docker environment configured"
echo ""

# Build backend image
echo "Building backend Docker image..."
docker build -t backend:latest ./application-management-backend
echo "✓ Backend image built"
echo ""

# Build frontend image with correct API URL
echo "Building frontend Docker image..."
docker build \
  --build-arg VITE_API_URL=http://localhost:8080 \
  --build-arg NODE_ENV=production \
  -t frontend:latest \
  ./application-management-frontend
echo "✓ Frontend image built"
echo ""

# Check if helm release exists
if helm list | grep -q "full-stack-app"; then
    echo "Existing Helm release found. Upgrading..."
    helm upgrade full-stack-app ./helm-chart
    echo "✓ Helm chart upgraded"
else
    echo "Installing Helm chart..."
    helm install full-stack-app ./helm-chart
    echo "✓ Helm chart installed"
fi
echo ""

# Wait for pods to be ready
echo "Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/instance=full-stack-app --timeout=300s || true
echo ""

# Display deployment status
echo "=========================================="
echo "Deployment Status"
echo "=========================================="
kubectl get pods -l app.kubernetes.io/instance=full-stack-app
echo ""
kubectl get services -l app.kubernetes.io/instance=full-stack-app
echo ""
kubectl get ingress
echo ""

# Get Minikube IP
MINIKUBE_IP=$(minikube ip)
echo "=========================================="
echo "Access Information"
echo "=========================================="
echo "Minikube IP: $MINIKUBE_IP"
echo ""
echo "To access the application, you can:"
echo ""
echo "1. Add to /etc/hosts:"
echo "   $MINIKUBE_IP localhost"
echo ""
echo "2. Or use port forwarding:"
echo "   kubectl port-forward service/full-stack-app-frontend 8080:80"
echo "   kubectl port-forward service/full-stack-app-backend 8000:8000"
echo ""
echo "Then access:"
echo "   Frontend: http://localhost:8080"
echo "   Backend API: http://localhost:8000/api/v1"
echo "   API Docs: http://localhost:8000/docs"
echo ""
echo "=========================================="
echo "Useful Commands"
echo "=========================================="
echo "View logs:"
echo "  kubectl logs -l app.kubernetes.io/component=backend"
echo "  kubectl logs -l app.kubernetes.io/component=frontend"
echo "  kubectl logs -l app.kubernetes.io/component=database"
echo ""
echo "Check pod status:"
echo "  kubectl get pods"
echo ""
echo "Uninstall:"
echo "  helm uninstall full-stack-app"
echo ""
echo "=========================================="
