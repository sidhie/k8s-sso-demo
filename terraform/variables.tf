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
