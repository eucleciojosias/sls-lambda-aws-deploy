# Serverless Lambda Deploy

Docker image that deploys AWS Lambda functions with the [Serverless framework](https://www.serverless.com/).
It merges your `serverless.yaml` with a base template, prefixes the service name, and runs
`serverless deploy` (or `remove`) for the branch/PR stage — including ephemeral preview
lambdas that are cleaned up when their pull request closes.

## Environment variables

| Variable                                  | Usage                                          |
|-------------------------------------------|------------------------------------------------|
| `SERVERLESS_FILE` (required)              | Path to the project's `serverless.yaml`.       |
| `ACTION`                                  | `deploy` or `remove`. Default: `deploy`.       |
| `AWS_REGION`                              | AWS region to deploy to.                       |
| `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` | AWS credentials.                           |
| `BITBUCKET_WORKSPACE`                     | Bitbucket workspace used to query the PR API.  |
| `DEBUG`                                   | Extra debug output. Default: `false`.          |

## CI

Three GitHub Actions workflows:

- `lint.yml` (on push to `main`) — shellchecks the scripts. Needs secret
  `SITE_DEPLOYMENTS_SLACK_WEBHOOK_URL` for failure notifications.
- `build-and-push.yml` (manual, `workflow_dispatch`) — builds the image and pushes it to
  ECR Public (authenticated via OIDC). Needs variables `AWS_REGION`, `ECR_REGISTRY_ALIAS`,
  `S3_BUCKET` and secrets `AWS_ROLE_ARN` (role trusting GitHub's OIDC provider),
  `AWS_EXECUTION_ROLE_ARN`, `SUBNET_IDS`, `SECURITY_GROUP_IDS`.
- `preview-lambda-cleanup.yml` (manual, `workflow_dispatch`) — removes preview lambdas whose pull request is no longer open.
  Needs variables `AWS_REGION`, `S3_BUCKET`, `BITBUCKET_WORKSPACE` and secrets
  `BITBUCKET_CLIENT_ID`, `BITBUCKET_SECRET`, `SLS_AWS_ACCESS_KEY_ID`, `SLS_AWS_SECRET_ACCESS_KEY`.
