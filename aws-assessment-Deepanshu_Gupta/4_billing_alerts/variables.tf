// Variables for billing monitoring

variable "name_prefix" {
  description = "Prefix used for naming billing resources (e.g. Deepanshu_Gupta)"
  type        = string
  default     = "Deepanshu_Gupta"
}

variable "email" {
  description = "Email address to receive billing alerts and budget notifications"
  type        = string
}


