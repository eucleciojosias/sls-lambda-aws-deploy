# Acme Serverless Lambda Deploy

Pipe to deploy AWS Lamda functions using the Serverless framework.

## YAML Definition

Add the following snippet to the script section of your `bitbucket-pipelines.yml` file:

```yaml
- pipe: acmesports/acme-lambda-deploy:dotnet
  variables:
    FUNCTION_PATH: '<string>' # Required.
    HANDLER: '<string>' # Required.
    # AWS_ACCOUNT_ID: '<string>' # Optional if already defined in the context.
    # AWS_ACCESS_KEY_ID: '<string>' # Optional if already defined in the context.
    # AWS_SECRET_ACCESS_KEY: '<string>' # Optional if already defined in the context.
    # AWS_DEFAULT_REGION: '<string>' # Optional if already defined in the context.
    # DEBUG: "<boolean>" # Optional. Default: `false`
```

## Variables

| Variable                   | Usage                                                                         |
|----------------------------|-------------------------------------------------------------------------------|
| FUNCTION_PATH (*)          | The directory path of the Lambda function.                                    |
| HANDLER (*)                | Serverless handler; the function lambda must execute.                         |
| AWS_ACCOUNT_ID (**)        | AWS account id.                                                               |
| AWS_ACCESS_KEY_ID (**)     | AWS access key id.                                                            |
| AWS_SECRET_ACCESS_KEY (**) | AWS secret key.                                                               |
| AWS_DEFAULT_REGION (**)    | AWS region.                                                                   |
| DEBUG                      | Turn on extra debug information. Default: `false`.                            |

> _(*) = required variable. This variable needs to be specified always when using the pipe._

> _(**) = required variable. If this variable is configured as a repository, account or environment variable, it doesn't need to be declared in the pipe as it will be taken from the context. It can still be overridden when using the pipe._

---
