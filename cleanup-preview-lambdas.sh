#!/usr/bin/env bash
set -e
printf "
  ____ ___ ____  _____    _    ____  __  __
 / ___|_ _|  _ \| ____|  / \  |  _ \|  \/  |
 \___ \| || | | |  _|   / _ \ | |_) | |\/| |
  ___) | || |_| | |___ / ___ \|  _ <| |  | |
 |____/___|____/|_____/_/   \_\_| \_\_|  |_|

"

AWS_REGION=us-east-2

# Setup
curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

add-apt-repository ppa:rmescandon/yq
apt update
apt install yq -y
npm install -g serverless

# Bitbucket API
namespace=websites
host=https://api.bitbucket.org/2.0
workspace=acmesports

access_token=$(curl -sX POST -u "$BITBUCKET_CLIENT_ID:$BITBUCKET_SECRET" \
    "https://bitbucket.org/site/oauth2/access_token" \
    -d grant_type=client_credentials -d scopes=pullrequest | jq -r .access_token)

get_pr_data() {
  repo_slug=$1
  pr_id=$2

  url="$host/repositories/$workspace/$repo_slug/pullrequests/$pr_id?fields=state,source.branch"
  response=$(curl -s "$url" \
      -H "Authorization: Bearer $access_token" \
      -H "Content-Type: application/json")

  echo "$response"
}

get_serverless_file() {
  repo_slug=$1
  branch=$2
  serverless_file_path=$3

  url="$host/repositories/$workspace/$repo_slug/src/$branch/$serverless_file_path"
  curl -s -X GET "$url" \
      -H "Authorization: Bearer $access_token" \
      -H "Content-Type: application/xml" \
      -o /tmp/serverless.yaml
}

sls_services=$(aws s3 ls "s3://$S3_BUCKET/serverless/" --region "$AWS_REGION" | awk '{print $2}')
for service in $sls_services; do
  stages=$(aws s3 ls "s3://$S3_BUCKET/serverless/$service" --region "$AWS_REGION" | awk '{print $2}')
  for stage in $stages; do
    if [[ "$stage" != "develop" ]]; then
      latest_version=$(aws s3 ls "s3://$S3_BUCKET/serverless/${service}${stage}" --region "$AWS_REGION" | awk '{print $2}' | tail -1)
      latest_version="s3://$S3_BUCKET/serverless/${service}${stage}${latest_version}"

      echo "************************************************"
      echo "...Reading serverless state: s3://$S3_BUCKET/serverless/${service}${stage}"
      aws s3 cp --quiet "${latest_version}serverless-state.json" ./serverless-state.json --region "$AWS_REGION"

      tags=$(cat ./serverless-state.json | jq -r .service.provider.tags)
      # repo_slug=$(echo "$tags" | jq -r .repo_slug)
      repo_slug="acme-core-auth"
      # pr_id=$(echo "$tags" | jq -r .pr_id)
      pr_id=17
      # serverless_file_path=$(echo "$tags" | jq -r .serverless_file_path)
      serverless_file_path="Infrastructure/Aws/serverless.yaml"

      echo "SERVICE: ${service//\//}"
      echo "STAGE: ${stage//\//}"
      echo "REPO SLUG: $repo_slug"
      echo "PR ID: $pr_id"
      echo "SERVERLESS FILE: $serverless_file_path"

      echo "...Checking PR state"
      pr_data=$(get_pr_data "$repo_slug" "$pr_id")
      pr_state=$(echo "$pr_data" | jq -r .state)
      pr_branch=$(echo "$pr_data" | jq -r .source.branch.name)

      echo "PR BRANCH: $pr_branch"
      echo "PR STATE: $pr_state"

      if [[ "$pr_data" != "{}" ]] && [[ "$pr_state" != "OPEN" ]]; then
        get_serverless_file "$repo_slug" "$pr_branch" "$serverless_file_path"
        ./run-sls.sh "$stage" "remove" "serverless_file_path" "/tmp/serverless.yaml"
      fi
    fi
  done
done
