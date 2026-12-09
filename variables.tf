variable "palo_alto_local_rulestack_rules" {
  description = <<EOT
Map of palo_alto_local_rulestack_rules, attributes below
Required:
    - action
    - applications
    - name
    - priority
    - rulestack_id
    - destination (block):
        - cidrs (optional)
        - countries (optional)
        - feeds (optional)
        - local_rulestack_fqdn_list_ids (optional)
        - local_rulestack_prefix_list_ids (optional)
    - source (block):
        - cidrs (optional)
        - countries (optional)
        - feeds (optional)
        - local_rulestack_prefix_list_ids (optional)
Optional:
    - audit_comment
    - decryption_rule_type
    - description
    - enabled
    - inspection_certificate_id
    - logging_enabled
    - negate_destination
    - negate_source
    - protocol
    - protocol_ports
    - tags
    - category (block):
        - custom_urls (required)
        - feeds (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    action                    = string
    applications              = list(string)
    name                      = string
    priority                  = number
    rulestack_id              = string
    audit_comment             = optional(string)
    decryption_rule_type      = optional(string)
    description               = optional(string)
    enabled                   = optional(bool)
    inspection_certificate_id = optional(string)
    logging_enabled           = optional(bool)
    negate_destination        = optional(bool)
    negate_source             = optional(bool)
    protocol                  = optional(string)
    protocol_ports            = optional(list(string))
    tags                      = optional(map(string))
    destination = object({
      cidrs                           = optional(list(string))
      countries                       = optional(list(string))
      feeds                           = optional(list(string))
      local_rulestack_fqdn_list_ids   = optional(list(string))
      local_rulestack_prefix_list_ids = optional(list(string))
    })
    source = object({
      cidrs                           = optional(list(string))
      countries                       = optional(list(string))
      feeds                           = optional(list(string))
      local_rulestack_prefix_list_ids = optional(list(string))
    })
    category = optional(object({
      custom_urls = list(string)
      feeds       = optional(list(string))
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        can(regex("^[a-zA-Z0-9-]{1,128}$", v.name))
      )
    ])
    error_message = "[from paloAltoNameValidation: must match ^[a-zA-Z0-9-]{1,128}$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        v.priority >= 1 && v.priority <= 1000000
      )
    ])
    error_message = "must be between 1 and 1000000"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        contains(["Allow", "DenyResetBoth", "DenyResetServer", "DenySilent"], v.action)
      )
    ])
    error_message = "must be one of: Allow, DenyResetBoth, DenyResetServer, DenySilent"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        alltrue([for x in v.applications : length(x) > 0])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        v.category == null || (v.category.feeds == null || (alltrue([for x in v.category.feeds : length(x) > 0])))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        v.decryption_rule_type == null || (contains(["None", "SSLInboundInspection", "SSLOutboundInspection"], v.decryption_rule_type))
      )
    ])
    error_message = "must be one of: None, SSLInboundInspection, SSLOutboundInspection"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        v.destination.feeds == null || (alltrue([for x in v.destination.feeds : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        v.source.feeds == null || (alltrue([for x in v.source.feeds : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.palo_alto_local_rulestack_rules : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 25 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

