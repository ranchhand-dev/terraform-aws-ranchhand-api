# terraform-aws-ranchhand-api

Terraform module for the Ranchhand Herd Management API on AWS: a Python Lambda
behind an API Gateway HTTP API, storing data in a single DynamoDB table.

The application code lives in the `ranchhand` repository. This module deploys
a zip package built from it.

## Usage

```hcl
module "api" {
  source = "git::https://github.com/ranchhand-dev/terraform-aws-ranchhand-api.git?ref=v0.1.0"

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

| Name                    | Description                                                                          | Type     | Default | Required |
|-------------------------|--------------------------------------------------------------------------------------|----------|---------|----------|
| `lambda_zip_path`       | Path to the Lambda deployment package (zip). A change in its contents redeploys it.  | `string` | n/a     | yes      |
| `cors_allow_origin`     | Origin allowed to call the API from a browser.                                       | `string` | n/a     | yes      |
| `grafana_otlp_endpoint` | Grafana Cloud OTLP gateway URL. Leave empty to disable telemetry export.             | `string` | `""`    | no       |
| `grafana_instance_id`   | Grafana Cloud stack instance ID, used as the OTLP basic-auth username.               | `string` | `""`    | no       |
| `permissions_boundary`  | ARN of an IAM policy to set as the permissions boundary of the module's IAM role.    | `string` | `""`    | no       |

The boundary must allow what the role needs: DynamoDB item actions on the table
and its indexes, `logs:CreateLogStream` and `logs:PutLogEvents` on the Lambda
log group, and `ssm:GetParameter` on `/ranchhand/grafana-otlp-token`.

Telemetry export is enabled only when both Grafana inputs are set. The OTLP
token is read from the SSM parameter `/ranchhand/grafana-otlp-token`, which the
module creates with a placeholder value; set the real value out of band.

## Outputs

| Name                    | Description                               |
|-------------------------|-------------------------------------------|
| `api_endpoint`          | Base URL of the API.                      |
| `access_log_group_name` | Name of the API Gateway access log group. |

## Resources

Resource names are fixed (for example `ranchhand-api` and `ranchhand-herd`), so
deploy the module at most once per AWS account and region.

- Lambda function (arm64, python3.13) with its IAM role and log group
- API Gateway HTTP API with a catch-all route and access logging
- DynamoDB table `ranchhand-herd` with the GSIs `number-index`, `status-index`,
  `sire-index` and `dam-index`
- SSM parameter for the Grafana OTLP token
