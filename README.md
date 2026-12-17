# Cloud-Native Multi-Environment DevOps Platform (3-Tier Web Application)

[![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com/)
[![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Amazon EKS](https://img.shields.io/badge/Kubernetes-Amazon_EKS-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](https://aws.amazon.com/eks/)
[![ArgoCD](https://img.shields.io/badge/GitOps-ArgoCD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white)](https://argo-cd.readthedocs.io/)
[![Helm](https://img.shields.io/badge/Packaging-Helm-0F1689?style=for-the-badge&logo=helm&logoColor=white)](https://helm.sh/)
[![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![Prometheus](https://img.shields.io/badge/Metrics-Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)](https://prometheus.io/)
[![Grafana](https://img.shields.io/badge/Dashboards-Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://grafana.com/)

A production-grade, **3-tier, multi-environment (`dev`, `qa`, `prod`) DevOps & GitOps platform** built on **AWS EKS**. Designed around the **"Build Once, Deploy Many"** immutable artifact philosophy, this project automates the entire cloud infrastructure lifecycle with modular **Terraform**, secures workloads with **OIDC, EKS Pod Identity, and AWS Secrets Manager**, delivers continuous deployment via **GitHub Actions + Helm + ArgoCD**, and provides full cluster observability with **Prometheus & Grafana**.

---

## Core DevOps Highlights

* **Build Once, Deploy Many (Immutable Artifacts):** Container images are built, linted, security-scanned, and pushed to **Amazon ECR** exactly once per commit SHA. Promotion across `dev` → `qa` → `prod` moves the verified image tag via GitOps—never rebuilding binaries between environments.
* **Runtime Configuration Injection:** The React/Nginx frontend uses `config.template.js` + `docker-entrypoint.sh` to inject environment-specific variables at container startup, enabling true environment-agnostic container images.
* **Declarative GitOps with ArgoCD:** Each environment (`dev`, `qa`, `prod`) runs in an isolated Kubernetes namespace managed by dedicated ArgoCD Applications synced to environment-specific Helm values.
* **Modular Infrastructure as Code (IaC):** Automated AWS provisioning using reusable Terraform modules (`vpc`, `eks`, `alb`, `ecr`, `secrets-manager`, `monitoring`) with remote state management and isolated environment states (`bootstrap`, `shared`, `dev`, `qa`, `prod`).
* **Zero-Trust Security Architecture:**
  * **GitHub Actions OIDC Federation** to AWS IAM (zero long-lived AWS access keys).
  * **EKS Pod Identity** and least-privilege IAM roles scoped per service (ALB Controller, External Secrets Operator, application pods).
  * **AWS Secrets Manager + External Secrets Operator (ESO)** for centralized, automated secret synchronization into Kubernetes.
* **Environment-Isolated Ingress:** Dedicated AWS Application Load Balancers (ALBs) provisioned per environment via the **AWS Load Balancer Controller**.
* **Production Observability:** Prometheus & Grafana stack monitoring Kubernetes compute resources, namespace quotas, and pod-level CPU/memory utilization.

---

## System Architecture

```mermaid
flowchart TB
    subgraph Users["End Users & Admins"]
        U1[Dev / QA / Prod Traffic]
    end

    subgraph AWS["AWS Cloud (Custom VPC: Public & Private Subnets)"]
        subgraph Public["Public Subnets"]
            ALB_DEV[ALB - Dev Ingress]
            ALB_QA[ALB - QA Ingress]
            ALB_PROD[ALB - Prod Ingress]
        end

        subgraph EKS["Amazon EKS Cluster (Private Subnets)"]
            subgraph NS_DEV["Namespace: dev"]
                FE_DEV[Frontend Pods - Nginx]
                BE_DEV[Backend Pods - Node.js]
            end
            subgraph NS_QA["Namespace: qa"]
                FE_QA[Frontend Pods - Nginx]
                BE_QA[Backend Pods - Node.js]
            end
            subgraph NS_PROD["Namespace: prod"]
                FE_PROD[Frontend Pods - Nginx]
                BE_PROD[Backend Pods - Node.js]
            end

            subgraph OPS["Platform Services"]
                ARGO[ArgoCD GitOps Controller]
                ESO[External Secrets Operator]
                LBC[AWS Load Balancer Controller]
                MON[Prometheus & Grafana]
            end
        end

        ECR[(Amazon ECR)]
        SM[(AWS Secrets Manager)]
        IAM[IAM Roles & EKS Pod Identity]
    end

    subgraph External["External Services"]
        GH[GitHub Repository & Actions]
        DB[(MongoDB Atlas)]
    end

    U1 --> ALB_DEV & ALB_QA & ALB_PROD
    ALB_DEV --> FE_DEV & BE_DEV
    ALB_QA --> FE_QA & BE_QA
    ALB_PROD --> FE_PROD & BE_PROD

    BE_DEV & BE_QA & BE_PROD --> DB
    ECR -. Pull Immutable Images .-> NS_DEV & NS_QA & NS_PROD
    SM -. Sync Secrets via ESO .-> ESO
    ESO --> NS_DEV & NS_QA & NS_PROD
    IAM -. Least-Privilege Auth .-> EKS
    GH -. OIDC Auth .-> ECR
    ARGO -. Watches Git & Syncs Helm .-> GH
    ARGO --> NS_DEV & NS_QA & NS_PROD
    MON -. Scrapes Metrics .-> EKS
```

---

## End-to-End CI/CD & GitOps Promotion Flow

This platform enforces a strict **Build Once, Deploy Many** lifecycle from a developer's local machine to Production.

```mermaid
flowchart LR
    A[Local Dev] -->|git push| B(development branch)
    B -->|Triggers| C[ci.yml: Lint, Build & Security Scan]
    C -->|OIDC Auth| D[(Push Verified Image to Amazon ECR)]
    D -->|Triggers| E[cd-dev.yml / reusable-gitops-promote.yml]
    E -->|Updates dev values.yaml| F[ArgoCD Auto-Sync: spotify-dev]
    F -->|Verified in Dev| G[Trigger cd-qa.yml]
    G -->|Promotes SAME Image Tag to qa values.yaml| H[ArgoCD Sync: spotify-qa]
    H -->|QA Sign-Off & Testing| I[Trigger cd-prod.yml w/ Approval]
    I -->|Promotes SAME Image Tag to prod values.yaml| J[ArgoCD Sync: spotify-prod]
```

### Stage 1: Local Push & Automated CI (`ci.yml`)
1. A developer pushes code or merges a Pull Request into the `development` branch.
2. GitHub Actions automatically triggers `.github/workflows/ci.yml`:
   * **Code Quality & Validation:** Runs `Frontend Build and Lint` and `Backend Build and Syntax Validation` in parallel.
   * **Matrix Build & Security Scan:** Builds Docker images for both `frontend` and `backend` in a matrix job and scans them for vulnerabilities before publishing.
   * **OIDC Authentication & ECR Push:** Authenticates with AWS using short-lived **OIDC tokens** (no static credentials) and pushes the verified images tagged with the Git commit SHA to **Amazon ECR**.

### Stage 2: Automated Dev Deployment (`cd-dev.yml` → ArgoCD)
1. Immediately after ECR push succeeds, the CI/CD workflow invokes `.github/workflows/reusable-gitops-promote.yml`.
2. The `github-actions[bot]` updates the image tag inside `helm-charts/spotify-app/environments/dev/values.yaml` and commits the change back to Git.
3. **ArgoCD (`spotify-dev`)** continuously monitors the `development` branch, detects the Helm values change, and automatically reconciles the `dev` namespace on EKS—rolling out the updated pods with zero downtime.

### Stage 3: Immutable Promotion to QA (`cd-qa.yml` → ArgoCD)
1. Once the build is validated in `dev`, an engineer triggers the **QA Promotion workflow** (`cd-qa.yml`) passing the exact commit SHA / image tag already tested in `dev`.
2. **No rebuild occurs.** `reusable-gitops-promote.yml` updates `helm-charts/spotify-app/environments/qa/values.yaml` on the `qa` branch with the verified ECR tag.
3. **ArgoCD (`spotify-qa`)** syncs the `qa` namespace, pulling the exact same ECR image and injecting QA-specific secrets from AWS Secrets Manager and QA ingress rules.
4. QA engineers perform integration, regression, and load testing against the isolated QA ALB endpoint.

### Stage 4: Production Release (`cd-prod.yml` → ArgoCD)
1. After QA sign-off, the **Production Deployment workflow** (`cd-prod.yml`) is triggered with GitHub Environment protection/approval gates.
2. The reusable GitOps workflow promotes the exact QA-verified image tag to `helm-charts/spotify-app/environments/prod/values.yaml`.
3. **ArgoCD (`spotify-prod`)** reconciles the `prod` namespace, rolling out the release behind the production AWS ALB.
4. **Instant Rollback:** Because Git is the single source of truth, any production incident can be rolled back in seconds via `git revert` or ArgoCD's revision history.

---

## Infrastructure as Code (Terraform)

Infrastructure is cleanly separated into **bootstrap**, **shared cluster services**, and **per-environment** stacks, orchestrated via reusable GitHub Actions workflows (`terraform-common.yml`, `terraform-apply-common.yml`).

| Layer | Directory | Managed Resources |
| :--- | :--- | :--- |
| **Bootstrap** | `terraform/bootstrap/` | S3 remote state bucket & state locking configuration |
| **Shared** | `terraform/environments/shared/` | VPC, Public/Private Subnets, Amazon EKS Cluster, ECR Repositories, ALB Controller IAM/Pod Identity, External Secrets Operator, Prometheus/Grafana Monitoring |
| **Dev / QA / Prod** | `terraform/environments/{dev,qa,prod}/` | Environment-scoped AWS Secrets Manager secrets, IAM roles, and isolated environment configurations |

### Terraform CI/CD Guardrails
* Dedicated environment workflows (`terraform-shared.yml`, `terraform-dev.yml`, `terraform-qa.yml`, `terraform-prod.yml`) run `terraform fmt`, `validate`, and `plan` on Pull Requests.
* `terraform apply` executes strictly on controlled merges/approvals using OIDC-authenticated IAM roles.

---

## Security & Secrets Management

| Security Layer | Implementation |
| :--- | :--- |
| **CI/CD → AWS Auth** | GitHub Actions **OIDC Federation** (ephemeral STS tokens; zero static IAM keys stored in GitHub) |
| **Workload → AWS Auth** | **EKS Pod Identity** (`pod_identity.tf`) mapping Kubernetes ServiceAccounts to least-privilege IAM roles |
| **Secrets Storage** | **AWS Secrets Manager** with separate secret namespaces per environment (`dev`, `qa`, `prod`) |
| **Secrets Injection** | **External Secrets Operator (ESO)** (`frontend-secret-store.yaml`, `frontend-external-secret.yaml`) + backend AWS SDK secret loader (`src/lib/secrets.js`) |
| **Network Isolation** | EKS worker nodes deployed in **Private Subnets**; public traffic enters exclusively via environment-specific **AWS ALBs** |
| **Container Hardening** | Multi-stage Docker builds, `.dockerignore` hygiene, and automated image scanning in CI before ECR push |

---

## Observability & Monitoring

Cluster and application health are monitored using the **kube-prometheus-stack** (Prometheus + Grafana) provisioned via `terraform/modules/monitoring`:

* **Namespace & Pod Metrics:** Real-time tracking of CPU utilization (from requests & limits), memory consumption, pod restarts, and network I/O across `dev`, `qa`, and `prod`.
* **ArgoCD Health & Drift Detection:** Live sync status, resource topology visualization (ALB → Ingress → Service → Pods), and out-of-sync alerting.

---

## Repository Structure

```text
.
├── .github/workflows/
│   ├── ci.yml                              # Build, lint, container scan & ECR push
│   ├── cd-dev.yml                          # Automated Dev GitOps promotion
│   ├── cd-qa.yml                           # QA immutable artifact promotion
│   ├── cd-prod.yml                         # Production release promotion
│   ├── reusable-gitops-promote.yml         # Reusable Helm values updater
│   ├── terraform-common.yml                # Reusable Terraform plan/validate
│   ├── terraform-apply-common.yml          # Reusable Terraform apply
│   └── terraform-{shared,dev,qa,prod}.yml  # Environment-specific IaC pipelines
│
├── terraform/
│   ├── bootstrap/                          # Remote state backend provisioning
│   ├── environments/
│   │   ├── shared/                         # VPC, EKS, ECR, ESO, ALB, Monitoring
│   │   ├── dev/                            # Dev-specific AWS resources & secrets
│   │   ├── qa/                             # QA-specific AWS resources & secrets
│   │   └── prod/                           # Prod-specific AWS resources & secrets
│   └── modules/
│       ├── vpc/                            # Custom VPC, public/private subnets, NAT
│       ├── eks/                            # EKS cluster, node groups, IAM & Pod Identity
│       ├── alb/                            # AWS Load Balancer Controller IAM & policy
│       ├── ecr/                            # Private container registries
│       ├── secrets-manager/                # AWS Secrets Manager module
│       └── monitoring/                     # Prometheus & Grafana stack
│
├── helm-charts/
│   ├── aws-load-balancer-controller/       # ALB Controller Helm configuration
│   └── spotify-app/                        # Application Helm chart
│       ├── Chart.yaml
│       ├── values.yaml                     # Base chart defaults
│       ├── environments/{dev,qa,prod}/     # Environment-specific overrides & image tags
│       └── templates/                      # Deployments, Services, Ingress, ESO, SA
│
├── argocd/
│   ├── dev-application.yaml                # ArgoCD App -> dev namespace
│   ├── dev-external-secrets-application.yaml
│   ├── qa-application.yaml                 # ArgoCD App -> qa namespace
│   └── prod-application.yaml               # ArgoCD App -> prod namespace
│
├── application/
│   ├── backend/                            # Node.js API + Dockerfile + AWS Secrets loader
│   └── frontend/                           # React/Nginx + Dockerfile + Runtime config entrypoint
│
└── scripts/
    └── install-argocd.sh                   # ArgoCD cluster bootstrap script
```

---

## Operations & Deployment Runbook

### Prerequisites
* AWS CLI v2, Terraform (`>= 1.6`), `kubectl`, and `helm` (`>= 3.x`)
* GitHub Repository configured with AWS OIDC IAM Role ARN in repository secrets/variables

### 1. Bootstrap Remote State & Provision Infrastructure
```bash
# 1. Initialize Terraform remote state backend
cd terraform/bootstrap
terraform init && terraform apply

# 2. Provision shared AWS infrastructure (VPC, EKS, ECR, ALB Controller, ESO, Monitoring)
cd ../environments/shared
terraform init && terraform apply

# 3. Provision environment-specific resources (dev, qa, prod)
cd ../dev && terraform init && terraform apply
```

### 2. Configure Cluster Access & Bootstrap ArgoCD
```bash
# Update local kubeconfig for the EKS cluster
aws eks update-kubeconfig --region us-east-1 --name <eks-cluster-name>

# Install ArgoCD
chmod +x scripts/install-argocd.sh
./scripts/install-argocd.sh

# Register multi-environment GitOps applications
kubectl apply -f argocd/dev-application.yaml
kubectl apply -f argocd/qa-application.yaml
kubectl apply -f argocd/prod-application.yaml
```

### 3. Access Platform Dashboards
```bash
# Port-forward ArgoCD UI (https://localhost:8080)
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Port-forward Grafana UI (http://localhost:3000)
kubectl port-forward svc/monitoring-grafana -n monitoring 3000:80
```

---

## Visual Proof & Live Implementation

> *Add your screenshots to `docs/images/` in the repository to render them directly in GitHub.*

| Pipeline / Platform Component | Preview |
| :--- | :--- |
| **GitHub Actions CI/CD Pipeline** *(Lint → Matrix Build & Scan → ECR Push → GitOps Update)* | ![CI Pipeline](docs/images/ci-pipeline.png) |
| **ArgoCD Multi-Environment Sync** *(`spotify-dev` & `spotify-qa` Healthy & Synced)* | ![ArgoCD Apps](docs/images/argocd-apps.png) |
| **ArgoCD Network Topology** *(AWS ALB → Ingress → Services → Pods)* | ![ArgoCD Network](docs/images/argocd-network.png) |
| **Grafana & Prometheus Observability** *(Namespace Pod CPU & Memory Utilization)* | ![Grafana Dashboard](docs/images/grafana-metrics.png) |
| **Live Deployment via AWS ALB** *(Production-Ready Running Application)* | ![Live App](docs/images/live-app.png) |

---

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
