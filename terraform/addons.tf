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

  values = concat(
    [templatefile("${path.module}/argocd-values.yaml.tftpl", {
      argocd_host          = var.argocd_host
      sops_version         = var.sops_version
      helm_secrets_version = var.helm_secrets_version
      argocd_url           = local.argocd_url
    })],
    var.argocd_sso_enabled ? [templatefile("${path.module}/argocd-sso-values.yaml.tftpl", {
      rbac_policy = local.argocd_rbac_policy
    })] : []
  )
  lifecycle {
    precondition {
      condition     = !var.argocd_sso_enabled || var.argocd_admin_email != ""
      error_message = "argocd_sso_enabled needs argocd_admin_email. Without it nobody could log in once the local admin is disabled."
    }
  }
  depends_on = [helm_release.ingress_nginx]
}

locals {
  argocd_url         = "http://${var.argocd_host}:${var.argocd_local_port}"
  argocd_rbac_policy = var.argocd_admin_email == "" ? "# no SSO admin configured\n" : "g, ${var.argocd_admin_email}, role:admin\n"
}
