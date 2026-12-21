output "kubeconfig_context" {
  description = "kubectl context created by minikube for this cluster"
  value       = minikube_cluster.this.cluster_name
}

output "ingress_port_forward_command" {
  description = "Expose ingress-nginx on localhost:8080"
  value       = "kubectl -n ingress-nginx port-forward svc/ingress-nginx-controller 8080:80"
}

output "argocd_url" {
  description = "Argo CD UI (needs the port-forward above)"
  value       = "http://${var.argocd_host}:8080"
}
