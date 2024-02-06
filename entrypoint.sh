#!/usr/bin/env bash
set -e
printf "
  ____ ___ ____  _____    _    ____  __  __
 / ___|_ _|  _ \| ____|  / \  |  _ \|  \/  |
 \___ \| || | | |  _|   / _ \ | |_) | |\/| |
  ___) | || |_| | |___ / ___ \|  _ <| |  | |
 |____/___|____/|_____/_/   \_\_| \_\_|  |_|

"
enable_debug() {
  if [[ "${DEBUG}" == "true" ]]; then
    echo "Enabling debug mode."
    set -x
  fi
}
enable_debug

params_list=""
build_params() {
  params=$(env | awk -F = '/^PARAM_/ {print $1}')
  for data in ${params}
  do
    # Remove prefix
    var_name=$(echo $data | sed 's/'^PARAM_'//g')
    params_list="$params_list --param $var_name=\"\${$data}\""
  done
}
build_params

# Required parameters
SERVERLESS_FILE=${SERVERLESS_FILE:?'SERVERLESS_FILE environment variable missing.'}
ACTION=${ACTION:-'deploy'}

### TODO: validate preview only for certains repos
# non_preview_branches=("main" "master" "develop" "staging" "production")
# if [[ -z "$BITBUCKET_PR_ID" ]] &&
#   [[ "${non_preview_branches[@]/$BITBUCKET_BRANCH/}" == "${non_preview_branches[@]}" ]]; then
#   PR_URL=${PullRequestURL:?'PullRequestURL is required to this branch'}
#   pr_id=$(basename "$PullRequestURL")

#   access_token=$(/get-bitbucket-token.sh)
#   pr_data=$(/get-pr-data.sh "$access_token" "$BITBUCKET_REPO_SLUG" "$pr_id")
#   pr_state=$(echo "$pr_data" | jq -r .state)
#   if [[ "$pr_state" == "null" ]] || [[ "$pr_state" != "OPEN" ]]; then
#     echo "An open Pull Request is required to this branch"
#     exit 1
#   fi

#   export BITBUCKET_PR_ID=$pr_id
# fi

STAGE=${STAGE:-$BITBUCKET_BRANCH}
if [[ ! -z "$BITBUCKET_PR_ID" ]]; then
  STAGE=$BITBUCKET_PR_ID
fi
if [[ "$BITBUCKET_BRANCH" == "staging" ]]; then
  STAGE=develop
fi

# Merge template and app yml files
cp "$SERVERLESS_FILE" . || true
/run-sls.sh "$STAGE" "$ACTION" "$params_list"
