data "github_repository" "repo" {
  for_each = toset(local.repositories)
  name     = each.key

  # Resources are created under the caller's provider owner, so make sure it
  # is this organization and not the token's own user.
  lifecycle {
    postcondition {
      condition     = self.full_name == "${var.organization}/${each.key}"
      error_message = "The github provider's owner must be set to the organization (owner = \"${var.organization}\")."
    }
  }
}

data "github_repositories" "org" {
  query           = "org:${var.organization}"
  include_repo_id = true
}

resource "github_repository" "repo" {
  for_each = var.repositories
  name     = each.key

  description  = coalesce(each.value.description, each.key)
  homepage_url = each.value.homepage_url
  visibility   = coalesce(each.value.visibility, "private")

  has_issues   = coalesce(each.value.has_issues, true)
  has_projects = coalesce(each.value.has_projects, true)
  has_wiki     = coalesce(each.value.has_wiki, false)

  gitignore_template = each.value.gitignore_template
  license_template   = each.value.license_template

  allow_auto_merge       = coalesce(each.value.allow_auto_merge, false)
  delete_branch_on_merge = coalesce(each.value.delete_branch_on_merge, false)

  allow_merge_commit = coalesce(each.value.allow_merge_commit, true)
  allow_rebase_merge = coalesce(each.value.allow_rebase_merge, true)
  allow_squash_merge = coalesce(each.value.allow_squash_merge, true)

  # These defaults differ from GitHub's (COMMIT_OR_PR_TITLE / COMMIT_MESSAGES).
  # Passing null does not leave them unmanaged: provider 6.13 applies GitHub's
  # defaults, so every repo applied with v1.0.14 or later would flip back.
  squash_merge_commit_title   = coalesce(each.value.squash_merge_commit_title, "PR_TITLE")
  squash_merge_commit_message = coalesce(each.value.squash_merge_commit_message, "PR_BODY")

  topics = coalesce(each.value.topics, [])

  # The provider skips updates to an archived repository rather than failing, so
  # an archived repo can stay in the map. archive_on_destroy defaults to true so
  # that removing a repo from the map archives it instead of deleting it.
  archived           = coalesce(each.value.archived, false)
  archive_on_destroy = coalesce(each.value.archive_on_destroy, true)

  lifecycle {
    # GitHub retired the Downloads feature and ignores writes to has_downloads, so
    # managing it produces a perpetual diff. The provider still reads it back from
    # the API, so it must be ignored rather than merely left unset. Remove this
    # once the provider drops the attribute.
    #
    # The inline pages block is deprecated since provider 6.13 in favour of
    # github_repository_pages below. The provider disables Pages when the block
    # disappears from config, so the attribute must be ignored here.
    ignore_changes = [has_downloads, pages]
  }
}

# default_branch on github_repository is deprecated in favour of this resource.
# It is only created for repositories that set default_branch: the branch must
# already exist, and repos here are created without auto_init, so a new repo
# may have no branches yet. For an existing repo whose default branch already
# matches, create writes nothing, so adopting it needs no import. Delete only
# drops it from state, so unsetting default_branch never changes the repo.
resource "github_branch_default" "repo" {
  for_each   = { for name, repo in var.repositories : name => repo if repo.default_branch != null }
  repository = github_repository.repo[each.key].name
  branch     = each.value.default_branch
}

# Repositories with pages = true get a GitHub Pages site published from their
# default_branch, or main if it is unset. A repository whose Pages site already
# exists must be imported (terraform import ... <repo-name>) before this
# resource is applied, because the provider's create path fails if Pages are
# already enabled.
resource "github_repository_pages" "repo" {
  for_each   = { for name, repo in var.repositories : name => repo if coalesce(repo.pages, false) }
  repository = github_repository.repo[each.key].name
  build_type = "legacy"
  cname      = each.value.pages_cname
  # Optional and computed in the provider, so null leaves the live setting alone.
  https_enforced = each.value.pages_https_enforced

  source {
    branch = coalesce(each.value.default_branch, "main")
    path   = coalesce(each.value.pages_path, "/docs")
  }
}

# vulnerability_alerts on github_repository is deprecated since provider 6.12 in
# favour of this resource. The attribute is computed, so dropping it from the
# resource above causes no diff; this resource takes over the setting.
#
# Archived repositories are excluded: the provider's read fails on an archived
# repo, and its delete tolerates one, so archiving drops this resource cleanly.
resource "github_repository_vulnerability_alerts" "repo" {
  for_each   = { for name, repo in var.repositories : name => repo if !coalesce(repo.archived, false) }
  repository = github_repository.repo[each.key].name
  enabled    = coalesce(each.value.vulnerability_alerts, true)
}
