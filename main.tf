terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_network" "vpc" {
  name = "php-vpc"
}

resource "google_compute_firewall" "allow-http" {
  name    = "allow-http"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]

  target_tags = ["web"]
}

resource "google_compute_instance" "php_server" {
  name         = "php-web"
  machine_type = "e2-micro"
  zone         = var.zone

  tags = ["web"]

  boot_disk {
    initialize_params {
      image = "debian-12-bookworm-v20240110"
    }
  }

  network_interface {
    network = google_compute_network.vpc.name

    access_config {} # allocate a public IP
  }

  metadata = {
    startup-script = file("startup-script.sh")
  }
}

output "website_ip" {
  value = google_compute_instance.php_server.network_interface[0].access_config[0].nat_ip
}

