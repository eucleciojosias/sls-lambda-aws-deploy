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

functions=$(aws lambda list-functions --region "$AWS_REGION" \
  --query 'Functions[].{name: FunctionName, arn: FunctionArn}' | jq -c '.[] | select(.name | startswith("sls-"))')

for fn in $functions; do
  fnName=$(echo "$fn" | jq -r .name)
  fnArn=$(echo "$fn" | jq -r .arn)

  tags=$(aws lambda list-tags --region "$AWS_REGION" --resource "$fnArn")
  stage=$(echo $tags | jq -r .Tags.STAGE)
  repo_slug=$(echo $tags | jq -r .Tags.repo_slug)
  pr_id=$(echo $tags | jq -r .Tags.pr_id)
  # serverless_file_path=$(echo $tags | jq -r .Tags.serverless_file_path)
  serverless_file_path=Infrastructure/Aws/serverless.yaml

  pr_data=$(get_pr_data "$repo_slug" "$pr_id")
  pr_state=$(echo "$pr_data" | jq -r .state)
  pr_branch=$(echo "$pr_data" | jq -r .source.branch.name)

  echo "************************************************"
  echo "FUNCTION: $fnName"
  echo "STAGE: $stage"
  echo "REPO SLUG: $repo_slug"
  echo "PR BRANCH: $pr_branch"
  echo "PR STATE: $pr_state"
  echo "PR ID: $pr_id"

  if [[ "$pr_data" != "{}" ]] && [[ "$pr_state" != "OPEN" ]]; then
    get_serverless_file "$repo_slug" "$pr_branch" "$serverless_file_path"
    # Merge template and app yml files
    yq eval-all '. as $item ireduce ({}; . * $item )' /tmp/serverless.yaml ./template.yaml > ./serverless.yaml
    # Add prefix `sls-` to service name
    yq e -i '.service |= "sls-" + .' ./serverless.yaml

    echo "Final serverless.yaml:"
    echo "================================================"
    cat ./serverless.yaml
    echo "================================================"

    sls_cmd="serverless remove --verbose --debug --stage $stage"
    echo "================================================"
    printf "${sls_cmd//--/\\n    --}\n"
    echo "================================================"
    # bash -c "$sls_cmd"
  fi
done
