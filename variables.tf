variable "lambda_zip_path" {
  description = "Path to the Lambda deployment package (zip). A change in its contents redeploys the function."
  type        = string
}

variable "cors_allow_origin" {
  description = "Origin allowed to call the API from a browser."
  type        = string
}

variable "grafana_otlp_endpoint" {
  description = "Grafana Cloud OTLP gateway URL. Leave empty to disable telemetry export."
  type        = string
  default     = ""
}

variable "grafana_instance_id" {
  description = "Grafana Cloud stack instance ID, used as the OTLP basic-auth username."
  type        = string
  default     = ""
}

variable "permissions_boundary" {
  description = "ARN of an IAM policy to set as the permissions boundary of the module's IAM role. Leave empty for none."
  type        = string
  default     = ""
}

variable "enable_cognito" {
  description = "Create a Cognito user pool and a public PKCE app client."
  type        = bool
  default     = false
}

variable "cognito_callback_urls" {
  description = "OAuth callback URLs allowed for the Cognito app client. Required when enable_cognito is true."
  type        = list(string)
  default     = []

  validation {
    condition     = !var.enable_cognito || length(var.cognito_callback_urls) > 0
    error_message = "cognito_callback_urls must not be empty when enable_cognito is true."
  }
}

variable "cognito_logout_urls" {
  description = "Sign-out URLs allowed for the Cognito app client."
  type        = list(string)
  default     = []
}

variable "cognito_domain_prefix" {
  description = "Prefix for the Cognito hosted UI domain (<prefix>.auth.<region>.amazoncognito.com). Leave empty to create no domain."
  type        = string
  default     = ""
}
