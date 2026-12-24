variable "cluster_name" {
  type    = string
  default = "challenge"
}

variable "kubernetes_version" {
  description = "Max supported by ingress-nginx chart 4.15.x is 1.35"
  type        = string
  default     = "v1.35.8"
}

variable "cpus" {
  type    = number
  default = 4
}

variable "memory" {
  type    = string
  default = "6g"
}

variable "ingress_service_type" {
  description = "NodePort for minikube, LoadBalancer on EKS"
  type        = string
  default     = "NodePort"
}

variable "ingress_nginx_chart_version" {
  description = "Last release before upstream retirement (March 2026)"
  type        = string
  default     = "4.15.1"
}

variable "argocd_chart_version" {
  description = "argo-cd Helm chart version (packages Argo CD v3.6.x)"
  type        = string
  default     = "10.20.12"
}

variable "argocd_host" {
  description = "Hostname for the Argo CD UI; resolves to 127.0.0.1 via nip.io"
  type        = string
  default     = "argocd.127.0.0.1.nip.io"
}

variable "sops_version" {
  description = "SOPS release installed into the Argo CD repo-server"
  type        = string
  default     = "3.13.3"
}

variable "helm_secrets_version" {
  description = "helm-secrets release installed into the Argo CD repo-server"
  type        = string
  default     = "4.7.11"
}

variable "argocd_local_port" {
  description = "Local port of the ingress port-forward; part of the public URL in dev"
  type        = number
  default     = 8080
}

variable "argocd_admin_email" {
  description = "Email of the GitHub account that becomes Argo CD admin through SSO. Not in git; terraform.tfvars is ignored"
  type        = string
  default     = ""
}

variable "argocd_sso_enabled" {
  description = "Enable GitHub SSO through Dex and disable the local admin. Needs the argocd-dex-github Secret (see README) and argocd_admin_email."
  type        = bool
  default     = false
}
