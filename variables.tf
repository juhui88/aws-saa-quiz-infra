variable "project" {
  type    = string
  default = "aws-saa-quiz"
}

variable "aws_region" {
  type    = string
  default = "ap-northeast-2"
}

variable "github_owner" {
  type    = string
  default = "juhui88"
}

variable "github_repo" {
  description = "App repository that deploys to this site"
  type        = string
  default     = "aws-saa-quiz"
}

variable "github_branch" {
  description = "Only workflows on this branch may assume the deploy role"
  type        = string
  default     = "main"
}

variable "create_github_oidc_provider" {
  description = "Set to false if the account already has the token.actions.githubusercontent.com provider"
  type        = bool
  default     = true
}

variable "price_class" {
  description = "PriceClass_200 includes edges in Korea/Japan"
  type        = string
  default     = "PriceClass_200"
}
