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
