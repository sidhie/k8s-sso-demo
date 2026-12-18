resource "minikube_cluster" "this" {
  cluster_name       = var.cluster_name
  driver             = "docker"
  kubernetes_version = var.kubernetes_version
  cpus               = var.cpus
  memory             = var.memory

  addons = [
    "default-storageclass",
    "storage-provisioner",
  ]
}

provider "helm" {
  kubernetes {
    host                   = minikube_cluster.this.host
    client_certificate     = minikube_cluster.this.client_certificate
    client_key             = minikube_cluster.this.client_key
    cluster_ca_certificate = minikube_cluster.this.cluster_ca_certificate
  }
}
