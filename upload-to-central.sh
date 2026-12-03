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

# curl reads the token's header from a file descriptor, which keeps it out of the process list
portal() {
    curl -sS --fail-with-body --connect-timeout 30 -H @<(printf '%s\n' "$auth") "$@"
}

# Not retried, as a retried upload could create a second deployment of the same version
if ! deployment=$(portal --max-time 600 -F "bundle=@$bundle" "$api/upload?name=$name&publishingType=AUTOMATIC"); then
    echo "Upload failed: $deployment"
    exit 1
fi
echo "Uploaded $bundle as deployment $deployment"

# Validation takes minutes, and publishing to Maven Central after it can take half an hour. The Portal goes on with
# the deployment whatever happens here, and rejects uploading the same version again, so a failed status check is
# retried until the deadline instead of ending the script
deadline=$((SECONDS + 3600))
while [ "$SECONDS" -lt "$deadline" ]; do
    if status=$(portal --max-time 60 -X POST "$api/status?id=$deployment") &&
        state=$(printf '%s' "$status" | python3 -c 'import json, sys; print(json.load(sys.stdin)["deploymentState"])' 2>/dev/null); then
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
    else
        echo "Could not get the deployment's status, retrying: $status"
    fi
    sleep 15
done

echo "Deployment $deployment was not published within an hour, see https://central.sonatype.com/publishing/deployments"
exit 1
