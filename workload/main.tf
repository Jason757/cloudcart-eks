provider "aws" {
  region = var.aws_region
}

data "aws_eks_cluster" "cloudcart" {
  name = var.cluster_name
}

data "aws_eks_cluster_auth" "cloudcart" {
  name = var.cluster_name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.cloudcart.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cloudcart.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.cloudcart.token
}

resource "kubernetes_manifest" "namespace" {
  manifest = {
    apiVersion = "v1"
    kind       = "Namespace"
    metadata = {
      name = "cloudcart"
    }
  }
}

resource "kubernetes_manifest" "deployment" {
  manifest = {
    apiVersion = "apps/v1"
    kind       = "Deployment"
    metadata = {
      name      = "cloudcart-web"
      namespace = "cloudcart"
    }
    spec = {
      replicas = 1
      selector = {
        matchLabels = { app = "cloudcart-web" }
      }
      template = {
        metadata = {
          labels = { app = "cloudcart-web" }
        }
        spec = {
          containers = [{
            name  = "cloudcart-web"
            image = var.image_uri
            ports = [{
              containerPort = 80
              protocol      = "TCP"
            }]
            resources = {
              requests = { cpu = "100m", memory = "128Mi" }
              limits   = { cpu = "250m", memory = "256Mi" }
            }
          }]
        }
      }
    }
  }

  wait {
    rollout = true
  }

  depends_on = [kubernetes_manifest.namespace]
}

resource "kubernetes_manifest" "service" {
  manifest = {
    apiVersion = "v1"
    kind       = "Service"
    metadata = {
      name      = "cloudcart-web"
      namespace = "cloudcart"
      annotations = {
        "service.beta.kubernetes.io/aws-load-balancer-scheme" = "internet-facing"
      }
    }
    spec = {
      selector = { app = "cloudcart-web" }
      ports = [{
        name       = "http"
        port       = 80
        targetPort = 80
        protocol   = "TCP"
      }]
      type              = "LoadBalancer"
      loadBalancerClass = "eks.amazonaws.com/nlb"
    }
  }

  depends_on = [kubernetes_manifest.deployment]
}