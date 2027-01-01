variable "admins" {
  description = "Logins of the organization's admins. Authoritative: removing a login removes that person from the organization."
  type        = list(string)
  default     = []
}

variable "members" {
  description = "Logins of the organization's members. Authoritative: removing a login removes that person from the organization."
  type        = list(string)
  default     = []
}

variable "organization" {
  description = "GitHub Organization Name"
  type        = string
}

variable "repositories" {
  description = "Repositories to create or manage, keyed by name. A repository's teams must be keys of teams."
  type = map(object({
    description          = optional(string)
    default_branch       = optional(string) # unmanaged when unset; the branch must already exist
    homepage_url         = optional(string)
    visibility           = optional(string)
    has_issues           = optional(bool)
    has_projects         = optional(bool)
    has_wiki             = optional(bool)
    gitignore_template   = optional(string)
    license_template     = optional(string)
    vulnerability_alerts = optional(bool)

    allow_auto_merge            = optional(bool)
    allow_merge_commit          = optional(bool)
    allow_rebase_merge          = optional(bool)
    allow_squash_merge          = optional(bool)
    delete_branch_on_merge      = optional(bool)
    squash_merge_commit_title   = optional(string) # defaults to PR_TITLE (GitHub's own default is COMMIT_OR_PR_TITLE)
    squash_merge_commit_message = optional(string) # defaults to PR_BODY (GitHub's own default is COMMIT_MESSAGES)
    pages                       = optional(bool)
    pages_cname                 = optional(string)
    pages_https_enforced        = optional(bool) # unmanaged when unset; requires pages_cname
    pages_path                  = optional(string)
    topics                      = optional(list(string))
    teams                       = optional(map(string)) # team name -> permission (pull, push, maintain, admin)
    collaborators               = optional(map(string)) # username -> permission (pull, triage, push, maintain, admin)

    archived           = optional(bool) # GitHub cannot unarchive via the API; this is one-way
    archive_on_destroy = optional(bool) # defaults to true: removing a repo from the map archives it
  }))
  default = {}

  validation {
    condition     = alltrue([for repo in values(var.repositories) : repo.pages_https_enforced == null || repo.pages_cname != null])
    error_message = "pages_https_enforced requires pages_cname: GitHub always serves <org>.github.io over HTTPS."
  }
}

variable "settings" {
  description = "Organization settings. null (the default) leaves them alone. When set, any field left out keeps the organization's current live value on GitHub (and Terraform will not correct drift on omitted fields)."
  type = object({
    billing_email    = optional(string)
    blog             = optional(string)
    company          = optional(string)
    description      = optional(string)
    email            = optional(string)
    location         = optional(string)
    name             = optional(string)
    twitter_username = optional(string)

    has_organization_projects = optional(bool)
    has_repository_projects   = optional(bool)

    default_repository_permission            = optional(string)
    members_can_create_internal_repositories = optional(bool)
    members_can_create_pages                 = optional(bool)
    members_can_create_private_pages         = optional(bool)
    members_can_create_private_repositories  = optional(bool)
    members_can_create_public_pages          = optional(bool)
    members_can_create_public_repositories   = optional(bool)
    members_can_create_repositories          = optional(bool)
    members_can_fork_private_repositories    = optional(bool)
    web_commit_signoff_required              = optional(bool)

    advanced_security_enabled_for_new_repositories               = optional(bool)
    dependabot_alerts_enabled_for_new_repositories               = optional(bool)
    dependabot_security_updates_enabled_for_new_repositories     = optional(bool)
    dependency_graph_enabled_for_new_repositories                = optional(bool)
    secret_scanning_enabled_for_new_repositories                 = optional(bool)
    secret_scanning_push_protection_enabled_for_new_repositories = optional(bool)

  })
  default = null
}

variable "teams" {
  description = "Teams to create, keyed by name. Each team's maintainers and members lists are authoritative."
  type = map(object({
    description    = optional(string)
    privacy        = optional(string)
    parent_team_id = optional(string)

    maintainers = optional(list(string))
    members     = optional(list(string))
  }))
  default = {}
}
