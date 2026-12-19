resource "github_repository" "this" {
  # checkov:skip=CKV_GIT_1:Org repositories are public
  allow_auto_merge            = true
  allow_merge_commit          = false
  allow_rebase_merge          = false
  allow_squash_merge          = true
  allow_update_branch         = true
  archived                    = false
  archive_on_destroy          = true
  auto_init                   = false
  delete_branch_on_merge      = true
  description                 = var.description
  has_discussions             = false
  has_issues                  = true
  has_projects                = false
  has_wiki                    = false
  homepage_url                = var.homepage_url
  is_template                 = var.is_template
  name                        = var.name
  squash_merge_commit_message = var.squash_merge_commit_message
  squash_merge_commit_title   = var.squash_merge_commit_title
  topics                      = var.topics
  visibility                  = "public"
  web_commit_signoff_required = false

  dynamic "security_and_analysis" {
    for_each = var.github_actions ? [] : [true]
    content {
      secret_scanning {
        status = "enabled"
      }
      secret_scanning_push_protection {
        status = "enabled"
      }
    }
  }

  lifecycle {
    ignore_changes = [
      # Cannot be imported
      archive_on_destroy,
      # Deprecated
      ignore_vulnerability_alerts_during_read,
    ]
  }
}

resource "github_repository_vulnerability_alerts" "this" {
  count = var.github_actions ? 0 : 1

  repository = github_repository.this.name
}
