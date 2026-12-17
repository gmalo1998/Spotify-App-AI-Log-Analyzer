# 🚀 Cloud-Native Multi-Environment DevOps & GitOps Platform

\<p align="center">
&#x20; \<strong>A Production-Oriented 3-Tier Application Deployment Platform on AWS EKS\</strong>
\</p>

\<p align="center">
&#x20; \<img src="[https://img.shields.io/badge/Cloud-AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white](https://img.shields.io/badge/Cloud-AWS-FF9900?style=for-the-badge\&logo=amazonaws\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge\&logo=terraform\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/Container-Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white](https://img.shields.io/badge/Container-Kubernetes-326CE5?style=for-the-badge\&logo=kubernetes\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/Orchestration-Amazon_EKS-FF9900?style=for-the-badge&logo=amazoneks&logoColor=white](https://img.shields.io/badge/Orchestration-Amazon_EKS-FF9900?style=for-the-badge\&logo=amazoneks\&logoColor=white)" />
\</p>

\<p align="center">
&#x20; \<img src="[https://img.shields.io/badge/GitOps-ArgoCD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white](https://img.shields.io/badge/GitOps-ArgoCD-EF7B4D?style=for-the-badge\&logo=argo\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/Packaging-Helm-0F1689?style=for-the-badge&logo=helm&logoColor=white](https://img.shields.io/badge/Packaging-Helm-0F1689?style=for-the-badge\&logo=helm\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/CI%2FCD-GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-2088FF?style=for-the-badge\&logo=githubactions\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/Registry-Amazon_ECR-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white](https://img.shields.io/badge/Registry-Amazon_ECR-FF9900?style=for-the-badge\&logo=amazonaws\&logoColor=white)" />
\</p>

\<p align="center">
&#x20; \<img src="[https://img.shields.io/badge/Security-AWS_IAM%20%7C%20OIDC-232F3E?style=for-the-badge&logo=amazonaws&logoColor=white](https://img.shields.io/badge/Security-AWS_IAM%20%7C%20OIDC-232F3E?style=for-the-badge\&logo=amazonaws\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/Monitoring-Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white](https://img.shields.io/badge/Monitoring-Prometheus-E6522C?style=for-the-badge\&logo=prometheus\&logoColor=white)" />
&#x20; \<img src="[https://img.shields.io/badge/Visualization-Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white](https://img.shields.io/badge/Visualization-Grafana-F46800?style=for-the-badge\&logo=grafana\&logoColor=white)" />
\</p>

---

## 📌 Project Overview

This project demonstrates an end-to-end, **3-tier, multi-environment DevOps and GitOps platform** built on **Amazon Web Services (AWS)** using **Amazon Elastic Kubernetes Service (EKS)**.

Designed around the **Build Once, Deploy Many** principle, the platform automates infrastructure provisioning, application delivery, image promotion, secrets management, and Kubernetes observability.

It uses modular **Terraform** for Infrastructure as Code, **GitHub Actions** for CI/CD automation, **Amazon ECR** for immutable container artifacts, and **ArgoCD with Helm** for declarative Kubernetes deployments.

The architecture supports three isolated application environments:

- **DEV** — Continuous integration and development deployment.
- **QA** — Controlled promotion and application validation.
- **PROD** — Controlled release of QA-verified container images.

The objective is to demonstrate practical cloud engineering, DevSecOps, infrastructure automation, and GitOps implementation using modern AWS-native services and open-source tooling.

---

## ⭐ Core Engineering Highlights

### 1. Build Once, Deploy Many — Immutable Artifacts

- Builds frontend and backend Docker images using commit-based version tags.
- Performs application validation, code quality checks, and container vulnerability scanning.
- Publishes verified container images to Amazon ECR.
- Promotes the same existing image tags across `dev → qa → prod`.
- Avoids rebuilding application binaries between environments.
- Maintains artifact consistency and traceability throughout the release lifecycle.

### 2. Multi-Environment GitOps with ArgoCD

- Implements declarative application deployments using ArgoCD, Helm, and Kubernetes.
- Maintains isolated `dev`, `qa`, and `prod` Kubernetes namespaces.
- Uses environment-specific Helm values for image versions and configuration.
- Manages each environment through dedicated ArgoCD Applications.
- Uses Git-based promotion workflows to update deployment manifests.
- Allows ArgoCD to continuously reconcile the cluster with the desired Git state.

### 3. Modular Infrastructure as Code with Terraform

