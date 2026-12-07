terraform {
  required_version = ">= 1.9.0" # validations reference locals

  required_providers {
    konnect = {
      source  = "kong/konnect"
      version = "~> 3.31.0"
    }
  }
}
