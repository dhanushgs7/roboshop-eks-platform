variable "project" {
  default = "roboshop"
}

variable "environment" {
  default = "dev"
}

variable "sonar" {
  default = false
}

variable "jenkins" {
  default = false
}

variable "runner" {
  # The reusable CI workflow uses GitHub-hosted runners. Enable only after
  # the trainer-style EC2 runner registration/bootstrap is implemented.
  default = false
}

# Required only when enabling the optional Jenkins/SonarQube DNS records.
# Never default these to the trainer's hosted-zone ID or domain.
variable "zone_id" {
  description = "Route 53 hosted zone ID for optional CI/CD tool DNS records"
  type        = string
  default     = null
}

variable "domain_name" {
  description = "Owned DNS domain for optional CI/CD tool DNS records"
  type        = string
  default     = null
}
