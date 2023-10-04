# Acme Serverless Lambda Deploy

Pipe to deploy AWS Lamda functions using the Serverless framework.

## YAML Definition

Add the following snippet to the script section of your `bitbucket-pipelines.yml` file:

```yaml
- pipe: acmesports/acme-lambda-deploy:main
  variables:
    SERVERLESS_FILE: Infrastructure/Aws/serverless.yaml
    # ACTION: '<string>' # Optional. Default: `deploy`
    # AWS_ACCOUNT_ID: '<string>' # Optional if already defined in the context.
    # AWS_ACCESS_KEY_ID: '<string>' # Optional if already defined in the context.
    # AWS_SECRET_ACCESS_KEY: '<string>' # Optional if already defined in the context.
    # AWS_REGION: '<string>' # Optional if already defined in the context.
    # DEBUG: "<boolean>" # Optional. Default: `false`
```

## Variables

| Variable                   | Usage                                                                         |
|----------------------------|-------------------------------------------------------------------------------|
| SERVERLESS_FILE (*)        | The directory ths serverless.yaml.                                            |
| ACTION (**)                | Serverless must `deploy` or `remove`. Default: `deploy`.                      |
| AWS_ACCOUNT_ID (**)        | AWS account id. Default: `AWS_ACCOUNT_ID`.                                    |
| AWS_ACCESS_KEY_ID (**)     | AWS access key id. Default: `SLS_AWS_ACCESS_KEY`.                             |
| AWS_SECRET_ACCESS_KEY (**) | AWS secret key. Default: `SLS_AWS_SECRET_KEY`.                                |
| AWS_REGION (**)            | AWS region. Default: `us-east-2`.                                             |
| DEBUG                      | Turn on extra debug information. Default: `false`.                            |

> _(*) = required variable. This variable needs to be specified always when using the pipe._

> _(**) = required variable. If this variable is configured as a repository, account or environment variable, it doesn't need to be declared in the pipe as it will be taken from the context. It can still be overridden when using the pipe._

---
