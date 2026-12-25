# Url-shortener: DevOps Portfolio Project

[![CI](https://github.com/VladLihet/url-shortener/actions/workflows/ci.yml/badge.svg)](https://github.com/VladLihet/url-shortener/actions/workflows/ci.yml)

A simple URL shortener API, built to practise a complete DevOps workflow:
containerization, CI/CD, Kubernetes, observability and infrastructure as code.
The app is intentionally small. The focus is on everything around it.

## Tech stack

- **App:** Python, FastAPI, PostgreSQL, SQLAlchemy
- **Metrics:** Prometheus client (`/metrics` endpoint)
- **Tests:** pytest against a real PostgreSQL database
- **Containers:** Docker (slim base image, non-root user), Docker Compose
- **CI/CD:** GitHub Actions: lint (ruff), tests, image build, Trivy security scan, push to GitHub Container Registry
- **Kubernetes:** kind, Deployment, StatefulSet with persistent storage, Services, ConfigMap, Secret, readiness/liveness probes, resource limits

## Project status

- [x] Phase 1: Docker and Docker Compose
- [x] Phase 2: CI/CD with GitHub Actions
- [x] Phase 3: Kubernetes (kind)
- [ ] Phase 4: Observability (Prometheus, Grafana, Alertmanager)
- [ ] Phase 5: Terraform on AWS (EC2 + k3s)
- [ ] Phase 6: Full documentation

## Project structure

```
app/                  FastAPI application
tests/                pytest tests
k8s/                  Kubernetes manifests (namespace, Postgres, app, ConfigMap)
examples/             Example Secret (placeholders only, never applied)
kind-config.yaml      kind cluster config
compose.yaml          Local development with Docker Compose
Dockerfile            Container image
.github/workflows/    CI/CD pipeline
```

## Quick start (Docker Compose)

```bash
cp .env.example .env    # then set your own values
docker compose up --build
```

The API is then available at http://localhost:8000 (interactive docs at `/docs`).

## Deploy to Kubernetes (kind)

**Prerequisites:** Docker, [kind](https://kind.sigs.k8s.io/), kubectl.
The commands below are for PowerShell.

**1. Create the cluster**

```powershell
kind create cluster --name url-shortener --config kind-config.yaml
```

The config sets a fixed API server port (6443). On Windows, a random port in the
dynamic range can be reserved by the system after a reboot, which makes the cluster unreachable.

**2. Create the namespace and set it as the default**

```powershell
kubectl apply -f k8s/namespace.yaml
kubectl config set-context --current --namespace=url-shortener
```

**3. Create the database Secret**

The credentials are read from your local `.env` file (see Quick start) and never committed.
See `examples/secret.example.yaml` for the expected keys.

```powershell
Get-Content .env | ForEach-Object { $k, $v = $_ -split '=', 2; Set-Item "env:$k" $v.Trim() }

kubectl create secret generic postgres-credentials `
  --from-literal=POSTGRES_USER=$env:POSTGRES_USER `
  --from-literal=POSTGRES_PASSWORD=$env:POSTGRES_PASSWORD `
  --from-literal=POSTGRES_DB=$env:POSTGRES_DB
```

**4. Deploy everything**

```powershell
kubectl apply -f k8s/
kubectl get pods -w
```

Wait until all pods are `1/1 Running`. The app pods may restart once or twice
while Postgres is starting up.

**5. Access the app**

```powershell
kubectl port-forward svc/url-shortener 8080:80
```

Then open http://127.0.0.1:8080/docs, or check the endpoints:

```powershell
curl.exe http://127.0.0.1:8080/health    # liveness: the app is running
curl.exe http://127.0.0.1:8080/ready     # readiness: the app can reach the database
```

### What I tested on the cluster

- **Self-healing:** deleted a pod under constant traffic; the Service kept serving requests and a new pod was created automatically
- **Readiness vs liveness:** stopped Postgres; the app pods were removed from the Service but not restarted, and recovered on their own when the database came back
- **Bad deploys:** deployed a non-existent image tag and a too-low memory limit (`OOMKilled`); the old pods kept serving traffic, then `kubectl rollout undo` restored the previous version
- **Drift:** scaled manually, detected the difference with `kubectl diff`, and restored the state from Git with `kubectl apply`
- **Rebuild from Git:** deleted the cluster and recreated it from the manifests in this repository
