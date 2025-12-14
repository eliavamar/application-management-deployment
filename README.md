# Application Management Deployment

This repository contains the deployment configuration and scripts for the full-stack Application Management system. The application consists of a FastAPI backend, React frontend, and PostgreSQL database, deployed using Kubernetes and Helm.

## Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Quick Start Guide](#quick-start-guide)
- [Architecture](#architecture)
- [Deployment Components](#deployment-components)
- [Access & Credentials](#access--credentials)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Production Deployment](#production-deployment)
- [Maintenance](#maintenance)

## Overview

This deployment package provides:
- Kubernetes manifests via Helm charts
- Automated deployment scripts for Minikube
- NGINX Ingress configuration
- PostgreSQL database with persistent storage
- Metrics server for monitoring

## Prerequisites

Before deploying, ensure you have the following installed:

- **Minikube** (latest version)
- **Helm** 3.x or higher
- **kubectl** configured and working
- **Docker** (for building images)
- **Git** (for cloning repositories)
- **Bash** shell (for running deployment scripts)

### Install Prerequisites (macOS)

```bash
# Install Homebrew (if not already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install required tools
brew install minikube kubectl helm docker git
```

## Quick Start Guide

Follow these steps to deploy the application from scratch:

### Step 1: Clone Repositories

Clone both the frontend and backend repositories:

```bash
# Clone frontend repository
git clone https://github.com/eliavamar/application-management-frontend

# Clone backend repository
git clone https://github.com/eliavamar/application-management-backend
```

Your directory structure should look like:
```
.
├── application-management-deployment/  (this repo)
├── application-management-frontend/
└── application-management-backend/
```

### Step 2: Start Minikube

Start your local Kubernetes cluster:

```bash
minikube start
```

This will:
- Create a local Kubernetes cluster
- Configure kubectl to use the cluster
- Allocate resources (CPU, memory) for the cluster

**Note:** First-time startup may take several minutes as it downloads the required images.

### Step 3: Deploy the Application

Run the automated deployment script:

```bash
cd application-management-deployment
./helm-chart/deploy-minikube.sh
```

The script will automatically:
1. ✓ Verify Minikube is running
2. ✓ Enable NGINX Ingress addon
3. ✓ Enable Metrics Server addon
4. ✓ Configure Docker to use Minikube's daemon
5. ✓ Build backend Docker image
6. ✓ Build frontend Docker image
7. ✓ Install/upgrade Helm chart
8. ✓ Wait for pods to be ready
9. ✓ Display deployment status

**Expected Duration:** 5-10 minutes for first-time deployment.

### Step 4: Set Up Port Forwarding

To access the application, run the port forwarding command:

```bash
kubectl port-forward -n ingress-nginx service/ingress-nginx-controller 8080:80 &
```

This command:
- Forwards local port 8080 to the Ingress controller
- Runs in the background (`&`)
- Allows access to all services through a single port

### Step 5: Access the Application

Open your browser and navigate to:

- **Frontend Application:** http://localhost:8080
- **Backend API:** http://localhost:8080/api/v1
- **API Documentation:** http://localhost:8080/docs

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Minikube                            │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              NGINX Ingress Controller                │  │
│  │                   (Port 8080)                        │  │
│  └────────────┬─────────────────────┬──────────────────┘  │
│               │                     │                      │
│               │                     │                      │
│    ┌──────────▼─────────┐  ┌───────▼─────────┐           │
│    │   Frontend Service │  │  Backend Service │           │
│    │     (React/Nginx)  │  │     (FastAPI)    │           │
│    │      Port: 80      │  │    Port: 8000    │           │
│    └────────────────────┘  └───────┬──────────┘           │
│                                    │                       │
│                          ┌─────────▼──────────┐            │
│                          │ Database Service   │            │
│                          │   (PostgreSQL)     │            │
│                          │    Port: 5432      │            │
│                          └────────────────────┘            │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Deployment Components

### Helm Chart Structure

```
helm-chart/
├── Chart.yaml              # Chart metadata
├── values.yaml             # Default configuration values
├── deploy-minikube.sh      # Automated deployment script
├── README.md               # Helm chart documentation
└── templates/
    ├── backend-deployment.yaml
    ├── backend-service.yaml
    ├── frontend-deployment.yaml
    ├── frontend-service.yaml
    ├── database-deployment.yaml
    ├── database-service.yaml
    ├── database-pvc.yaml
    ├── ingress.yaml
    ├── secrets.yaml
    └── ...
```

### Key Components

| Component | Description | Port |
|-----------|-------------|------|
| **Frontend** | React application served by Nginx | 80 |
| **Backend** | FastAPI REST API | 8000 |
| **Database** | PostgreSQL 17 with persistent storage | 5432 |
| **Ingress** | NGINX Ingress Controller | 80/443 |
| **Metrics Server** | Resource usage monitoring | - |

## Access & Credentials

### Default Login Credentials

```
Email: admin@example.com
Password: changethis
```

⚠️ **IMPORTANT SECURITY WARNING:**
- Change these credentials immediately after first login
- Never use default credentials in production
- Use strong, unique passwords

### Changing Default Credentials

After first login:
1. Navigate to user settings
2. Update your password
3. Update admin email if needed

Or configure before deployment in `helm-chart/values.yaml`:

```yaml
backend:
  env:
    firstSuperuser: "your-email@example.com"
    firstSuperuserPassword: "your-secure-password"
```

## Configuration

### Customizing the Deployment

Edit `helm-chart/values.yaml` to customize:

#### Backend Configuration

```yaml
backend:
  replicaCount: 1
  image:
    repository: backend
    tag: latest
    pullPolicy: IfNotPresent
  env:
    secretKey: "your-secret-key-here"
    firstSuperuser: "admin@example.com"
    firstSuperuserPassword: "changethis"
```

#### Frontend Configuration

```yaml
frontend:
  replicaCount: 1
  image:
    repository: frontend
    tag: latest
    pullPolicy: IfNotPresent
  env:
    apiUrl: "http://localhost:8080"
```

#### Database Configuration

```yaml
database:
  enabled: true
  image:
    repository: postgres
    tag: "17"
  persistence:
    enabled: true
    size: 8Gi
  env:
    postgresPassword: "changethis"
```

### Manual Deployment Commands

If you prefer manual control:

```bash
# Install
helm install full-stack-app ./helm-chart

# Upgrade
helm upgrade full-stack-app ./helm-chart

# Uninstall
helm uninstall full-stack-app

# Dry run (test without installing)
helm install full-stack-app ./helm-chart --dry-run --debug
```

## Troubleshooting

### Common Issues and Solutions

#### 1. Minikube Won't Start

```bash
# Stop and delete existing cluster
minikube stop
minikube delete

# Start fresh
minikube start --driver=docker --memory=4096 --cpus=2
```

#### 2. Pods Not Starting

Check pod status and logs:

```bash
# View all pods
kubectl get pods

# Describe specific pod
kubectl describe pod <pod-name>

# View logs
kubectl logs <pod-name>
```

#### 3. Images Not Found

When building locally, ensure Docker is using Minikube's daemon:

```bash
# Set Docker environment
eval $(minikube docker-env)

# Verify images exist
docker images | grep -E "backend|frontend"

# Rebuild if necessary
cd application-management-backend
docker build -t backend:latest .

cd ../application-management-frontend
docker build -t frontend:latest .
```

#### 4. Port Forwarding Issues

If port 8080 is already in use:

```bash
# Kill existing port forward
killall kubectl

# Use different port
kubectl port-forward -n ingress-nginx service/ingress-nginx-controller 8081:80 &

# Access at http://localhost:8081
```

#### 5. Database Connection Errors

Check database pod and connectivity:

```bash
# Check database pod
kubectl get pod -l app.kubernetes.io/component=database

# View database logs
kubectl logs -l app.kubernetes.io/component=database

# Test connection from backend
kubectl exec -it <backend-pod-name> -- env | grep POSTGRES
```

#### 6. Ingress Not Working

Verify Ingress controller:

```bash
# Check ingress addon
minikube addons list | grep ingress

# Enable if disabled
minikube addons enable ingress

# Check ingress controller pods
kubectl get pods -n ingress-nginx

# View ingress configuration
kubectl get ingress
kubectl describe ingress full-stack-app
```

### Viewing Logs

```bash
# Backend logs
kubectl logs -l app.kubernetes.io/component=backend -f

# Frontend logs
kubectl logs -l app.kubernetes.io/component=frontend -f

# Database logs
kubectl logs -l app.kubernetes.io/component=database -f

# All application logs
kubectl logs -l app.kubernetes.io/instance=full-stack-app -f
```

### Monitoring Resources

```bash
# View pod resource usage
kubectl top pods

# View node resource usage
kubectl top nodes

# View all resources
kubectl get all

# Watch pod status (updates every 2s)
kubectl get pods -w
```

## Production Deployment

### Pre-Production Checklist

Before deploying to production:

- [ ] Change all default passwords and secrets
- [ ] Configure TLS/SSL certificates
- [ ] Set up proper secrets management (e.g., HashiCorp Vault)
- [ ] Configure resource limits and requests
- [ ] Enable persistent storage with proper backup
- [ ] Set up monitoring (Prometheus, Grafana)
- [ ] Configure logging aggregation (ELK, Loki)
- [ ] Implement proper CI/CD pipeline
- [ ] Review and harden security policies
- [ ] Configure horizontal pod autoscaling
- [ ] Set up proper DNS and ingress
- [ ] Plan disaster recovery strategy
- [ ] Use proper image tags (not `latest`)

### Production Configuration Example

```yaml
backend:
  replicaCount: 3
  resources:
    requests:
      memory: "512Mi"
      cpu: "500m"
    limits:
      memory: "1Gi"
      cpu: "1000m"
  autoscaling:
    enabled: true
    minReplicas: 3
    maxReplicas: 10

database:
  persistence:
    storageClass: "standard-rwo"
    size: 50Gi
  backup:
    enabled: true
    schedule: "0 2 * * *"

ingress:
  tls:
    - secretName: tls-secret
      hosts:
        - yourdomain.com
```

## Maintenance

### Upgrading the Application

```bash
# Pull latest code
cd application-management-frontend && git pull
cd ../application-management-backend && git pull

# Rebuild images
eval $(minikube docker-env)
cd ../application-management-backend
docker build -t backend:latest .
cd ../application-management-frontend
docker build -t frontend:latest .

# Upgrade deployment
cd ../application-management-deployment
helm upgrade full-stack-app ./helm-chart
```

### Backup Database

```bash
# Create backup
kubectl exec -it <database-pod-name> -- pg_dump -U postgres postgres > backup.sql

# Restore backup
kubectl exec -i <database-pod-name> -- psql -U postgres postgres < backup.sql
```

### Cleaning Up

```bash
# Uninstall application
helm uninstall full-stack-app

# Stop Minikube
minikube stop

# Delete Minikube cluster (removes all data)
minikube delete
```

### Useful Commands Reference

```bash
# Cluster Management
minikube start                    # Start cluster
minikube stop                     # Stop cluster
minikube status                   # Check status
minikube dashboard                # Open Kubernetes dashboard
minikube ip                       # Get cluster IP

# Deployment Management
helm list                         # List releases
helm status full-stack-app        # Check release status
kubectl get all                   # View all resources
kubectl get pods                  # View pods
kubectl get services              # View services
kubectl get ingress               # View ingress

# Debugging
kubectl describe pod <name>       # Pod details
kubectl logs <pod-name>           # View logs
kubectl exec -it <pod> -- bash    # Enter pod shell
kubectl port-forward <pod> 8080:80 # Port forward
```

## Support & Documentation

- **GitHub Issues:** Report bugs and request features
- **Backend Repo:** https://github.com/eliavamar/application-management-backend
- **Frontend Repo:** https://github.com/eliavamar/application-management-frontend
- **Helm Chart Docs:** [./helm-chart/README.md](./helm-chart/README.md)

## License

See [LICENSE](LICENSE) file for details.

---

**Last Updated:** December 2025
