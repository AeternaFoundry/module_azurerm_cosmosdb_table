variable "cosmosdb_tables" {
  description = <<EOT
Map of cosmosdb_tables, attributes below
Required:
    - account_name
    - name
    - resource_group_name
Optional:
    - throughput
    - autoscale_settings (block):
        - max_throughput (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    account_name        = string
    name                = string
    resource_group_name = string
    throughput          = optional(number)
    autoscale_settings = optional(object({
      max_throughput = optional(number)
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
      for k, v in var.cosmosdb_tables : (
        length(v.name) >= 1 && length(v.name) <= 255
      )
    ])
    error_message = "must be between 1 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_tables : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_tables : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_tables : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_tables : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_tables : (
        can(regex("^[-a-z0-9]{3,50}$", v.account_name))
      )
    ])
    error_message = "[from validate.CosmosAccountName: must match ^[-a-z0-9]{3,50}$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_tables : (
        v.throughput == null || ((v.throughput >= 400) && ((v.throughput % 100) == 0))
      )
    ])
    error_message = "all of: must be at least 400; must be divisible by 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_tables : (
        v.autoscale_settings == null || (v.autoscale_settings.max_throughput == null || ((v.autoscale_settings.max_throughput >= 1000) && ((v.autoscale_settings.max_throughput % 1000) == 0)))
      )
    ])
    error_message = "all of: must be at least 1000; must be divisible by 1000"
  }
}

