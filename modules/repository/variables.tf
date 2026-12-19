variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "homepage_url" {
  type    = string
  default = ""
}

variable "topics" {
  type    = list(string)
  default = []
}

variable "is_template" {
  type    = bool
  default = false
}

variable "squash_merge_commit_title" {
  type    = string
  default = "PR_TITLE"
}

variable "squash_merge_commit_message" {
  type    = string
  default = "PR_BODY"
}

variable "required_checks" {
  type    = list(string)
  default = []
}

variable "required_linear_history" {
  type    = bool
  default = false
}

variable "bypass_actors" {
  type = list(object({
    actor_id   = number
    actor_type = string
  }))
  default = [
    { actor_id = 5, actor_type = "RepositoryRole" },
    { actor_id = 17810468, actor_type = "Team" },
  ]
}

variable "github_actions" {
  type    = bool
  default = false
}
