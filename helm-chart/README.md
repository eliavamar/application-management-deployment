# Full Stack Application Helm Chart

This Helm chart deploys a full-stack FastAPI application with React frontend and PostgreSQL database to Kubernetes (including Minikube).

## Prerequisites

- Kubernetes cluster (Minikube, EKS, GKE, AKS, etc.)
- Helm 3.x installed
- kubectl configured to communicate with your cluster
- Docker images built for backend and frontend

## Components

This chart deploys the following components:

- **Backend**: FastAPI application (Python)
- **Frontend**: React application (Nginx)
- **Database**: PostgreSQL 17
- **Ingress**: NGINX Ingress Controller for routing

## Quick Start with Minikube

### 1. Start Minikube

```bash
minikube start
```

### 2. Enable Ingress Addon

```bash
minikube addons enable ingress
```

### 3. Build Docker Images in Minikube

Set Docker environment to use Minikube's Docker daemon:

```bash
eval $(minikube docker-env)
```

Build the images:

```bash
# Build backend image
docker build -t backend:latest ./backend

# Build frontend image
docker build -t frontend:latest ./frontend
```

### 4. Install the Helm Chart

```bash
helm install full-stack-app ./helm-chart
```

Or with custom values:

```bash
helm install full-stack-app ./helm-chart -f ./helm-chart/values.yaml
```

### 5. Access the Application

Get the Minikube IP:

```bash
minikube ip
```

Add to your `/etc/hosts` file:

```
<minikube-ip> localhost
```

Or use port forwarding:

```bash
# Forward frontend
kubectl port-forward service/full-stack-app-frontend 8080:80

# Forward backend
kubectl port-forward service/full-stack-app-backend 8000:8000
```

Access the application:
- Frontend: http://localhost:8080
- Backend API: http://localhost:8000/api/v1
- API Docs: http://localhost:8000/docs

**Default Login Credentials:**
- Email: `admin@example.com`
- Password: `changethis`

⚠️ **Important:** Change these credentials immediately after first login, especially in production!

## Configuration

### Key Configuration Values

Edit `values.yaml` to customize the deployment:

#### Backend Configuration

```yaml
backend:
  replicaCount: 1
  image:
    repository: backend
    tag: "latest"
  env:
    secretKey: "changethis"  # Change in production!
    firstSuperuser: "admin@example.com"
    firstSuperuserPassword: "changethis"  # Change in production!
```

#### Database Configuration

```yaml
database:
  enabled: true
  persistence:
    enabled: true
    size: 8Gi
  env:
    postgresPassword: "changethis"  # Change in production!
```

#### Ingress Configuration

```yaml
ingress:
  enabled: true
  className: "nginx"
  hosts:
    - host: localhost
      paths:
        - path: /
          pathType: Prefix
          service: frontend
        - path: /api
          pathType: Prefix
          service: backend
```

## Deployment Commands

### Install

```bash
helm install full-stack-app ./helm-chart
```

### Upgrade

```bash
helm upgrade full-stack-app ./helm-chart
```

### Uninstall

```bash
helm uninstall full-stack-app
```

### Dry Run (Test without installing)

```bash
helm install full-stack-app ./helm-chart --dry-run --debug
```

## Customization

### Override Values

Create a custom values file:

```bash
helm install full-stack-app ./helm-chart -f custom-values.yaml
```

### Set Individual Values

```bash
helm install full-stack-app ./helm-chart \
  --set backend.replicaCount=2 \
  --set database.persistence.size=10Gi
```

## Monitoring

### Check Pod Status

```bash
kubectl get pods
```

### View Logs

```bash
# Backend logs
kubectl logs -l app.kubernetes.io/component=backend

# Frontend logs
kubectl logs -l app.kubernetes.io/component=frontend

# Database logs
kubectl logs -l app.kubernetes.io/component=database
```

### Describe Resources

```bash
kubectl describe deployment full-stack-app-backend
kubectl describe service full-stack-app-backend
kubectl describe ingress full-stack-app
```

## Troubleshooting

### Pods Not Starting

Check pod events:
```bash
kubectl describe pod <pod-name>
```

### Database Connection Issues

Verify database service:
```bash
kubectl get svc full-stack-app-database
kubectl logs -l app.kubernetes.io/component=database
```

### Image Pull Errors

When using Minikube, ensure you've built images in Minikube's Docker daemon:
```bash
eval $(minikube docker-env)
docker images  # Verify images exist
```

Set `imagePullPolicy: IfNotPresent` or `Never` in values.yaml for local images.

### Ingress Not Working

Check ingress controller:
```bash
kubectl get pods -n ingress-nginx
minikube addons list | grep ingress
```

## Production Considerations

Before deploying to production:

1. **Change all default passwords** in `values.yaml`
2. **Use proper secrets management** (e.g., Sealed Secrets, External Secrets Operator)
3. **Configure TLS/SSL** for ingress
4. **Set resource limits** appropriately
5. **Enable persistent storage** with appropriate storage class
6. **Configure backup strategy** for database
7. **Set up monitoring and logging** (Prometheus, Grafana, ELK)
8. **Use proper image tags** instead of `latest`
9. **Configure horizontal pod autoscaling** if needed
10. **Review security contexts** and pod security policies

## Advanced Configuration

### Enable TLS

```yaml
ingress:
  tls:
    - secretName: tls-secret
      hosts:
        - yourdomain.com
```

### Use External Database

```yaml
database:
  enabled: false

backend:
  env:
    postgresServer: "external-db.example.com"
```

### Scale Replicas

```yaml
backend:
  replicaCount: 3

frontend:
  replicaCount: 2
```

## Support

For issues and questions:
- GitHub: https://github.com/eliavamar/full-stack-application-management
- Documentation: See main README.md

## License

See LICENSE file in the root directory.
