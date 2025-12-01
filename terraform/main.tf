terraform {
  required_version = ">= 1.5.0"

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

# VPC network
resource "google_compute_network" "main" {
  name                    = "${var.project_id}-vpc"
  auto_create_subnetworks = false
}

# Subnet (for Pod/Services including secondary range)
resource "google_compute_subnetwork" "main" {
  name          = "${var.project_id}-subnet"
  ip_cidr_range = "10.10.0.0/16"
  region        = var.region
  network       = google_compute_network.main.id

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.20.0.0/16"
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

# GKE cluster
resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.zone

  network    = google_compute_network.main.self_link
  subnetwork = google_compute_subnetwork.main.self_link

  remove_default_node_pool = true           # not using default nodepool
  initial_node_count       = 1

  release_channel {
    channel = "REGULAR"
  }

  networking_mode = "VPC_NATIVE"

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }
}

# Nodepool 
resource "google_container_node_pool" "primary_nodes" {
  name       = "${var.cluster_name}-np"
  location   = google_container_cluster.primary.location
  cluster    = google_container_cluster.primary.name

  node_count = 1

  node_config {  
    machine_type = "e2-medium"  
    disk_type    = "pd-standard"  
    disk_size_gb = 30

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]

    labels = {
      env = "lab"
    }

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }

  # autoscaling {
  #   min_node_count = 1
  #   max_node_count = 3
  # }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}