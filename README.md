# 🚀 CloudPulse API — End-to-End CI/CD & Containerization

![CloudPulse CI/CD Pipeline](https://github.com/sandundimantha/devops-journey/actions/workflows/ci-pipeline.yml/badge.svg)

A containerized Node.js/Express microservice built to demonstrate modern DevOps workflows, including Docker multi-stage packaging, automated CI/CD pipelines, and container smoke testing.

## 🛠️ Tech Stack
* **Application:** Node.js, Express.js
* **Containerization:** Docker (`node:20-alpine`)
* **CI/CD Automation:** GitHub Actions
* **Version Control:** Git & GitHub (Feature Branch & Pull Request Workflow)

## ⚙️ CI/CD Pipeline Architecture
Every push or pull request to the `main` branch automatically triggers the GitHub Actions workflow (`.github/workflows/ci-pipeline.yml`):
1. **Code Checkout:** Pulls the latest source code.
2. **Docker Build:** Builds an immutable container image tagged with the Git commit SHA.
3. **Automated Smoke Testing:** Spins up the container in detached mode and executes `curl` health checks against `/` and `/health` endpoints.
4. **Cleanup:** Tears down test containers post-verification.

## 💻 Run Locally with Docker
```bash
# Build the Docker image
docker build -t cloudpulse-api .

# Run the container
docker run -p 8080:8080 cloudpulse-api# devops-journey