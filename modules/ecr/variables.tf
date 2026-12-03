variable "repository_names" {
  type        = list(string)
  description = "List of ECR repository names (e.g. auth-service, cart-service, wishlist-service)"
}

variable "max_image_count" {
  type        = number
  description = "Number of images to retain in each repository"
  default     = 10
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
