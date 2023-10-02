# Acme Serverless Lambda Deploy

Pipe to deploy AWS Lamda functions using the Serverless framework.

<<<<<<< HEAD
## Choose your stack

- [Csharp Dotnet](https://bitbucket.org/acmesports/acme-lambda-deploy/src/dotnet/)
=======
## YAML Definition

Add the following snippet to the script section of your `bitbucket-pipelines.yml` file:

```yaml
- pipe: acmesports/acme-lambda-deploy:dotnet
  variables:
    SERVICE_ID: '<string>' # Required.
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
| SERVICE_ID (*)             | The identifier to the resources on AWS (Lambda, CFStack, S3).                 |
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

### Pass any environment variable as parameter

The best way to pass dynamic or environment variables to the Lambda function.

Every envvar passed with the prefix `ENV_` will be setted on Lambda function as an environment variable. For example:

```yaml
- pipe: acmesports/acme-eks-deploy:main
  variables:
    ...
    CHART: acme/nextgen-site-chart
    ENV_AWS_LAMBDA_HANDLER_LOG_LEVEL: Debug
    ENV_DB_CONN: 'my:db:conn'
```

The `AWS_LAMBDA_HANDLER_LOG_LEVEL` and `DB_CONN` are envvar in the lambda function.
>>>>>>> dotnet
