resource "helm_release" "ingress_nginx" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = var.ingress_nginx_chart_version
  namespace        = "ingress-nginx"
  create_namespace = true
  wait             = true
  timeout          = 600

  values = [yamlencode({
    controller = {
      service = {
        type = var.ingress_service_type
      }
      config = {
        # Needed later for oauth2-proxy login redirects with large cookies
        "proxy-buffer-size" = "16k"
      }
    }
  })]

  depends_on = [minikube_cluster.this]
}

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  namespace        = "argocd"
  create_namespace = true
  wait             = true
  timeout          = 600

  values = [templatefile("${path.module}/argocd-values.yaml.tftpl", {
    argocd_host          = var.argocd_host
    sops_version         = var.sops_version
    helm_secrets_version = var.helm_secrets_version
  })]

  depends_on = [helm_release.ingress_nginx]
}
