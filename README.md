# terraform-aws-ranchhand-api

Terraform module for the Ranchhand Herd Management API on AWS: a Python Lambda
behind an API Gateway HTTP API, storing data in a single DynamoDB table.

The application code lives in the `ranchhand` repository. This module deploys
a zip package built from it.

## Usage

```hcl
module "api" {
  source = "git::https://github.com/ranchhand-dev/terraform-aws-ranchhand-api.git?ref=v0.4.0"

  lambda_zip_path   = "${path.module}/.build/api.zip"
  cors_allow_origin = "https://app.example.com"
}
```

Pin `ref` to a release tag.

## Requirements

| Name      | Version  |
|-----------|----------|
| terraform | >= 1.10  |
| aws       | ~> 6.0   |
| random    | ~> 3.0   |

## Inputs

| Name                    | Description                                                                          | Type           | Default | Required |
|-------------------------|--------------------------------------------------------------------------------------|----------------|---------|----------|
| `lambda_zip_path`       | Path to the Lambda deployment package (zip). A change in its contents redeploys it.  | `string`       | n/a     | yes      |
| `cors_allow_origin`     | Origin allowed to call the API from a browser.                                       | `string`       | n/a     | yes      |
| `grafana_otlp_endpoint` | Grafana Cloud OTLP gateway URL. Leave empty to disable telemetry export.             | `string`       | `""`    | no       |
| `grafana_instance_id`   | Grafana Cloud stack instance ID, used as the OTLP basic-auth username.               | `string`       | `""`    | no       |
| `permissions_boundary`  | ARN of an IAM policy to set as the permissions boundary of the module's IAM role.    | `string`       | `""`    | no       |
| `enable_cognito`        | Create a Cognito user pool and a public PKCE app client.                             | `bool`         | `false` | no       |
| `cognito_callback_urls` | OAuth callback URLs for the app client. Required when `enable_cognito` is true.      | `list(string)` | `[]`    | no       |
| `cognito_logout_urls`   | Sign-out URLs for the app client.                                                    | `list(string)` | `[]`    | no       |
| `cognito_domain_prefix` | Prefix for the hosted UI domain. Leave empty to create no domain.                    | `string`       | `""`    | no       |

The boundary must allow what the role needs: DynamoDB item actions on the table
and its indexes, `logs:CreateLogStream` and `logs:PutLogEvents` on the Lambda
log group, and `ssm:GetParameter` on `/ranchhand/grafana-otlp-token`.

Telemetry export is enabled only when both Grafana inputs are set. The OTLP
token is read from the SSM parameter `/ranchhand/grafana-otlp-token`, which the
module creates with a placeholder value; set the real value out of band.

## Cognito

With `enable_cognito = true` the module creates a user pool (email sign-in,
admin-created users only, no self sign-up) and a public app client using the
authorization code flow with PKCE and no client secret. Create users with `aws
cognito-idp admin-create-user`.

The API's `$default` route then uses a JWT authorizer that validates Cognito
*access* tokens (issuer and `client_id`); send `Authorization: Bearer <token>`.
`OPTIONS` routes stay unauthenticated so CORS preflight works. The Lambda gets
`AUTH_REQUIRED=true` (`false` when Cognito is disabled).

## Outputs

| Name                    | Description                                     |
|-------------------------|-------------------------------------------------|
| `api_endpoint`          | Base URL of the API.                            |
| `access_log_group_name` | Name of the API Gateway access log group.       |
| `cognito_user_pool_id`  | Cognito user pool ID (`null` if disabled).      |
| `cognito_user_pool_arn` | Cognito user pool ARN (`null` if disabled).     |
| `cognito_issuer`        | OIDC issuer URL (`null` if disabled).           |
| `cognito_app_client_id` | Public PKCE app client ID (`null` if disabled). |
| `cognito_domain`        | Hosted UI domain (`null` if no prefix).         |

## Resources

Resource names are fixed (for example `ranchhand-api` and `ranchhand-herd`), so
deploy the module at most once per AWS account and region.

- Lambda function (arm64, python3.13) with its IAM role and log group
- API Gateway HTTP API with a catch-all route, access logging and, with
  Cognito enabled, a JWT authorizer
- DynamoDB table `ranchhand-herd` with the GSIs `number-index`, `status-index`,
  `sire-index` and `dam-index`
- SSM parameter for the Grafana OTLP token
- Optional: Cognito user pool, public app client and hosted UI domain
