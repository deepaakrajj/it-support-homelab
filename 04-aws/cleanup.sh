#!/usr/bin/env bash
# cleanup.sh - delete all homelab AWS resources (run when done)
set -u
export AWS_PROFILE=admin AWS_REGION=us-east-2
ACCT=$(aws sts get-caller-identity --query Account --output text)
API_ID=$(aws apigatewayv2 get-apis --query "Items[?Name=='lab-equipment-api'].ApiId" --output text)
[ -n "$API_ID" ] && aws apigatewayv2 delete-api --api-id "$API_ID"
aws lambda delete-function --function-name lab-equipment-count
aws iam detach-role-policy --role-name lab-lambda-role --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
aws iam delete-role --role-name lab-lambda-role
CF_ID=$(aws cloudfront list-distributions --query "DistributionList.Items[?Comment=='Homelab static site (private S3 + OAC)'].Id" --output text)
if [ -n "$CF_ID" ]; then
  ETAG=$(aws cloudfront get-distribution-config --id "$CF_ID" --query ETag --output text)
  aws cloudfront get-distribution-config --id "$CF_ID" --query DistributionConfig > /tmp/cf.json
  sed -i 's/"Enabled": true/"Enabled": false/' /tmp/cf.json
  aws cloudfront update-distribution --id "$CF_ID" --if-match "$ETAG" --distribution-config file:///tmp/cf.json > /dev/null
  aws cloudfront wait distribution-deployed --id "$CF_ID"
  ETAG=$(aws cloudfront get-distribution --id "$CF_ID" --query ETag --output text)
  aws cloudfront delete-distribution --id "$CF_ID" --if-match "$ETAG"
fi
aws s3 rb "s3://lab-site-$ACCT" --force
aws s3 rb "s3://labdb-backups-$ACCT" --force
KEY=$(aws iam list-access-keys --user-name lab-backup --query 'AccessKeyMetadata[0].AccessKeyId' --output text)
aws iam delete-access-key --user-name lab-backup --access-key-id "$KEY"
aws iam delete-user-policy --user-name lab-backup --policy-name s3-backup-upload-only
aws iam delete-user --user-name lab-backup
aws budgets delete-budget --account-id "$ACCT" --budget-name homelab-1-dollar
echo "All homelab AWS resources deleted."
