mock_provider "github" {
  mock_data "github_organization" {
    defaults = {
      id           = "12345"
      node_id      = "O_test"
      login        = "example-org"
      orgname      = "example-org"
      name         = "Example Org"
      description  = "Live description"
      plan         = "free"
      repositories = []
      members      = []
      users        = []
    }
  }

  mock_data "github_organization_teams" {
    defaults = {
      teams = []
    }
  }
}

override_data {
  target = data.github_rest_api.outside_collaborators
  values = {
    body = "[]"
  }
}

run "settings_null_leaves_org_settings_unmanaged" {
  command = plan

  variables {
    organization = "example-org"
  }

  assert {
    condition     = length(data.github_rest_api.org_settings) == 0
    error_message = "Expected no REST call for org settings when settings is null."
  }

  assert {
    condition     = length(github_organization_settings.org) == 0
    error_message = "Expected no github_organization_settings resource when settings is null."
  }
}

run "settings_preserves_live_values_for_omitted_fields" {
  command = plan

  override_data {
    target = data.github_rest_api.org_settings[0]
    values = {
      body = jsonencode({
        billing_email                                                = "billing@example.com"
        company                                                      = "Example LLC"
        blog                                                         = "https://example.com"
        email                                                        = null
        twitter_username                                             = "exampleorg"
        location                                                     = "Boston, MA"
        name                                                         = "Old Name"
        description                                                  = "Live description"
        has_organization_projects                                    = false
        has_repository_projects                                      = false
        default_repository_permission                                = "none"
        members_can_create_internal_repositories                     = true
        members_can_create_pages                                     = false
        members_can_create_private_pages                             = false
        members_can_create_private_repositories                      = false
        members_can_create_public_pages                              = false
        members_can_create_public_repositories                       = false
        members_can_create_repositories                              = false
        members_can_fork_private_repositories                        = true
        web_commit_signoff_required                                  = true
        advanced_security_enabled_for_new_repositories               = true
        dependabot_alerts_enabled_for_new_repositories               = true
        dependabot_security_updates_enabled_for_new_repositories     = true
        dependency_graph_enabled_for_new_repositories                = true
        secret_scanning_enabled_for_new_repositories                 = true
        secret_scanning_push_protection_enabled_for_new_repositories = true
      })
    }
  }

  variables {
    organization = "example-org"
    settings = {
      name = "New Name"
    }
  }

  assert {
    condition     = github_organization_settings.org[0].billing_email == "billing@example.com"
    error_message = "Expected billing_email to fall back to live value."
  }

  assert {
    condition     = github_organization_settings.org[0].name == "New Name"
    error_message = "Expected explicitly set name to override live value."
  }

  assert {
    condition     = github_organization_settings.org[0].company == "Example LLC"
    error_message = "Expected company to keep live value."
  }

  assert {
    condition     = github_organization_settings.org[0].blog == "https://example.com"
    error_message = "Expected blog to keep live value."
  }

  assert {
    condition     = github_organization_settings.org[0].email == null
    error_message = "Expected null live email to stay null."
  }

  assert {
    condition     = github_organization_settings.org[0].twitter_username == "exampleorg"
    error_message = "Expected twitter_username to keep live value."
  }

  assert {
    condition     = github_organization_settings.org[0].location == "Boston, MA"
    error_message = "Expected location to keep live value."
  }

  assert {
    condition     = github_organization_settings.org[0].description == "Live description"
    error_message = "Expected description to keep live value."
  }

  assert {
    condition     = github_organization_settings.org[0].has_organization_projects == false
    error_message = "Expected has_organization_projects to keep live false value."
  }

  assert {
    condition     = github_organization_settings.org[0].has_repository_projects == false
    error_message = "Expected has_repository_projects to keep live false value."
  }

  assert {
    condition     = github_organization_settings.org[0].default_repository_permission == "none"
    error_message = "Expected default_repository_permission to keep live value."
  }

  assert {
    condition     = github_organization_settings.org[0].members_can_create_public_repositories == false
    error_message = "Expected members_can_create_public_repositories to keep live false value."
  }

  assert {
    condition     = github_organization_settings.org[0].members_can_create_repositories == false
    error_message = "Expected members_can_create_repositories to keep live false value."
  }

  assert {
    condition     = github_organization_settings.org[0].members_can_create_internal_repositories == true
    error_message = "Expected members_can_create_internal_repositories to keep live true value."
  }

  assert {
    condition     = github_organization_settings.org[0].members_can_fork_private_repositories == true
    error_message = "Expected members_can_fork_private_repositories to keep live true value."
  }

  assert {
    condition     = github_organization_settings.org[0].web_commit_signoff_required == true
    error_message = "Expected web_commit_signoff_required to keep live true value."
  }

  assert {
    condition     = github_organization_settings.org[0].dependabot_alerts_enabled_for_new_repositories == true
    error_message = "Expected dependabot_alerts_enabled_for_new_repositories to keep live true value."
  }

  assert {
    condition     = github_organization_settings.org[0].secret_scanning_enabled_for_new_repositories == true
    error_message = "Expected secret_scanning_enabled_for_new_repositories to keep live true value."
  }

  assert {
    condition     = github_organization_settings.org[0].secret_scanning_push_protection_enabled_for_new_repositories == true
    error_message = "Expected secret_scanning_push_protection_enabled_for_new_repositories to keep live true value."
  }
}

