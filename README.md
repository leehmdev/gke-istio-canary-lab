## 🚀 GKE Istio Canary Deployment Lab

End-to-end lab environment demonstrating **GKE + Istio + Canary Deployment** strategies.  
This project provisions a minimal-cost GKE Standard cluster using **Terraform**, installs required client-side tooling via **Ansible**, and deploys two versions of a sample application to simulate **progressive traffic shifting** (100/0 → 90/10 → 50/50 → 0/100).

---

## 🧱 Architecture Overview

```
Local (WSL/Windows)
   ├─ Terraform → Provisions GKE cluster + networking
   ├─ Ansible   → Installs kubectl, Helm, istioctl
   └─ kubectl   → Deploys sample app, Istio configs
GCP
   ├─ VPC / Subnet / Secondary ranges
   ├─ GKE Standard Cluster (e2-medium, 1 node)
   ├─ Istio Ingress Gateway (LoadBalancer)
   └─ Workloads (v1 / v2)
```

---

## 🎯 Lab Objectives

- Provision a minimal GKE Standard cluster via **Terraform**
- Install essential Kubernetes tools via **Ansible**
- Deploy sample API **v1** and **v2**
- Install and configure **Istio Gateway, VirtualService, DestinationRule**
- Demonstrate progressive canary rollout:
  - 100% v1  
  - 90/10 split  
  - 50/50 split  
  - 0/100 rollout to v2
- Validate routing with controlled curl traffic tests

---

## 📁 Repository Structure

```
gke-istio-canary-lab/
├─ terraform/                # GKE cluster provisioning
├─ ansible/                  # Local environment bootstrap
│   ├─ inventory/
│   └─ playbook.yml
└─ k8s/
    ├─ istio/                # Namespace + Istio components
    └─ apps/
        └─ canary-demo/      # Sample API deployments + Istio configs
```

---

## 🚀 1. Deploy GKE via Terraform

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

Get credentials:

```bash
gcloud container clusters get-credentials gke-istio-canary --zone asia-northeast1-b
```

---

## 🚀 2. Install Required Tools via Ansible

```bash
cd ansible
ansible-playbook -i inventory/hosts.ini playbook.yml -K
```

This installs:

- kubectl  
- Helm  
- istioctl  
- Base CLI tools  

---

## 🚀 3. Install Istio

```bash
cd k8s/istio
kubectl create ns istio-system
kubectl apply -f istio-operator.yaml
kubectl apply -f istio-gateway.yaml
```

Enable auto sidecar injection:

```bash
kubectl label ns canary-demo istio-injection=enabled
```

---

## 🚀 4. Deploy Sample API (v1 & v2)

```bash
cd k8s/apps/canary-demo
kubectl apply -f sample-api-deployments.yaml
kubectl apply -f sample-api-service.yaml
```

---

## 🚀 5. Apply Istio Canary Configurations

```bash
kubectl apply -f sample-api-istio.yaml       # Base (100/0)
kubectl apply -f sample-api-vs-90-10.yaml   # 90/10 split
kubectl apply -f sample-api-vs-50-50.yaml   # 50/50 split
kubectl apply -f sample-api-vs-0-100.yaml   # 0/100 rollout
```

---

## 🧪 6. Validate Traffic Split

```bash
for i in {1..50}; do curl -s http://<INGRESS_IP>/ ; echo ; done
```

Typical results:

- **90/10 split** → ~45 responses v1, ~5 responses v2  
- **50/50 split** → ~25 v1 / ~25 v2  
- **0/100 split** → all v2  

---

## 🧹 Cleanup

```bash
cd terraform
terraform destroy
```

If deletion protection blocks removal:

```hcl
deletion_protection = false
```

Then re-run destroy.

---

## 📌 Notes

- Cluster uses cost-minimal config (**e2-medium 1 node**)  
- No HTTPS or domain configured (kept simple for demo)  
- `.terraform/`, TF state files, and logs should be excluded using `.gitignore`

---

## ✨ Author

**Hyunmyung (Matthew) Lee**  
Senior Cloud Infrastructure Engineer
GCP Infrastructure Support (GKE / Compute / Networking)

GitHub: https://github.com/leehmdev  
Portfolio: https://doabada.com

---

## 📄 License

This project is intended for educational and portfolio use.



