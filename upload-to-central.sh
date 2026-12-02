#!/usr/bin/env bash
# Uploads a bundle to Maven Central through the Central Portal and waits until it is published.
# CENTRAL_USERNAME and CENTRAL_PASSWORD are a user token from https://central.sonatype.com/account
#
# Usage: upload-to-central.sh <bundle.zip> <deployment name>
set -euo pipefail

bundle=$1
name=$2
api=https://central.sonatype.com/api/v1/publisher
auth="Authorization: Bearer $(printf '%s:%s' "$CENTRAL_USERNAME" "$CENTRAL_PASSWORD" | base64 | tr -d '\n')"

deployment=$(curl --fail-with-body -sS -H "$auth" -F "bundle=@$bundle" \
    "$api/upload?name=$name&publishingType=AUTOMATIC")
echo "Uploaded $bundle as deployment $deployment"

# Validation takes minutes, and publishing to Maven Central after it can take half an hour
for _ in $(seq 240); do
    status=$(curl --fail-with-body -sS -X POST -H "$auth" "$api/status?id=$deployment")
    state=$(printf '%s' "$status" | python3 -c 'import json, sys; print(json.load(sys.stdin)["deploymentState"])')
    case $state in
        PUBLISHED)
            echo "Published"
            exit 0
            ;;
        FAILED)
            echo "Deployment failed: $status"
            exit 1
            ;;
    esac
    echo "Deployment is $state"
    sleep 15
done

echo "Deployment $deployment was not published within an hour, see https://central.sonatype.com/publishing/deployments"
exit 1
