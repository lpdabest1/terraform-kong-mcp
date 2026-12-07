locals {
  # TODO: confirm defaults with the platform team. Default: 60 requests per 60 seconds.
  default_config = {
    limit               = [60]
    window_size         = [60]
    window_type         = "sliding"
    identifier          = "consumer"
    strategy            = "local"
    sync_rate           = null
    hide_client_headers = null
    error_code          = null
    error_message       = null
  }

  # Caller overrides (non-null) on top of default_config.
  overrides = { for k, v in var.config : k => v if v != null }

  config = merge(local.default_config, local.overrides)
}
