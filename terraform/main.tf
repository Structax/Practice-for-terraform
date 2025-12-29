terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = ">= 3.0.2"
    }
  }
}

provider "docker" {}

# ネットワーク定義（ReactとGoを繋ぐ橋）
resource "docker_network" "localnet" {
  name = "localnet"
}

# React イメージとコンテナ
resource "docker_image" "react" {
  name         = "my-react-app"
  build {
    context    = "${path.module}/../frontend"
    dockerfile = "Dockerfile"
  }
}

resource "docker_container" "react" {
  name  = "react"
  image = docker_image.react.image_id
  ports {
    internal = 80
    external = 3000
  }
  networks_advanced {
    name = docker_network.localnet.name
  }
}

# Go API イメージとコンテナ
resource "docker_image" "api" {
  name         = "my-go-api"
  build {
    context    = "${path.module}/../api"
    dockerfile = "Dockerfile"
  }
}

resource "docker_container" "api" {
  name  = "go-api"
  image = docker_image.api.image_id
  ports {
    internal = 8080
    external = 8080
  }
  env = [
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${var.db_password}",
    "DB_NAME=${var.db_name}",
    "DB_HOST=postgres",
    "DB_PORT=${tostring(5432)}"
  ]
  networks_advanced {
    name = docker_network.localnet.name
  }
}


# ───────────────────────────────
# PostgreSQL用のDocker volume（永続化）
# ───────────────────────────────
resource "docker_volume" "pgdata" {
  name = "pgdata"
}

# ───────────────────────────────
# PostgreSQLコンテナの定義
# ───────────────────────────────
resource "docker_container" "postgres" {
  name  = "postgres"
  image = "postgres:15"

  env = [
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=${var.db_name}"
  ]

  ports {
    internal = 5432
    external = 5432
  }

  # named volume
  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  # bind mount (init.sql)
  volumes {
    host_path = abspath("${path.module}/../sql/init.sql")
    container_path = "/docker-entrypoint-initdb.d/init.sql"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.localnet.name
  }
}