- Automates AWS infrastructure provisioning using reusable Terraform modules.
- Separates infrastructure into bootstrap, shared, and environment-specific stacks.
- Uses Amazon S3 for remote Terraform state management.
- Maintains isolated state keys for infrastructure components and environments.
- Implements reusable infrastructure workflows for validation, planning, and controlled application.

### 4. Zero-Trust-Oriented Security & Identity Management

- Integrates GitHub Actions with AWS IAM using OIDC federation.
- Eliminates the need for long-lived AWS access keys in CI/CD workflows.
- Uses EKS Pod Identity for AWS permissions assigned to Kubernetes workloads.
- Applies least-privilege IAM permissions for platform services and applications.
- Integrates AWS Secrets Manager with External Secrets Operator.
- Keeps application credentials outside source code and container images.

### 5. Environment-Agnostic Container Configuration

- Uses a React frontend served through Nginx.
- Implements runtime configuration injection through `config.template.js` and `docker-entrypoint.sh`.
- Separates application binaries from environment-specific runtime configuration.
- Supports the same frontend image across multiple environments with different runtime settings.

### 6. AWS Ingress & Traffic Management

- Integrates AWS Load Balancer Controller with Amazon EKS.
- Uses Kubernetes Ingress resources to provision and manage AWS Application Load Balancers.
- Routes external application traffic to Kubernetes services.
- Supports environment-specific application ingress configurations.

### 7. Kubernetes Monitoring & Observability

- Integrates Prometheus and Grafana for cluster and workload monitoring.
- Tracks Kubernetes node and pod resource utilization.
- Monitors CPU and memory consumption.
- Provides visibility into namespace-level workload health.
- Uses Grafana dashboards for operational monitoring and troubleshooting.

---

## 🏛️ System Architecture

The following architecture illustrates the relationship between application delivery, AWS infrastructure, GitOps reconciliation, security, and monitoring.

```mermaid
flowchart TB
    USERS(["End Users & Administrators"])

    subgraph GITHUB["GitHub Platform"]
        REPO["Application & GitOps Repository"]
        ACTIONS["GitHub Actions CI/CD"]
        OIDC["AWS OIDC Federation"]
    end

    subgraph AWS["AWS Cloud - Custom VPC"]
        ECR[("Amazon ECR")]
        SM[("AWS Secrets Manager")]

        subgraph VPC["VPC"]
            ALB["AWS Application Load Balancers"]

            subgraph EKS["Amazon EKS - Kubernetes Cluster"]
                ARGO["ArgoCD GitOps Controller"]
                ESO["External Secrets Operator"]
                MON["Prometheus & Grafana"]

                subgraph DEV["DEV Namespace"]
                    DFE["Frontend"]
                    DBE["Backend"]
                end

                subgraph QA["QA Namespace"]
                    QFE["Frontend"]
                    QBE["Backend"]
                end

                subgraph PROD["PROD Namespace"]
                    PFE["Frontend"]
                    PBE["Backend"]
                end
            end
        end
    end

    DB[("MongoDB Atlas")]

    USERS --> ALB
    ALB --> DEV
    ALB --> QA
    ALB --> PROD

    REPO --> ACTIONS
    ACTIONS --> OIDC
    OIDC --> ECR
    ACTIONS -->|"Update Helm values"| REPO

    REPO -.->|"Watch desired Git state"| ARGO
    ARGO -->|"Reconcile deployments"| EKS
    ECR -.->|"Pull container images"| EKS

    SM -.->|"Retrieve secrets"| ESO
    ESO -->|"Synchronize secrets"| EKS

    DEV --> DB
    QA --> DB
    PROD --> DB

    MON -.->|"Collect metrics"| EKS

    classDef aws fill:#fff3e0,stroke:#ff9900,color:#232f3e
    classDef git fill:#e8f0fe,stroke:#4285f4,color:#202124
    classDef ops fill:#f3e8ff,stroke:#9333ea,color:#202124

    class ECR,SM,ALB aws
    class REPO,ACTIONS,OIDC git
    class ARGO,ESO,MON ops
```

### Architecture Design

| Component                 | Responsibility                                                  |
| ------------------------- | --------------------------------------------------------------- |
| GitHub Actions            | CI pipelines, image builds, security checks, and GitOps updates |
| Amazon ECR                | Stores versioned container images                               |
| Terraform                 | Provisions and manages AWS infrastructure                       |
| Amazon EKS                | Hosts the application and platform workloads                    |
| Helm                      | Packages Kubernetes application deployments                     |
| ArgoCD                    | Reconciles Kubernetes resources with Git                        |
| AWS ALB                   | Exposes application services externally                         |
| AWS Secrets Manager       | Centralized application secrets storage                         |
| External Secrets Operator | Synchronizes external secrets into Kubernetes                   |
| Prometheus                | Collects cluster and workload metrics                           |
| Grafana                   | Visualizes monitoring data                                      |
| MongoDB Atlas             | External application database                                   |

