# Wisecow – Docker and Kubernetes Deployment

This project is about containerizing a simple Wisecow application and deploying it on Kubernetes.

I started by running the application locally, then created a Docker image for it. After that, I deployed the container on a local Kubernetes cluster using Minikube.

I also configured Traefik as an Ingress Controller to access the application over HTTPS. Finally, I used GitHub Actions to automate the Docker build, image push and Kubernetes deployment testing.

# Cow wisdom web server

## Prerequisites

```
sudo apt install fortune-mod cowsay -y
```

## How to use?

1. Run `./wisecow.sh`
2. Point the browser to server port (default 4499)

## What to expect?
![wisecow](https://github.com/nyrahul/wisecow/assets/9133227/8d6bfde3-4a5a-480e-8d55-3fef60300d98)

# Problem Statement
Deploy the wisecow application as a k8s app

## Requirement
1. Create Dockerfile for the image and corresponding k8s manifest to deploy in k8s env. The wisecow service should be exposed as k8s service.
2. Github action for creating new image when changes are made to this repo
3. [Challenge goal]: Enable secure TLS communication for the wisecow app.

## Expected Artifacts
1. Github repo containing the app with corresponding dockerfile, k8s manifest, any other artifacts needed.
2. Github repo with corresponding github action.
3. Github repo should be kept private and the access should be enabled for following github IDs: nyrahul

## Project Structure

```text
wisecow/
│
├── .github/
│   └── workflows/
│       └── ci-cd.yml
│
├── k8s/
│   ├── deployment.yml
│   ├── service.yml
│   └── ingress.yml
│
├── Dockerfile
├── wisecow.sh
├── .gitignore
└── README.md
```

### Files and their purpose

- `Dockerfile` – Contains the instructions to build the Wisecow Docker image.
- `wisecow.sh` – The Bash script that runs the application and serves random quotes.
- `deployment.yml` – Defines how Wisecow containers run as Pods in Kubernetes.
- `service.yml` – Provides a stable network endpoint to access the application.
- `ingress.yml` – Configures external access through Traefik with HTTPS.
- `ci-cd.yml` – Automates Docker image building, pushing and Kubernetes deployment testing using GitHub Actions.
## Tools and Technologies

| Tool | How I used it |
|---|---|
| Bash | Ran the Wisecow application |
| Docker | Created and tested the container image |
| Docker Hub | Stored the Docker image |
| Kubernetes | Managed the application deployment |
| Minikube | Created a local Kubernetes cluster |
| kubectl | Applied and checked Kubernetes resources |
| Helm | Installed Traefik in the cluster |
| Traefik | Managed Ingress and HTTPS access |
| OpenSSL | Generated a self-signed TLS certificate |
| Git and GitHub | Managed and hosted the project |
| GitHub Actions | Automated the build, push and deployment testing |
| WSL Ubuntu | Used as the development environment |

How the Application Works

Wisecow is a small Bash-based application that displays random quotes using a cow character.

It uses three main utilities:

fortune generates a random quote.

cowsay displays the quote inside an ASCII cow.

netcat listens for incoming HTTP requests on port 4499 and sends the response.

Whenever a request reaches the application, it generates a quote and returns it as an HTML response.

Docker Implementation

I created a Dockerfile using Ubuntu 24.04 as the base image.

The Dockerfile installs the required application dependencies, copies the Bash script into the container, sets the working directory and starts the application.

I built the image locally and tested it by running a container with port 4499 mapped to the host.

The image was also pushed to Docker Hub so that Kubernetes could pull it.

Kubernetes Deployment

I used Minikube to create a local Kubernetes cluster.

I created the following Kubernetes resources:

Deployment: Runs the Wisecow application as a Pod.

Service: Provides a stable network endpoint to access the application.

Ingress: Routes incoming requests to the Wisecow Service through Traefik.

I used kubectl to apply the configuration files and check the status of the Pods, Deployment and Service.

HTTPS Configuration

I installed Traefik using Helm and configured it as the Ingress Controller.

I generated a self-signed TLS certificate using OpenSSL and created a Kubernetes TLS Secret from the certificate and private key.

The Ingress configuration uses this Secret to enable HTTPS access to the application.

I tested the HTTPS connection locally. Since the certificate is self-signed, browsers and clients may show a certificate trust warning.

CI/CD Pipeline

I created a GitHub Actions workflow to automate the build and deployment testing process.

The workflow has two jobs:

1. Build

Checks out the source code.

Checks for the required application files.

Logs in to Docker Hub using GitHub Secrets.

Builds the Docker image.

Pushes the image to Docker Hub with latest and commit-specific tags.

2. Deploy

Starts a temporary Minikube cluster on the GitHub Actions runner.

Applies the Kubernetes Deployment and Service configurations.

Updates the Deployment to use the newly built image.

Waits for the Deployment to become ready.

Tests the application using port forwarding and an HTTP request.

Both jobs completed successfully.

The Kubernetes cluster created by the GitHub Actions workflow is temporary and is used to validate the deployment. It is not a permanent hosting environment.

What I Learned

Through this project, I got practical experience with:

Creating and running Docker containers.

Understanding the relationship between Docker images and containers.

Deploying applications using Kubernetes Deployments and Services.

Configuring Ingress and HTTPS access.

Using Helm to install a Kubernetes component.

Automating Docker builds and Kubernetes deployment testing with GitHub Actions.

Troubleshooting issues across the application, container and Kubernetes environment.
## Monitoring Scripts

As part of this project, I also created two Bash scripts to practise basic system and application monitoring.

### 1. Application Health Checker

The script checks whether the Wisecow application is responding by sending an HTTP request using `curl`.

- Checks the HTTP status code.
- Reports whether the application is UP or DOWN.
- Displays a timestamp with the result.
- Saves the output in a log file.

Run it using:

```bash
./scripts/app_health_check.sh
```

### 2. System Health Monitoring

This script checks basic Linux system resource usage and displays alerts when configured thresholds are exceeded.

- CPU usage
- Memory usage
- Disk usage
- Running processes
- Top CPU-consuming processes

The results are also saved in a log file.

Run it using:

```bash
./scripts/system_health_check.sh
```