run "settings_explicit_overrides_win_including_false_and_empty_string" {
  command = plan

  override_data {
    target = data.github_rest_api.org_settings[0]
    values = {
      body = jsonencode({
        billing_email                                  = "old@example.com"
        company                                        = "Old Co"
        has_organization_projects                      = true
        default_repository_permission                  = "read"
        dependabot_alerts_enabled_for_new_repositories = true
      })
    }
  }

  variables {
    organization = "example-org"
    settings = {
      billing_email                                  = "new@example.com"
      company                                        = ""
      has_organization_projects                      = false
      default_repository_permission                  = "none"
      dependabot_alerts_enabled_for_new_repositories = false
    }
  }

  assert {
    condition     = github_organization_settings.org[0].billing_email == "new@example.com"
    error_message = "Expected explicit billing_email to override live value."
  }

  assert {
    condition     = github_organization_settings.org[0].company == ""
    error_message = "Expected explicit empty string company to override live value."
  }

  assert {
    condition     = github_organization_settings.org[0].has_organization_projects == false
    error_message = "Expected explicit false has_organization_projects to override live true."
  }

  assert {
    condition     = github_organization_settings.org[0].default_repository_permission == "none"
    error_message = "Expected explicit default_repository_permission to override live value."
  }

  assert {
    condition     = github_organization_settings.org[0].dependabot_alerts_enabled_for_new_repositories == false
    error_message = "Expected explicit false dependabot_alerts to override live true."
  }
}

run "settings_falls_back_to_defaults_when_api_omits_keys" {
  command = plan

  override_data {
    target = data.github_rest_api.org_settings[0]
    values = {
      body = jsonencode({
        billing_email = "billing@example.com"
      })
    }
  }

  variables {
    organization = "example-org"
    settings     = {}
  }

  assert {
    condition     = github_organization_settings.org[0].billing_email == "billing@example.com"
    error_message = "Expected billing_email from live API."
  }

  assert {
    condition     = github_organization_settings.org[0].default_repository_permission == "read"
    error_message = "Expected default_repository_permission fallback to read."
  }

  assert {
    condition     = github_organization_settings.org[0].has_organization_projects == true
    error_message = "Expected has_organization_projects fallback to true."
  }

  assert {
    condition     = github_organization_settings.org[0].secret_scanning_enabled_for_new_repositories == false
    error_message = "Expected secret_scanning_enabled_for_new_repositories fallback to false."
  }

  assert {
    condition     = github_organization_settings.org[0].company == null
    error_message = "Expected missing optional profile string to stay null."
  }
}

run "settings_handles_heterogeneous_live_api_payload" {
  command = plan

  override_data {
    target = data.github_rest_api.org_settings[0]
    values = {
      body = jsonencode({
        login                         = "example-org"
        id                            = 123456
        billing_email                 = "billing@example.com"
        name                          = "Example Org"
        description                   = "Live description"
        email                         = null
        public_repos                  = 10
        has_organization_projects     = false
        has_repository_projects       = true
        default_repository_permission = "none"
        plan = {
          name          = "team"
          space         = 976562499
          private_repos = 0
          filled_seats  = 2
          seats         = 2
        }
      })
    }
  }

  variables {
    organization = "example-org"
    settings = {
      description = "Updated description"
    }
  }

  assert {
    condition     = github_organization_settings.org[0].billing_email == "billing@example.com"
    error_message = "Expected billing_email from heterogeneous live payload."
  }

  assert {
    condition     = github_organization_settings.org[0].description == "Updated description"
    error_message = "Expected explicit description to override live value."
  }

  assert {
    condition     = github_organization_settings.org[0].has_organization_projects == false
    error_message = "Expected has_organization_projects from heterogeneous live payload."
  }

  assert {
    condition     = github_organization_settings.org[0].default_repository_permission == "none"
    error_message = "Expected default_repository_permission from heterogeneous live payload."
  }
}

run "settings_fails_precondition_when_billing_email_unavailable" {
  command = plan

  override_data {
    target = data.github_rest_api.org_settings[0]
    values = {
      body = jsonencode({})
    }
  }

  variables {
    organization = "example-org"
    settings     = {}
  }

  expect_failures = [
    github_organization_settings.org,
  ]
}