---

## 🔄 End-to-End CI/CD & GitOps Promotion Workflow

The delivery pipeline follows an immutable artifact lifecycle. Application images are built once and promoted between environments without rebuilding.

```mermaid
flowchart TD
    A["Developer - Local Changes"]
    B["Push / Pull Request"]
    C["development Branch"]
    D["GitHub Actions CI"]
    E["Code Quality & Validation"]
    F["Docker Build & Trivy Scan"]
    G["Amazon ECR - Commit SHA Tags"]

    H["DEV GitOps Update"]
    I["ArgoCD - spotify-dev"]
    J["DEV Validation"]

    K["Manual QA Promotion"]
    L["QA Promotion Pull Request"]
    M["QA Helm Values Updated"]
    N["ArgoCD - spotify-qa"]
    O["QA Testing & Sign-off"]

    P["Controlled PROD Promotion"]
    Q["Approval Gate"]
    R["PROD Helm Values Updated"]
    S["ArgoCD - spotify-prod"]
    T["Production Release"]

    A --> B --> C --> D
    D --> E --> F --> G
    G --> H --> I --> J
    J --> K --> L --> M --> N
    N --> O --> P --> Q --> R --> S --> T

    G -.->|"Same immutable image"| M
    G -.->|"Same immutable image"| R

    classDef ci fill:#dbeafe,stroke:#2563eb,color:#172554
    classDef gitops fill:#f3e8ff,stroke:#9333ea,color:#3b0764
    classDef release fill:#dcfce7,stroke:#16a34a,color:#14532d

    class D,E,F,G ci
    class H,I,L,M,N gitops
    class Q,R,S,T release
```

### Stage 1 — Application CI & Image Publishing

**Workflow:** `.github/workflows/ci.yml`

1. Developers push changes or create pull requests targeting the development branch.
2. GitHub Actions executes application validation and build jobs.
3. Frontend and backend undergo their respective build and syntax checks.
4. Docker images are built and scanned using Trivy.
5. GitHub Actions authenticates with AWS through OIDC.
6. Verified images are pushed to Amazon ECR using commit-based tags.

### Stage 2 — Development Deployment

**Workflow:** `cd-dev.yml`

1. The CI pipeline completes successfully and publishes the images.
2. The development deployment workflow updates the DEV Helm values.
3. The image tags are committed to the development GitOps configuration.
4. ArgoCD detects the Git change.
5. ArgoCD reconciles the DEV namespace and deploys the updated application images.
6. The development deployment is validated before promotion.

### Stage 3 — QA Promotion

**Workflow:** `cd-qa.yml`

1. An engineer manually triggers the QA promotion workflow.
2. The workflow reads the existing DEV image tags.
3. No new Docker image is built.
4. The reusable GitOps workflow updates the QA Helm values and creates a promotion pull request.
5. After the pull request is reviewed and merged, ArgoCD detects the updated QA configuration.
6. The QA namespace deploys the same ECR image tags used in DEV.
7. QA validation and integration testing are performed against the QA environment.

### Stage 4 — Production Release

**Workflow:** `cd-prod.yml`

1. Production promotion begins after QA validation and approval.
2. The existing QA-verified image tags are promoted to the PROD Helm configuration.
3. GitHub Environment protection can enforce manual approval before production changes.
4. After the promotion is merged, ArgoCD reconciles the PROD namespace.
5. The production application runs the same verified container artifacts.

**Release principle:** Application images remain unchanged across environments. Only environment-specific deployment configuration, secrets, and runtime settings differ.

---

## 🏗️ Infrastructure as Code — Terraform

Infrastructure is organized into reusable Terraform modules and isolated state configurations.

### Terraform Architecture

| Layer     | Directory                        | Responsibilities                                     |
| --------- | -------------------------------- | ---------------------------------------------------- |
| Bootstrap | `terraform/bootstrap/`           | S3 remote state backend provisioning                 |
| Shared    | `terraform/environments/shared/` | VPC, subnets, EKS, ECR, and shared platform services |
| DEV       | `terraform/environments/dev/`    | DEV-specific IAM and secrets configuration           |
| QA        | `terraform/environments/qa/`     | QA-specific IAM and secrets configuration            |
| PROD      | `terraform/environments/prod/`   | PROD-specific IAM and secrets configuration          |

