# Url-shortener: DevOps Portofolio Project

[![CI](https://github.com/VladLihet/url-shortener/actions/workflows/ci.yml/badge.svg)](https://github.com/VladLihet/url-shortener/actions/workflows/ci.yml)

A simple URL shortener API, built to practise a complete DevOps workflow:
containerization, CI/CD, Kubernetes, observability and infrastructure as code.
The app is intentionally small. The focus is on everything around it.

## Tech stack

- **App**: Python, FastAPI, PostgreSQL, SQLAlchemy
- **Metrics:** Prometheus client (`/metrics` endpoint)
- **Tests:** pytest against a real PostgreSQL database
- **Containers:** Docker (slim base image, non-root user), Docker Compose
- **CI/CD:** GitHub Actions: lint (ruff), tests, image build, Trivy security scan, push to GitHub Container Registry

## Project status

- [x] Phase 1: Docker and Docker Compose
- [x] Phase 2: CI/CD with GitHub Actions
- [ ] Phase 3: Kubernetes (kind)
- [ ] Phase 4: Observability (Prometheus, Grafana, Alertmanager)
- [ ] Phase 5: Terraform on AWS (EC2 + k3s)
- [ ] Phase 6: Full documentation

## Quick start

```bash
cp .env.example .env    # then set your own values
docker compose up --build
```

The API is then available at http://localhost:8000 (interactive docs at `/docs`).
