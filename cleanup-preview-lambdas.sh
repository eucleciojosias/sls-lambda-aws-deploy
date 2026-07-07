#!/usr/bin/env bash
# shellcheck disable=SC2199

set -e

printf "
  ____ ___ ____  _____    _    ____  __  __
 / ___|_ _|  _ \| ____|  / \  |  _ \|  \/  |
 \___ \| || | | |  _|   / _ \ | |_) | |\/| |
  ___) | || |_| | |___ / ___ \|  _ <| |  | |
 |____/___|____/|_____/_/   \_\_| \_\_|  |_|

"

export AWS_ACCESS_KEY_ID=$SLS_AWS_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY=$SLS_AWS_SECRET_ACCESS_KEY
AWS_REGION=${AWS_REGION:?"AWS_REGION environment variable missing."}

# Bitbucket API
host=https://api.bitbucket.org/2.0
workspace=${BITBUCKET_WORKSPACE:?"BITBUCKET_WORKSPACE environment variable missing."}
access_token=$(./get-bitbucket-token.sh)
non_preview_branches=("main" "master" "develop" "staging" "production")

get_serverless_file() {
  repo_slug=$1
  pr_last_commit=$2
  serverless_file_path=$3

  url="$host/repositories/$workspace/$repo_slug/src/$pr_last_commit/$serverless_file_path"
  curl -s -X GET "$url" \
      -H "Authorization: Bearer $access_token" \
      -H "Content-Type: application/xml" \
      -o /tmp/serverless.yaml
}

# Check bucket for preview lambdas
sls_services=$(aws s3 ls "s3://$S3_BUCKET/serverless/" --region "$AWS_REGION" | awk '{print $2}')
for service in $sls_services; do
  stages=$(aws s3 ls "s3://$S3_BUCKET/serverless/$service" --region "$AWS_REGION" | awk '{print $2}')
  for stage in $stages; do
    echo "************************************************"
    echo "s3://$S3_BUCKET/serverless/${service}${stage}"

    stage_trim=${stage//\//}
    if [[ "${non_preview_branches[@]/$stage_trim/}" == "${non_preview_branches[@]}" ]]; then
      latest_version=$(aws s3 ls "s3://$S3_BUCKET/serverless/${service}${stage}" --region "$AWS_REGION" | awk '{print $2}' | tail -1)
      latest_version="s3://$S3_BUCKET/serverless/${service}${stage}${latest_version}"

      echo "...Reading serverless state"
      aws s3 cp "${latest_version}serverless-state.json" ./serverless-state.json --region "$AWS_REGION"

      tags=$(cat ./serverless-state.json | jq -r .service.provider.tags)
      repo_slug=$(echo "$tags" | jq -r .repo_slug)
      pr_id=$(echo "$tags" | jq -r .pr_id)
      serverless_file_path=$(echo "$tags" | jq -r .serverless_file_path)

      echo "SERVICE: ${service//\//}"
      echo "STAGE: ${stage//\//}"
      echo "REPO SLUG: $repo_slug"
      echo "PR ID: $pr_id"
      echo "SERVERLESS FILE: $serverless_file_path"

      echo "...Checking PR state"
      pr_data=$(./get-pr-data.sh "$access_token" "$repo_slug" "$pr_id")
      pr_state=$(echo "$pr_data" | jq -r .state)
      pr_branch=$(echo "$pr_data" | jq -r .source.branch.name)
      pr_last_commit=$(echo "$pr_data" | jq -r .source.commit.hash)

      echo "PR BRANCH: $pr_branch"
      echo "PR STATE: $pr_state"
      echo "PR LAST COMMIT: $pr_last_commit"

      if [[ "$pr_state" != "null" ]] && [[ "$pr_state" != "OPEN" ]]; then
        get_serverless_file "$repo_slug" "$pr_last_commit" "$serverless_file_path"
        export BITBUCKET_PR_ID=$pr_id
        export BITBUCKET_REPO_SLUG=$repo_slug
        export TEMPLATE_FILE=./template.yaml
        ./run-sls.sh "${stage//\//}" "remove"
      fi
    fi
  done
done