### Reusable Terraform Modules

| Module            | Responsibility                                   |
| ----------------- | ------------------------------------------------ |
| `vpc`             | VPC, public/private subnets, routing, and NAT    |
| `eks`             | EKS cluster, node groups, IAM, and Pod Identity  |
| `alb`             | AWS Load Balancer Controller IAM and integration |
| `ecr`             | Private container repositories                   |
| `secrets-manager` | Environment-specific application secrets         |
| `monitoring`      | Prometheus and Grafana infrastructure            |

### Terraform CI/CD Guardrails

- Automated Terraform formatting and validation.
- Pull-request-based Terraform planning.
- Environment-specific AWS IAM roles.
- GitHub OIDC authentication.
- Controlled Terraform apply operations.
- Remote state management using Amazon S3 and state locking.

---

## 🔐 Security & Secrets Management

Security is integrated into both the CI/CD pipeline and the Kubernetes runtime architecture.

| Security Layer          | Implementation                                |
| ----------------------- | --------------------------------------------- |
| CI/CD Authentication    | GitHub Actions OIDC Federation with AWS IAM   |
| AWS Workload Identity   | EKS Pod Identity                              |
| Permission Management   | Least-privilege IAM roles and policies        |
| Secrets Storage         | AWS Secrets Manager                           |
| Secrets Synchronization | External Secrets Operator                     |
| Container Security      | Trivy image vulnerability scanning            |
| Code Quality            | SonarQube quality analysis                    |
| Network Exposure        | Private EKS worker nodes and AWS ALB ingress  |
| Container Build         | Multi-stage Docker builds and `.dockerignore` |

### Secrets Management Flow

1. Application secrets are stored in AWS Secrets Manager.
2. EKS workloads authenticate using their assigned Pod Identity roles where applicable.
3. External Secrets Operator retrieves configured secrets.
4. Secrets are synchronized into Kubernetes Secrets.
5. Applications consume the required runtime configuration without storing sensitive values in Git.

---

## 📊 Monitoring & Observability

The platform integrates Prometheus and Grafana to provide visibility into Kubernetes cluster and workload health.

### Monitoring Capabilities

- Kubernetes node resource utilization.
- Pod-level CPU and memory consumption.
- Namespace-level resource monitoring.
- Pod restart and workload health visibility.
- Cluster and application operational dashboards.

### Monitoring Stack

| Tool               | Purpose                                      |
| ------------------ | -------------------------------------------- |
| Prometheus         | Metrics collection and monitoring            |
| Grafana            | Metrics visualization and dashboards         |
| Kubernetes Metrics | Resource utilization and workload visibility |
| ArgoCD UI          | GitOps sync and application health status    |

---

## 🧰 Technology Stack

| Category                | Technologies                                   |
| ----------------------- | ---------------------------------------------- |
| Cloud                   | AWS                                            |
| Infrastructure as Code  | Terraform                                      |
| Containers              | Docker                                         |
| Container Orchestration | Amazon EKS, Kubernetes                         |
| Container Registry      | Amazon ECR                                     |
| CI/CD                   | GitHub Actions                                 |
| GitOps                  | ArgoCD                                         |
| Kubernetes Packaging    | Helm                                           |
| Identity & Access       | AWS IAM, GitHub OIDC, EKS Pod Identity         |
| Secrets Management      | AWS Secrets Manager, External Secrets Operator |
| Ingress                 | AWS Load Balancer Controller, ALB              |
| Code Quality            | SonarQube                                      |
| Security Scanning       | Trivy                                          |
| Monitoring              | Prometheus, Grafana                            |
| Frontend                | React, Nginx                                   |
| Backend                 | Node.js                                        |
| Database                | MongoDB Atlas                                  |

---

## 📁 Repository Structure

