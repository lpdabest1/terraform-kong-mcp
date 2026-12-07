locals {
  default_config = {
    access            = []
    certificate       = []
    rewrite           = []
    header_filter     = []
    body_filter       = []
    log               = []
    ws_handshake      = []
    ws_client_frame   = []
    ws_upstream_frame = []
    ws_close          = []
  }

  # Caller overrides (non-null) on top of default_config.
  overrides = { for k, v in var.config : k => v if v != null }

  config = merge(local.default_config, local.overrides)
}
