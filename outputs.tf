output "service_id" {
  value = konnect_gateway_service.this.id
}

output "route_ids" {
  value = { for k, r in konnect_gateway_route.this : k => r.id }
}

output "route_paths" {
  value = { for k, r in local.routes : k => r.paths }
}

output "resource_url" {
  value = local.resource_url
}
