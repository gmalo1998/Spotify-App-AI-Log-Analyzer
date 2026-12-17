# 🚀 Cloud-Native Multi-Environment DevOps & GitOps Platform

<p align="center">
  <strong>A Production-Oriented 3-Tier Application Deployment Platform on AWS EKS</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Cloud-AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white" />
  <img src="https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" />
  <img src="https://img.shields.io/badge/Container-Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white" />
  <img src="https://img.shields.io/badge/Orchestration-Amazon_EKS-FF9900?style=for-the-badge&logo=amazoneks&logoColor=white" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/GitOps-ArgoCD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white" />
  <img src="https://img.shields.io/badge/Packaging-Helm-0F1689?style=for-the-badge&logo=helm&logoColor=white" />
  <img src="https://img.shields.io/badge/CI%2FCD-GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white" />
  <img src="https://img.shields.io/badge/Registry-Amazon_ECR-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Security-AWS_IAM%20%7C%20OIDC-232F3E?style=for-the-badge&logo=amazonaws&logoColor=white" />
  <img src="https://img.shields.io/badge/Monitoring-Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white" />
  <img src="https://img.shields.io/badge/Visualization-Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white" />
</p>

---

## 📌 Project Overview

An end-to-end **3-tier, multi-environment DevOps and GitOps platform** built on **Amazon Web Services (AWS)** using **Amazon Elastic Kubernetes Service (EKS)**.

Designed around the **Build Once, Deploy Many** principle, this platform automates infrastructure provisioning, application delivery, immutable image promotion, secrets management, and Kubernetes observability.

It combines modular **Terraform**, **GitHub Actions**, **Amazon ECR**, **Helm**, and **ArgoCD** to deliver a consistent and declarative application deployment lifecycle.

The platform supports three isolated application environments:

- **DEV** — Development and continuous integration.
- **QA** — Controlled artifact promotion and application validation.
- **PROD** — Controlled release of QA-verified container images.

The goal is to demonstrate practical cloud engineering, DevSecOps, Infrastructure as Code, Kubernetes operations, and GitOps implementation.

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

- Declarative application deployments using ArgoCD, Helm, and Kubernetes.
- Isolated `dev`, `qa`, and `prod` Kubernetes namespaces.
- Environment-specific Helm values for image versions and configuration.
- Dedicated ArgoCD Applications for each environment.
- Git-based promotion workflows for deployment configuration changes.
- Continuous reconciliation between Git desired state and Kubernetes resources.

### 3. Modular Infrastructure as Code with Terraform

- Automated AWS infrastructure provisioning using reusable Terraform modules.
- Separate bootstrap, shared, and environment-specific infrastructure stacks.
- Amazon S3 remote state management with state locking.
- Isolated state configurations for infrastructure environments.
- Reusable infrastructure workflows for formatting, validation, planning, and controlled application.

### 4. Secure Identity & Secrets Management

- GitHub Actions OIDC federation with AWS IAM.
- No long-lived AWS access keys required in CI/CD workflows.
- EKS Pod Identity for AWS permissions assigned to Kubernetes workloads.
- Least-privilege IAM permissions for platform services and applications.
- AWS Secrets Manager integrated with External Secrets Operator.
- Application credentials kept outside source code and container images.

### 5. Environment-Agnostic Container Configuration

- React frontend served through Nginx.
- Runtime configuration injection using `config.template.js` and `docker-entrypoint.sh`.
- Separation of application binaries from environment-specific runtime configuration.
- Reuse of the same frontend image across environments with different runtime settings.

### 6. AWS Ingress & Traffic Management

- AWS Load Balancer Controller integrated with Amazon EKS.
- Kubernetes Ingress resources for AWS Application Load Balancer provisioning.
- External traffic routing to Kubernetes services.
- Environment-specific ingress configuration.

### 7. Kubernetes Monitoring & Observability

- Prometheus and Grafana integration.
- Kubernetes node and pod resource monitoring.
- CPU and memory utilization tracking.
- Namespace-level workload visibility.
- Grafana dashboards for operational monitoring and troubleshooting.

---

## 🏛️ System Architecture

The following architecture illustrates the AWS infrastructure, application environments, CI/CD integration, GitOps reconciliation, secrets management, and observability components.

