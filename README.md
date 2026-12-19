# repo-settings-as-code

A composite GitHub Action that manages GitHub repository settings with OpenTofu.

## Usage

```yaml
- uses: actions/checkout@de0fac2e4500dabe0009e67214ff5f5447ce83dd # v6.0.2
- uses: lens0021/repo-settings-as-code@66113512d5cbdcf36a9d6029dba919e5e79cd636 # v1.0.0
  with:
    github-token: ${{ secrets.GITHUB_TOKEN }}
```

## Required permissions

```yaml
permissions:
  issues: write         # drift issue
  pull-requests: write  # plan comment
```

### Local state

If you store Terraform state in the repository, also add:

```yaml
permissions:
  contents: write
```

> [!WARNING]
> Storing state in git is convenient for simple setups but has
> trade-offs: state files may contain sensitive values in plaintext,
> and concurrent runs can cause conflicts. Consider a remote backend
> (e.g. S3, Terraform Cloud) for shared or production use.

## Inputs

| Input | Required | Default | Description |
|---|---|---|---|
| `github-token` | Yes | | GitHub token |
| `working-directory` | No | `.tf` | Directory containing OpenTofu configuration |

## Behavior

- On **pull request**: runs `tofu plan` and comments the result on the PR
- On **push / workflow_dispatch**: runs `tofu plan` and opens or closes a drift
  issue accordingly
- Import-only plans are applied automatically before the main plan step — add
  [`import` blocks](https://opentofu.org/docs/language/import/) to your configuration
  to bring existing resources under management without triggering drift alerts

## Repository module

`modules/repository` holds the settings shared by chaotic-ground repositories:
squash-only merges, auto-merge, secret scanning, vulnerability alerts and a
`default` ruleset on the default branch.

```hcl
module "repo" {
  source = "git::https://github.com/chaotic-ground/repo-settings-as-code//modules/repository?ref=vX.Y.Z"

  name            = "example"
  description     = "An example repository."
  topics          = ["example"]
  required_checks = ["semantic-pull-request", "zizmor"]
  github_actions  = var.github_actions
}

import {
  id = "example"
  to = module.repo.github_repository.this
}
import {
  id = "example:12345678"
  to = module.repo.github_repository_ruleset.default
}
import {
  for_each = var.github_actions ? {} : { alerts = 0 }
  id       = "example"
  to       = module.repo.github_repository_vulnerability_alerts.this[each.value]
}
```

Import blocks must stay in the root module.

| Variable | Default |
|---|---|
| `name` | |
| `description` | |
| `homepage_url` | `""` |
| `topics` | `[]` |
| `is_template` | `false` |
| `squash_merge_commit_title` | `"PR_TITLE"` |
| `squash_merge_commit_message` | `"PR_BODY"` |
| `required_checks` | `[]` |
| `required_linear_history` | `false` |
| `bypass_actors` | repository admin and `chaotic-ground/publishers` |
| `github_actions` | `false` |

Anything else, such as Pages, labels or extra rulesets, stays in the caller
and can refer to `module.repo.name`.
