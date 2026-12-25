resource "azurerm_container_app_environment" "main" {
  name                           = "cae-${var.project_name}-${var.environment}"
  location                       = var.location
  resource_group_name            = var.resource_group_name
  infrastructure_subnet_id       = var.subnet_id
  internal_load_balancer_enabled = false
  tags                           = var.tags
}

resource "azurerm_container_app" "web" {
  name                         = "ca-${var.project_name}-web-${var.environment}"
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = var.resource_group_name
  revision_mode                = "Single"
  tags                         = var.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [var.user_assigned_identity_id]
  }

  ingress {
    external_enabled = true
    target_port      = var.target_port
    transport        = "auto"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas = var.min_replicas
    max_replicas = var.max_replicas

    container {
      name   = "web"
      image  = var.container_image
      cpu    = 0.25
      memory = "0.5Gi"

      env {
        name  = "PORT"
        value = tostring(var.target_port)
      }

      liveness_probe {
        transport               = "HTTP"
        path                    = "/healthz"
        port                    = var.target_port
        interval_seconds        = 10
        initial_delay           = 10
        timeout                 = 5
        failure_count_threshold = 3
        }

      readiness_probe {
        transport               = "HTTP"
        path                    = "/healthz"
        port                    = var.target_port
        interval_seconds        = 10
        initial_delay           = 5
        timeout                 = 5
        failure_count_threshold = 3
        success_count_threshold = 1
      }
    }
  }
}