```mermaid
flowchart TB
    USERS(["👥 End Users & Administrators"])

    subgraph GITHUB["🟦 GITHUB PLATFORM"]
        REPO["📁 Application & GitOps Repository"]
        ACTIONS["⚙️ GitHub Actions CI/CD"]
        OIDC["🔐 AWS OIDC Federation"]
    end

    subgraph AWS["🟧 AWS CLOUD"]
        ECR[("📦 Amazon ECR")]
        SM[("🔐 AWS Secrets Manager")]

        subgraph VPC["🌐 CUSTOM VPC"]
            ALB["🚦 AWS Application Load Balancers"]

            subgraph EKS["☸️ AMAZON EKS CLUSTER"]
                ARGO["🔄 ArgoCD GitOps Controller"]
                ESO["🔑 External Secrets Operator"]
                MON["📊 Prometheus & Grafana"]

                subgraph DEV["🟩 DEV NAMESPACE"]
                    DFE["Frontend - Nginx"]
                    DBE["Backend - Node.js"]
                end

                subgraph QA["🟨 QA NAMESPACE"]
                    QFE["Frontend - Nginx"]
                    QBE["Backend - Node.js"]
                end

                subgraph PROD["🟥 PROD NAMESPACE"]
                    PFE["Frontend - Nginx"]
                    PBE["Backend - Node.js"]
                end
            end
        end
    end

    DB[("🗄️ MongoDB Atlas")]

    USERS --> ALB
    ALB --> DEV
    ALB --> QA
    ALB --> PROD

    REPO --> ACTIONS
    ACTIONS --> OIDC
    OIDC --> ECR
    ACTIONS -->|"Update Helm values"| REPO

    REPO -.->|"Git desired state"| ARGO
    ARGO -->|"Reconcile deployments"| EKS
    ECR -.->|"Pull container images"| EKS

    SM -.->|"Retrieve secrets"| ESO
    ESO -->|"Synchronize secrets"| EKS

    DEV --> DB
    QA --> DB
    PROD --> DB

    MON -.->|"Collect metrics"| EKS

    classDef users fill:#dbeafe,stroke:#2563eb,color:#1e3a8a,stroke-width:2px
    classDef github fill:#d1e9ff,stroke:#0969da,color:#052c65,stroke-width:2px
    classDef aws fill:#ffedd5,stroke:#f59e0b,color:#7c2d12,stroke-width:2px
    classDef network fill:#e0f2fe,stroke:#0284c7,color:#0c4a6e,stroke-width:2px
    classDef dev fill:#dcfce7,stroke:#16a34a,color:#14532d,stroke-width:2px
    classDef qa fill:#fef3c7,stroke:#d97706,color:#78350f,stroke-width:2px
    classDef prod fill:#fee2e2,stroke:#dc2626,color:#7f1d1d,stroke-width:2px
    classDef ops fill:#f3e8ff,stroke:#9333ea,color:#581c87,stroke-width:2px
    classDef database fill:#ccfbf1,stroke:#0f766e,color:#134e4a,stroke-width:2px

    class USERS users
    class REPO,ACTIONS,OIDC github
    class ECR,SM aws
    class ALB network
    class DFE,DBE dev
    class QFE,QBE qa
    class PFE,PBE prod
    class ARGO,ESO,MON ops
    class DB database

    style GITHUB fill:#eff6ff,stroke:#2563eb,stroke-width:3px
    style AWS fill:#fff7ed,stroke:#f59e0b,stroke-width:3px
    style VPC fill:#f0f9ff,stroke:#0284c7,stroke-width:2px
    style EKS fill:#faf5ff,stroke:#9333ea,stroke-width:2px
    style DEV fill:#f0fdf4,stroke:#16a34a,stroke-width:2px
    style QA fill:#fffbeb,stroke:#d97706,stroke-width:2px
    style PROD fill:#fef2f2,stroke:#dc2626,stroke-width:2px
```

### Architecture Components

| Component | Responsibility |
|---|---|
| GitHub Actions | CI pipelines, image builds, security checks, and GitOps updates |
| Amazon ECR | Stores versioned container images |
| Terraform | Provisions and manages AWS infrastructure |
| Amazon EKS | Hosts application and platform workloads |
| Helm | Packages Kubernetes application deployments |
| ArgoCD | Reconciles Kubernetes resources with Git |
| AWS ALB | Exposes application services externally |
| AWS Secrets Manager | Centralized secrets storage |
| External Secrets Operator | Synchronizes external secrets into Kubernetes |
| Prometheus | Collects cluster and workload metrics |
| Grafana | Visualizes monitoring data |
| MongoDB Atlas | External application database |

