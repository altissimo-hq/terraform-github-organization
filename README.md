# Altissimo - GitHub Organization (Terraform Module)

[![Validate](https://github.com/altissimo-hq/terraform-github-organization/actions/workflows/validate.yaml/badge.svg)](https://github.com/altissimo-hq/terraform-github-organization/actions/workflows/validate.yaml)
[![Terraform Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Forganization%2Fgithub&query=%24.version&label=Terraform%20Registry&prefix=v&logo=terraform&logoColor=white&color=7B42BC)](https://registry.terraform.io/modules/altissimo-hq/organization/github/latest)
[![Downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Forganization%2Fgithub&query=%24.downloads&label=downloads&color=blue)](https://registry.terraform.io/modules/altissimo-hq/organization/github/latest)
[![Terraform >=1.3](https://img.shields.io/badge/Terraform-%3E%3D1.3-844FBA?logo=terraform&logoColor=white)](https://github.com/altissimo-hq/terraform-github-organization/blob/main/main.tf)
[![GitHub Provider >=6.13](https://img.shields.io/badge/github-%3E%3D6.13-181717?logo=github&logoColor=white)](https://registry.terraform.io/providers/integrations/github/latest)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-altissimo--hq%2Fagent--skills-0A7EA4)](https://github.com/altissimo-hq/agent-skills)
[![License](https://img.shields.io/github/license/altissimo-hq/terraform-github-organization)](https://github.com/altissimo-hq/terraform-github-organization/blob/main/LICENSE)

A Terraform module that manages one GitHub organization: its settings, admins and members, teams, repositories (with default branches, Pages and collaborators) and vulnerability alerts.

Published on the Terraform Registry as [`altissimo-hq/organization/github`](https://registry.terraform.io/modules/altissimo-hq/organization/github).

## Usage

```hcl
provider "github" {
  owner = "example-org" # required: the module creates everything under the provider's owner
  token = var.github_token
}

module "organization" {
  source  = "altissimo-hq/organization/github"
  version = "~> 3.0"

  organization = "example-org"

  repositories = {
    "example-repo" = {
      description = "An example repository"
    }
  }
}
```

The module has no `provider` block of its own (since 2.0.0): it uses your `github` provider, which must set `owner` to the organization and use a token with admin rights on it. That also lets the module be used with `count`, `for_each` and `depends_on`.

## Things to know

* **Membership is authoritative.** Removing a login from `admins` or `members` removes that person from the organization. Each team's `maintainers` and `members` lists are authoritative too: anyone added to the team by hand is removed on the next apply.
* **Teams on a repository must be managed here.** The keys of a repository's `teams` map must also be keys of `teams`.
* **Removing a repository archives it.** `archive_on_destroy` defaults to `true`, so taking a repository out of `repositories` archives it on GitHub instead of deleting it.
* **Omitted fields in `settings` keep their live values.** With `settings = null` (the default) the organization's settings are left alone. When you set `settings`, every field you leave out—including `billing_email`, profile fields, and security flags—falls back to the organization's current live value on GitHub (read via `GET /orgs/{org}`). Set a field explicitly whenever you want Terraform to enforce it; Terraform will not correct drift on fields you leave out.
* **Drift reports.** The `unmanaged_members`, `unmanaged_repositories`, `unmanaged_teams` and `unmanaged_outside_collaborators` outputs list what exists in the organization but isn't in your configuration: people added by hand, repositories created in the web UI, and so on. Check them after a plan.
* **Large organizations plan slowly.** Every plan reads each repository in the organization, one API call each, to fill the `private_repositories`, `public_repositories` and `repository_resources` outputs. In an organization with hundreds of repositories that takes time and uses part of the token's rate limit.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_github"></a> [github](#requirement\_github) | >= 6.13 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_github"></a> [github](#provider\_github) | >= 6.13 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [github_branch_default.repo](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/branch_default) | resource |
| [github_membership.admins](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/membership) | resource |
| [github_membership.members](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/membership) | resource |
| [github_organization_settings.org](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/organization_settings) | resource |
| [github_repository.repo](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository) | resource |
| [github_repository_collaborator.collaborator](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository_collaborator) | resource |
| [github_repository_pages.repo](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository_pages) | resource |
| [github_repository_vulnerability_alerts.repo](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/repository_vulnerability_alerts) | resource |
| [github_team.team](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/team) | resource |
| [github_team_members.team](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/team_members) | resource |
| [github_team_repository.team_repo](https://registry.terraform.io/providers/integrations/github/latest/docs/resources/team_repository) | resource |
| [github_organization.org](https://registry.terraform.io/providers/integrations/github/latest/docs/data-sources/organization) | data source |
| [github_organization_teams.org](https://registry.terraform.io/providers/integrations/github/latest/docs/data-sources/organization_teams) | data source |
| [github_repository.repo](https://registry.terraform.io/providers/integrations/github/latest/docs/data-sources/repository) | data source |
| [github_rest_api.org_settings](https://registry.terraform.io/providers/integrations/github/latest/docs/data-sources/rest_api) | data source |
| [github_rest_api.outside_collaborators](https://registry.terraform.io/providers/integrations/github/latest/docs/data-sources/rest_api) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_admins"></a> [admins](#input\_admins) | Logins of the organization's admins. Authoritative: removing a login removes that person from the organization. | `list(string)` | `[]` | no |
| <a name="input_members"></a> [members](#input\_members) | Logins of the organization's members. Authoritative: removing a login removes that person from the organization. | `list(string)` | `[]` | no |
| <a name="input_organization"></a> [organization](#input\_organization) | GitHub Organization Name | `string` | n/a | yes |
| <a name="input_repositories"></a> [repositories](#input\_repositories) | Repositories to create or manage, keyed by name. A repository's teams must be keys of teams. | <pre>map(object({<br/>    description          = optional(string)<br/>    default_branch       = optional(string) # unmanaged when unset; the branch must already exist<br/>    homepage_url         = optional(string)<br/>    visibility           = optional(string)<br/>    has_issues           = optional(bool)<br/>    has_projects         = optional(bool)<br/>    has_wiki             = optional(bool)<br/>    gitignore_template   = optional(string)<br/>    license_template     = optional(string)<br/>    vulnerability_alerts = optional(bool)<br/><br/>    allow_auto_merge            = optional(bool)<br/>    allow_merge_commit          = optional(bool)<br/>    allow_rebase_merge          = optional(bool)<br/>    allow_squash_merge          = optional(bool)<br/>    delete_branch_on_merge      = optional(bool)<br/>    squash_merge_commit_title   = optional(string) # defaults to PR_TITLE (GitHub's own default is COMMIT_OR_PR_TITLE)<br/>    squash_merge_commit_message = optional(string) # defaults to PR_BODY (GitHub's own default is COMMIT_MESSAGES)<br/>    pages                       = optional(bool)<br/>    pages_cname                 = optional(string)<br/>    pages_https_enforced        = optional(bool) # unmanaged when unset; requires pages_cname<br/>    pages_path                  = optional(string)<br/>    topics                      = optional(list(string))<br/>    teams                       = optional(map(string)) # team name -> permission (pull, push, maintain, admin)<br/>    collaborators               = optional(map(string)) # username -> permission (pull, triage, push, maintain, admin)<br/><br/>    archived           = optional(bool) # GitHub cannot unarchive via the API; this is one-way<br/>    archive_on_destroy = optional(bool) # defaults to true: removing a repo from the map archives it<br/>  }))</pre> | `{}` | no |
| <a name="input_settings"></a> [settings](#input\_settings) | Organization settings. null (the default) leaves them alone. When set, any field left out keeps the organization's current live value on GitHub (and Terraform will not correct drift on omitted fields). | <pre>object({<br/>    billing_email    = optional(string)<br/>    blog             = optional(string)<br/>    company          = optional(string)<br/>    description      = optional(string)<br/>    email            = optional(string)<br/>    location         = optional(string)<br/>    name             = optional(string)<br/>    twitter_username = optional(string)<br/><br/>    has_organization_projects = optional(bool)<br/>    has_repository_projects   = optional(bool)<br/><br/>    default_repository_permission            = optional(string)<br/>    members_can_create_internal_repositories = optional(bool)<br/>    members_can_create_pages                 = optional(bool)<br/>    members_can_create_private_pages         = optional(bool)<br/>    members_can_create_private_repositories  = optional(bool)<br/>    members_can_create_public_pages          = optional(bool)<br/>    members_can_create_public_repositories   = optional(bool)<br/>    members_can_create_repositories          = optional(bool)<br/>    members_can_fork_private_repositories    = optional(bool)<br/>    web_commit_signoff_required              = optional(bool)<br/><br/>    advanced_security_enabled_for_new_repositories               = optional(bool)<br/>    dependabot_alerts_enabled_for_new_repositories               = optional(bool)<br/>    dependabot_security_updates_enabled_for_new_repositories     = optional(bool)<br/>    dependency_graph_enabled_for_new_repositories                = optional(bool)<br/>    secret_scanning_enabled_for_new_repositories                 = optional(bool)<br/>    secret_scanning_push_protection_enabled_for_new_repositories = optional(bool)<br/><br/>  })</pre> | `null` | no |
| <a name="input_teams"></a> [teams](#input\_teams) | Teams to create, keyed by name. Each team's maintainers and members lists are authoritative. | <pre>map(object({<br/>    description    = optional(string)<br/>    privacy        = optional(string)<br/>    parent_team_id = optional(string)<br/><br/>    maintainers = optional(list(string))<br/>    members     = optional(list(string))<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_description"></a> [description](#output\_description) | GitHub Organization Description |
| <a name="output_id"></a> [id](#output\_id) | GitHub Organization ID |
| <a name="output_login"></a> [login](#output\_login) | GitHub Organization Login |
| <a name="output_members"></a> [members](#output\_members) | GitHub Organization Members |
| <a name="output_name"></a> [name](#output\_name) | GitHub Organization Name |
| <a name="output_organization"></a> [organization](#output\_organization) | GitHub Organization Resource |
| <a name="output_organization_teams"></a> [organization\_teams](#output\_organization\_teams) | GitHub Organization Team Resource |
| <a name="output_outside_collaborators"></a> [outside\_collaborators](#output\_outside\_collaborators) | GitHub Organization Outside Collaborators |
| <a name="output_plan"></a> [plan](#output\_plan) | GitHub Organization Plan |
| <a name="output_private_repositories"></a> [private\_repositories](#output\_private\_repositories) | GitHub Organization Private Repositories |
| <a name="output_public_repositories"></a> [public\_repositories](#output\_public\_repositories) | GitHub Organization Public Repositories |
| <a name="output_repositories"></a> [repositories](#output\_repositories) | GitHub Organization Repositories |
| <a name="output_repository_resources"></a> [repository\_resources](#output\_repository\_resources) | GitHub Organization Repository Resources |
| <a name="output_team_resources"></a> [team\_resources](#output\_team\_resources) | GitHub Organization Team Resources |
| <a name="output_teams"></a> [teams](#output\_teams) | GitHub Organization Teams |
| <a name="output_unmanaged_members"></a> [unmanaged\_members](#output\_unmanaged\_members) | GitHub Organization Unmanaged Members |
| <a name="output_unmanaged_outside_collaborators"></a> [unmanaged\_outside\_collaborators](#output\_unmanaged\_outside\_collaborators) | GitHub Organization Unmanaged Outside Collaborators |
| <a name="output_unmanaged_repositories"></a> [unmanaged\_repositories](#output\_unmanaged\_repositories) | GitHub Organization Unmanaged Repositories |
| <a name="output_unmanaged_teams"></a> [unmanaged\_teams](#output\_unmanaged\_teams) | GitHub Organization Unmanaged Teams |
<!-- END_TF_DOCS -->

## Default branches

`default_branch` is unmanaged unless set. When it is set, the module manages
the default branch with `github_branch_default`, and the Pages site (if
`pages = true`) is built from that branch instead of `main`. The branch must
already exist; the module never creates or renames branches.

Setting it on an existing repository needs no import. If the live default
branch already matches, the first apply records it without changing anything.
Unsetting it later only stops managing the branch; the repository is left as
it is.

## GitHub Pages

`pages = true` publishes a Pages site from the default branch (or `main`), in
`pages_path` (default `/docs`). `pages_cname` serves it at a custom domain; the
DNS records for that domain are managed outside this module.

`pages_https_enforced` redirects `http://` to `https://` on the custom domain.
It is unmanaged when unset and requires `pages_cname`, because GitHub always
enforces HTTPS on `<org>.github.io`. GitHub refuses to enforce HTTPS until it
has issued the domain's certificate, so set it in a second apply after the
DNS records resolve:

```hcl
repositories = {
  "example.github.io" = {
    pages                = true
    pages_path           = "/"
    pages_cname          = "example.com"
    pages_https_enforced = true
  }
}
```

## Collaborators

`collaborators` on a repository maps a GitHub username to a permission
(`pull`, `triage`, `push`, `maintain`, `admin`, or a custom repository role),
managed with `github_repository_collaborator`:

```hcl
repositories = {
  some-repo = {
    teams         = { developers = "push" }
    collaborators = { contractor-login = "push" }
  }
}
```

Adding someone who is not yet a collaborator sends them an email invitation
that expires after 7 days. An expired invitation shows up as drift on the next
plan, and the apply sends a new one.

The `outside_collaborators` output lists the organization's outside
collaborators, and `unmanaged_outside_collaborators` lists the ones not set on
any repository in the map. On paid plans an outside collaborator on a private
repository uses a seat, so check this output for stale accounts. Both outputs
read only the first 100 outside collaborators.

To bring a hand-written `github_repository_collaborator` under the module
without revoking and re-sending the invitation, move it in state:

```hcl
moved {
  from = github_repository_collaborator.outside["<key>"]
  to   = module.organization.github_repository_collaborator.collaborator["<repo>:<username>"]
}
```

## Upgrading to v3.0.0

v3.0.0 changes how omitted fields in `settings` behave: instead of forcing hardcoded module defaults, every omitted field—including `billing_email`—now falls back to the organization's current live value on GitHub.

1. Review your `settings` block. Terraform no longer corrects drift on fields you leave out, so add any setting you want Terraform to actively enforce (for example `members_can_create_public_repositories = false` or `secret_scanning_push_protection_enabled_for_new_repositories = true`).
2. Bump `version` to `"~> 3.0"`, run `terraform init -upgrade`, and run `terraform plan`.
3. For configurations already applied on v2.x, live values already match the previous defaults, so expect no changes on the first plan.

## Upgrading to v2.0.0

v2.0.0 removes the module's own `provider "github"` block and its `token` input.

1. Make sure your `github` provider sets `owner` to the organization (the same value as `organization`) and has the token.
2. Remove `token = ...` from the module block and set `version = "2.0.0"`.
3. Run `terraform init -upgrade` and plan. Expect no changes: the module's resources move to your provider on the next apply without being recreated.

## Upgrading from v1.0.10 or earlier

Upgrade straight to v1.0.21 or later. Several releases since v1.0.10 move
resources around in state, and v1.0.21 is the first that handles all of them.
Work through these steps, then read the plan carefully before applying.

1. **Team memberships (v1.0.11).** `github_team_members.admins` was renamed to
   `github_team_members.team`. v1.0.21 carries a `moved` block for this, so
   there is nothing to do. On an older version, the plan destroys and recreates
   every team's membership; don't apply it.

2. **Archived repositories (v1.0.20).** Set `archived = true` on every
   repository in the map that is already archived on GitHub. If the repository
   was archived outside Terraform and has a vulnerability alerts entry in state
   (v1.0.17 or later only), remove that entry first, because refreshing it fails
   on an archived repository:

   ```sh
   terraform state rm 'module.organization.github_repository_vulnerability_alerts.repo["<repo>"]'
   ```

3. **GitHub Pages (v1.0.18).** Pages moved from an inline block on
   `github_repository` to a separate `github_repository_pages` resource. Import
   it for every repository with `pages = true`, or the create fails because the
   Pages site already exists. Add this to the root module (Terraform 1.7 or
   later for `for_each` on `import`) and remove it after the apply:

   ```hcl
   import {
     for_each = toset(["<repo-with-pages>"])
     to       = module.organization.github_repository_pages.repo[each.key]
     id       = each.key
   }
   ```

4. **Vulnerability alerts (v1.0.17).** These moved to a separate
   `github_repository_vulnerability_alerts` resource. The plan shows one create
   per non-archived repository. That is expected: enabling alerts is
   idempotent, so no import is needed.

5. **Removed inputs.** `has_downloads` (repositories) and
   `create_default_maintainer` (teams) are no longer read. Terraform discards
   them silently, so delete them from your configuration to avoid confusion.

6. **Newly managed merge settings.** `allow_auto_merge`, `allow_merge_commit`,
   `allow_rebase_merge`, `allow_squash_merge`, `delete_branch_on_merge`,
   `squash_merge_commit_title` and `squash_merge_commit_message` are now
   managed, with defaults. Any repository whose current settings differ from
   the defaults shows an update. Set the input explicitly to keep the current
   behaviour.

   The squash commit defaults (v1.0.14) are `PR_TITLE` and `PR_BODY`, not
   GitHub's `COMMIT_OR_PR_TITLE` and `COMMIT_MESSAGES`, so an upgrade from
   v1.0.13 or earlier shows this change on every repository that sets neither:

   ```
   ~ squash_merge_commit_title   = "COMMIT_OR_PR_TITLE" -> "PR_TITLE"
   ~ squash_merge_commit_message = "COMMIT_MESSAGES" -> "PR_BODY"
   ```

   Apply it to adopt the module's defaults, or set both inputs to GitHub's
   values on those repositories to keep the current behaviour.

7. **Archive on destroy (v1.0.20).** Every repository shows an in-place update
   setting `archive_on_destroy = true`. From then on, removing a repository from
   the map archives it instead of deleting it.

## Using this module with an AI agent

Altissimo publishes an [agent skill](https://github.com/altissimo-hq/agent-skills) for its
Terraform modules. It teaches AI coding agents how this module behaves, what to check
before an apply, how to upgrade it, and how to report a problem.

- **Claude Code:** `/plugin marketplace add altissimo-hq/agent-skills`, then
  `/plugin install terraform-modules@altissimo-skills`
- **Codex:** `codex plugin marketplace add https://github.com/altissimo-hq/agent-skills.git`,
  then `codex plugin add terraform-modules@altissimo-skills`
- **Other agents:** see the [agent-skills README](https://github.com/altissimo-hq/agent-skills#readme).
