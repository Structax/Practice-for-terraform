variable "db_user" {
  type        = string
  default     = "appuser"
  description = "PostgreSQL username"
}

variable "db_password" {
  type        = string
  default     = "secretpassword"
  description = "PostgreSQL password"
}

variable "db_name" {
  type        = string
  default     = "appdb"
  description = "PostgreSQL database name"
}