---

## 🔄 End-to-End CI/CD & GitOps Promotion Workflow

The delivery pipeline follows an immutable artifact lifecycle. Application images are built once and promoted between environments without rebuilding.

```mermaid
flowchart TD
    A(["👨‍💻 Developer - Local Changes"])
    B["📤 Git Push / Pull Request"]
    C["🌿 development Branch"]

    subgraph CI["🔵 CONTINUOUS INTEGRATION"]
        D["⚙️ GitHub Actions CI"]
        E["🧪 Code Quality & Validation"]
        F["🐳 Docker Build"]
        G["🛡️ Trivy Security Scan"]
        H[("📦 Amazon ECR - SHA Tags")]
        D --> E --> F --> G --> H
    end

    subgraph DEV["🟩 DEVELOPMENT DEPLOYMENT"]
        I["📝 Update DEV Helm Values"]
        J["🔄 ArgoCD - spotify-dev"]
        K["✅ DEV Validation"]
        I --> J --> K
    end

    subgraph QA["🟨 QA PROMOTION"]
        L["👆 Manual QA Workflow"]
        M["📋 QA Promotion Pull Request"]
        N["📝 Update QA Helm Values"]
        O["🔄 ArgoCD - spotify-qa"]
        P["🧪 QA Testing & Sign-off"]
        L --> M --> N --> O --> P
    end

    subgraph PROD["🟥 PRODUCTION RELEASE"]
        Q["🚀 Manual PROD Promotion"]
        R["🔐 Approval Gate"]
        S["📝 Update PROD Helm Values"]
        T["🔄 ArgoCD - spotify-prod"]
        U(["🎯 Production Release"])
        Q --> R --> S --> T --> U
    end

    A --> B --> C --> D
    H --> I
    K --> L
    P --> Q

    H -.->|"Same immutable image"| N
    H -.->|"Same immutable image"| S

    classDef developer fill:#dbeafe,stroke:#2563eb,color:#1e3a8a,stroke-width:2px
    classDef ci fill:#dbeafe,stroke:#2563eb,color:#1e3a8a,stroke-width:2px
    classDef dev fill:#dcfce7,stroke:#16a34a,color:#14532d,stroke-width:2px
    classDef qa fill:#fef3c7,stroke:#d97706,color:#78350f,stroke-width:2px
    classDef prod fill:#fee2e2,stroke:#dc2626,color:#7f1d1d,stroke-width:2px

    class A,B,C developer
    class D,E,F,G,H ci
    class I,J,K dev
    class L,M,N,O,P qa
    class Q,R,S,T,U prod

    style CI fill:#eff6ff,stroke:#2563eb,stroke-width:3px
    style DEV fill:#f0fdf4,stroke:#16a34a,stroke-width:3px
    style QA fill:#fffbeb,stroke:#d97706,stroke-width:3px
    style PROD fill:#fef2f2,stroke:#dc2626,stroke-width:3px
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
2. The development deployment workflow updates DEV Helm values.
3. Image tags are committed to the development GitOps configuration.
4. ArgoCD detects the Git change.
5. ArgoCD reconciles the DEV namespace.
6. The development deployment is validated before promotion.

### Stage 3 — QA Promotion

**Workflow:** `cd-qa.yml`

1. An engineer manually triggers the QA promotion workflow.
2. The workflow reads existing DEV image tags.
3. No new Docker image is built.
4. The reusable GitOps workflow updates QA Helm values and creates a promotion pull request.
5. After review and merge, ArgoCD detects the updated QA configuration.
6. The QA namespace deploys the same ECR image tags used in DEV.
7. QA validation and integration testing are performed.

### Stage 4 — Production Release

**Workflow:** `cd-prod.yml`

1. Production promotion begins after QA validation and approval.
2. Existing QA-verified image tags are promoted to PROD Helm values.
3. GitHub Environment protection can enforce manual approval.
4. After promotion is merged, ArgoCD reconciles the PROD namespace.
5. Production runs the same verified container artifacts.

**Release principle:** Application images remain unchanged across environments. Only environment-specific deployment configuration, secrets, and runtime settings differ.

---

## 🏗️ Infrastructure as Code — Terraform

Infrastructure is organized into reusable Terraform modules and isolated state configurations.

### Terraform Architecture

| Layer | Directory | Responsibilities |
|---|---|---|
| Bootstrap | `terraform/bootstrap/` | S3 remote state backend provisioning |
| Shared | `terraform/environments/shared/` | VPC, subnets, EKS, ECR, and shared platform services |
| DEV | `terraform/environments/dev/` | DEV-specific IAM and secrets configuration |
| QA | `terraform/environments/qa/` | QA-specific IAM and secrets configuration |
| PROD | `terraform/environments/prod/` | PROD-specific IAM and secrets configuration |

### Reusable Terraform Modules

| Module | Responsibility |
|---|---|
| `vpc` | VPC, public/private subnets, routing, and NAT |
| `eks` | EKS cluster, node groups, IAM, and Pod Identity |
| `alb` | AWS Load Balancer Controller IAM and integration |
| `ecr` | Private container repositories |
| `secrets-manager` | Environment-specific application secrets |
| `monitoring` | Prometheus and Grafana infrastructure |

### Terraform CI/CD Guardrails

- Automated Terraform formatting and validation.
- Pull-request-based Terraform planning.
- Environment-specific AWS IAM roles.
- GitHub OIDC authentication.
- Controlled Terraform apply operations.
- Remote state management using Amazon S3 and state locking.

---

## 🔐 Security & Secrets Management

| Security Layer | Implementation |
|---|---|
| CI/CD Authentication | GitHub Actions OIDC Federation with AWS IAM |
| AWS Workload Identity | EKS Pod Identity |
| Permission Management | Least-privilege IAM roles and policies |
| Secrets Storage | AWS Secrets Manager |
| Secrets Synchronization | External Secrets Operator |
| Container Security | Trivy image vulnerability scanning |
| Code Quality | SonarQube quality analysis |
| Network Exposure | Private EKS worker nodes and AWS ALB ingress |
| Container Build | Multi-stage Docker builds and `.dockerignore` |

### Secrets Management Flow

1. Application secrets are stored in AWS Secrets Manager.
2. EKS workloads authenticate using assigned Pod Identity roles where applicable.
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

| Tool | Purpose |
|---|---|
| Prometheus | Metrics collection and monitoring |
| Grafana | Metrics visualization and dashboards |
| Kubernetes Metrics | Resource utilization and workload visibility |
| ArgoCD UI | GitOps sync and application health status |

---

## 🧰 Technology Stack

| Category | Technologies |
|---|---|
| Cloud | AWS |
| Infrastructure as Code | Terraform |
| Containers | Docker |
| Container Orchestration | Amazon EKS, Kubernetes |
| Container Registry | Amazon ECR |
| CI/CD | GitHub Actions |
| GitOps | ArgoCD |
| Kubernetes Packaging | Helm |
| Identity & Access | AWS IAM, GitHub OIDC, EKS Pod Identity |
| Secrets Management | AWS Secrets Manager, External Secrets Operator |
| Ingress | AWS Load Balancer Controller, ALB |
| Code Quality | SonarQube |
| Security Scanning | Trivy |
| Monitoring | Prometheus, Grafana |
| Frontend | React, Nginx |
| Backend | Node.js |
| Database | MongoDB Atlas |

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

## 🖼️ Screenshots & Live Implementation Evidence

The following screenshots showcase the actual implementation of the CI/CD pipeline, GitOps deployments, cluster topology, monitoring dashboards, and application.

### ⚙️ GitHub Actions — CI/CD Pipeline

![GitHub Actions CI/CD Pipeline](./docs/images/ci-pipeline.png)

### 🔄 ArgoCD — Multi-Environment Applications

![ArgoCD DEV and QA Applications](./docs/images/argocd-apps.png)

### ☸️ ArgoCD — Kubernetes Resource Topology

![ArgoCD Resource Network Topology](./docs/images/argocd-network.png)

### 📊 Prometheus & Grafana — Monitoring Dashboard

![Grafana Kubernetes Monitoring Dashboard](./docs/images/grafana-metrics.png)

### 🌐 Live Application — AWS ALB Deployment

![Live Application](./docs/images/live-app.png)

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

<p align="center">
  <strong>Built to demonstrate practical DevOps, DevSecOps, AWS, Kubernetes, Terraform, CI/CD, and GitOps engineering.</strong>
</p>