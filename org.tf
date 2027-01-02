data "github_organization" "org" {
  name = var.organization
}

# Read the organization's live settings via REST when settings is managed.
# data.github_organization omits billing_email, profile fields, and the
# has_*_projects flags, whereas GET /orgs/{org} returns all of them.
data "github_rest_api" "org_settings" {
  count    = var.settings == null ? 0 : 1
  endpoint = "orgs/${var.organization}"
}

locals {
  live_org_settings = jsondecode(var.settings == null ? "{}" : data.github_rest_api.org_settings[0].body)
  effective_billing_email = var.settings == null ? null : (
    var.settings.billing_email != null ? var.settings.billing_email : try(local.live_org_settings.billing_email, null)
  )
}

resource "github_organization_settings" "org" {
  count            = var.settings == null ? 0 : 1
  billing_email    = local.effective_billing_email != null ? local.effective_billing_email : ""
  company          = var.settings.company != null ? var.settings.company : try(local.live_org_settings.company, null)
  blog             = var.settings.blog != null ? var.settings.blog : try(local.live_org_settings.blog, null)
  email            = var.settings.email != null ? var.settings.email : try(local.live_org_settings.email, null)
  twitter_username = var.settings.twitter_username != null ? var.settings.twitter_username : try(local.live_org_settings.twitter_username, null)
  location         = var.settings.location != null ? var.settings.location : try(local.live_org_settings.location, null)
  name             = var.settings.name != null ? var.settings.name : try(local.live_org_settings.name, null)
  description      = var.settings.description != null ? var.settings.description : try(local.live_org_settings.description, null)

  has_organization_projects = coalesce(var.settings.has_organization_projects, try(local.live_org_settings.has_organization_projects, null), true)
  has_repository_projects   = coalesce(var.settings.has_repository_projects, try(local.live_org_settings.has_repository_projects, null), true)

  default_repository_permission            = coalesce(var.settings.default_repository_permission, try(local.live_org_settings.default_repository_permission, null), "read")
  members_can_create_internal_repositories = coalesce(var.settings.members_can_create_internal_repositories, try(local.live_org_settings.members_can_create_internal_repositories, null), false)
  members_can_create_pages                 = coalesce(var.settings.members_can_create_pages, try(local.live_org_settings.members_can_create_pages, null), true)
  members_can_create_private_pages         = coalesce(var.settings.members_can_create_private_pages, try(local.live_org_settings.members_can_create_private_pages, null), true)
  members_can_create_private_repositories  = coalesce(var.settings.members_can_create_private_repositories, try(local.live_org_settings.members_can_create_private_repositories, null), true)
  members_can_create_public_pages          = coalesce(var.settings.members_can_create_public_pages, try(local.live_org_settings.members_can_create_public_pages, null), true)
  members_can_create_public_repositories   = coalesce(var.settings.members_can_create_public_repositories, try(local.live_org_settings.members_can_create_public_repositories, null), true)
  members_can_create_repositories          = coalesce(var.settings.members_can_create_repositories, try(local.live_org_settings.members_can_create_repositories, null), true)
  members_can_fork_private_repositories    = coalesce(var.settings.members_can_fork_private_repositories, try(local.live_org_settings.members_can_fork_private_repositories, null), false)
  web_commit_signoff_required              = coalesce(var.settings.web_commit_signoff_required, try(local.live_org_settings.web_commit_signoff_required, null), false)

  advanced_security_enabled_for_new_repositories               = coalesce(var.settings.advanced_security_enabled_for_new_repositories, try(local.live_org_settings.advanced_security_enabled_for_new_repositories, null), false)
  dependabot_alerts_enabled_for_new_repositories               = coalesce(var.settings.dependabot_alerts_enabled_for_new_repositories, try(local.live_org_settings.dependabot_alerts_enabled_for_new_repositories, null), false)
  dependabot_security_updates_enabled_for_new_repositories     = coalesce(var.settings.dependabot_security_updates_enabled_for_new_repositories, try(local.live_org_settings.dependabot_security_updates_enabled_for_new_repositories, null), false)
  dependency_graph_enabled_for_new_repositories                = coalesce(var.settings.dependency_graph_enabled_for_new_repositories, try(local.live_org_settings.dependency_graph_enabled_for_new_repositories, null), false)
  secret_scanning_enabled_for_new_repositories                 = coalesce(var.settings.secret_scanning_enabled_for_new_repositories, try(local.live_org_settings.secret_scanning_enabled_for_new_repositories, null), false)
  secret_scanning_push_protection_enabled_for_new_repositories = coalesce(var.settings.secret_scanning_push_protection_enabled_for_new_repositories, try(local.live_org_settings.secret_scanning_push_protection_enabled_for_new_repositories, null), false)

  lifecycle {
    precondition {
      condition     = local.effective_billing_email != null && local.effective_billing_email != ""
      error_message = "settings.billing_email could not be read from GET /orgs/${var.organization}; set settings.billing_email explicitly or verify the provider token has organization admin access."
    }
  }
}
