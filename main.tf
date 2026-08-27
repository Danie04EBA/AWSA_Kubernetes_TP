resource "kubernetes_namespace" "app" {
  metadata { name = "tf" }
}

resource "kubernetes_deployment" "web" {
  metadata {
    name      = "web"
    namespace = kubernetes_namespace.app.metadata[0].name
  }
  spec {
    replicas = 2
    selector { match_labels = { app = "web" } }
    template {
      metadata { labels = { app = "web" } }
      spec {
        volume {
          name = "cache"
          empty_dir {}
        }
        volume {
          name = "pid"
          empty_dir {}
        }
        container {
          name  = "web"
          image = "nginxdemos/hello:plain-text"
          port { container_port = 80 }
          resources {
            requests = { cpu = "50m", memory = "64Mi" }
            limits   = { cpu = "150m", memory = "128Mi" }
          }
          security_context {
            run_as_non_root        = true
            run_as_user            = 101
            privileged             = false
            allow_privilege_escalation = false
          }
          volume_mount {
            name       = "cache"
            mount_path = "/var/cache/nginx"
          }
          volume_mount {
            name       = "pid"
            mount_path = "/var/run"
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "web" {
  metadata {
    name      = "web"
    namespace = kubernetes_namespace.app.metadata[0].name
  }
  spec {
    selector = { app = "web" }
    type     = "NodePort"
    port {
      port        = 80
      target_port = 80
    }
  }
}