```text
.
├── .github/
│   └── workflows/
│       ├── ci.yml
│       ├── cd-dev.yml
│       ├── cd-qa.yml
│       ├── cd-prod.yml
│       ├── reusable-gitops-promote.yml
│       ├── terraform-common.yml
│       ├── terraform-apply-common.yml
│       ├── terraform-shared.yml
│       ├── terraform-dev.yml
│       ├── terraform-qa.yml
│       └── terraform-prod.yml
│
├── terraform/
│   ├── bootstrap/
│   ├── environments/
│   │   ├── shared/
│   │   ├── dev/
│   │   ├── qa/
│   │   └── prod/
│   └── modules/
│       ├── vpc/
│       ├── eks/
│       ├── alb/
│       ├── ecr/
│       ├── secrets-manager/
│       └── monitoring/
│
├── helm-charts/
│   ├── aws-load-balancer-controller/
│   └── spotify-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       ├── environments/
│       │   ├── dev/
│       │   ├── qa/
│       │   └── prod/
│       └── templates/
│
├── argocd/
│   ├── dev-application.yaml
│   ├── qa-application.yaml
│   ├── prod-application.yaml
│   └── dev-external-secrets-application.yaml
│
├── application/
│   ├── backend/
│   │   ├── Dockerfile
│   │   └── src/
│   └── frontend/
│       ├── Dockerfile
│       ├── config.template.js
│       └── docker-entrypoint.sh
│
├── docs/
│   └── images/
│       ├── ci-pipeline.png
│       ├── argocd-apps.png
│       ├── argocd-network.png
│       ├── grafana-metrics.png
│       └── live-app.png
│
└── scripts/
    └── install-argocd.sh
```

---

## ⚙️ Deployment & Operations Runbook

### Prerequisites

Install and configure:

- AWS CLI v2
- Terraform `>= 1.5`
- kubectl
- Helm `>= 3.x`
- Docker
- Git

An AWS account, appropriate IAM permissions, and a GitHub repository configured for OIDC federation are also required.

### 1. Provision the Remote State Backend

```bash
cd terraform/bootstrap

terraform init
terraform validate
terraform plan
terraform apply
```

### 2. Provision Shared Infrastructure

```bash
cd ../environments/shared

terraform init
terraform validate
terraform plan
terraform apply
```

### 3. Provision Environment-Specific Resources

```bash
cd ../dev

terraform init
terraform validate
terraform plan
terraform apply
```

Repeat the environment-specific process for QA and PROD when required.

### 4. Configure EKS Access

```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name <eks-cluster-name>

kubectl get nodes
```

### 5. Bootstrap ArgoCD

Run the installation script from the repository root:

```bash
chmod +x scripts/install-argocd.sh
./scripts/install-argocd.sh
```

Register the application definitions:

```bash
kubectl apply -f argocd/dev-application.yaml
kubectl apply -f argocd/qa-application.yaml
kubectl apply -f argocd/prod-application.yaml
```

### 6. Verify the Environment

```bash
kubectl get namespaces
kubectl get pods -n dev
kubectl get pods -n qa
kubectl get pods -n prod

kubectl get applications -n argocd
```

### 7. Access ArgoCD & Grafana

ArgoCD:

```bash
kubectl port-forward svc/argocd-server \
  -n argocd 8080:443
```

Open: `https://localhost:8080`

Grafana:

```bash
kubectl port-forward svc/monitoring-grafana \
  -n monitoring 3000:80
```

Open: `http://localhost:3000`

---

## 🖼️ Screenshots & Implementation Evidence

The following screenshots can be added to demonstrate the actual running implementation.

| Component                | Screenshot                        |
| ------------------------ | --------------------------------- |
| GitHub Actions CI/CD     | `docs/images/ci-pipeline.png`     |
| ArgoCD Applications      | `docs/images/argocd-apps.png`     |
| ArgoCD Resource Topology | `docs/images/argocd-network.png`  |
| Grafana Monitoring       | `docs/images/grafana-metrics.png` |
| Running Application      | `docs/images/live-app.png`        |

### GitHub Actions Pipeline



### ArgoCD Multi-Environment Applications



### ArgoCD Resource Topology



### Prometheus & Grafana Monitoring



### Application Deployment



---

## 🎯 Key Engineering Principles

- **Build Once, Deploy Many:** Reuse the same verified image artifacts across environments.
- **Infrastructure as Code:** Manage AWS resources declaratively using Terraform.
- **GitOps:** Maintain Git as the source of truth for Kubernetes deployments.
- **Environment Isolation:** Separate application configuration and runtime resources by environment.
- **Least Privilege:** Restrict AWS access to explicitly authorized identities and workloads.
- **Secure Configuration:** Keep sensitive application credentials outside source control.
- **Continuous Observability:** Monitor cluster and workload health through Prometheus and Grafana.
- **Controlled Releases:** Promote verified artifacts through environment-specific workflows.

---

## 📜 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

\<p align="center">   \<strong>Built to demonstrate practical DevOps, DevSecOps, AWS, Kubernetes, Terraform, CI/CD, and GitOps engineering.\</strong> \</p>
