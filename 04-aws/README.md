# 04 – AWS (Region: us-east-2)

| Service | What I built | Proof |
|---|---|---|
| **Budgets** | $1/month cost alert (email at 80%) created before anything else | `04-aws-budget.png` |
| **IAM** | Admin CLI user (no console password); **upload-only** backup user (`s3:PutObject` on `backups/*` only) | ListBucket → AccessDenied |
| **S3 (backups)** | Private, encrypted (SSE-S3), 30-day lifecycle; Bash backup script uploads after each backup | `04-aws-s3-backup.png` |
| **S3 + CloudFront** | Private bucket served **only** via CloudFront Origin Access Control over HTTPS | CloudFront 200 / direct S3 403 |
| **Lambda** | Python function returning equipment stats as JSON | `04-aws-lambda-api.png` |
| **API Gateway** | HTTP API → Lambda; the CloudFront site calls it live | `04-aws-full-stack.png` |
| **VPC + NAT Gateway** | Public/private subnets, IGW, NAT + Elastic IP, private route `0.0.0.0/0 → NAT`; verified, then **deleted** to avoid hourly cost | `04-aws-nat.png` |

## Architecture
~~~
Browser --HTTPS--> CloudFront --OAC--> S3 (private site bucket)
   '--fetch--> API Gateway (HTTP API) --> Lambda (Python) --> JSON

Lab server (cron) -> mysqldump -> gzip -> aws s3 cp (upload-only IAM user) -> S3 backups/ (30-day expiry)

VPC 10.20.0.0/16: public subnet (IGW + NAT) | private subnet (0.0.0.0/0 -> NAT)
~~~

## Security decisions
- Budget alert created **first**
- No root access keys; admin work via an IAM user with CLI access only
- An access key was accidentally exposed during setup → **rotated immediately** via CLI and the old key deleted
- Backup credentials in `/etc/labapp/aws-backup.credentials` (`root`, `600`), never in the repo
- S3 Block Public Access on every bucket; CloudFront bucket policy scoped to one distribution ARN
- API Gateway throttled (5 req/s, burst 10) since the URL is public in the site code
- NAT Gateway + Elastic IP deleted right after verification (both bill hourly)

## Problems hit and fixed
| Problem | Cause | Fix |
|---|---|---|
| `s3:CreateBucket` explicit deny from a service control policy | Account restricts allowed Regions | Tested Regions, found `us-east-2` allowed; set as default |
| `~/.aws/credentials` readable by others | Default file mode | `chmod 600 ~/.aws/credentials ~/.aws/config` |

## Files
- `lambda/lambda_function.py` – Lambda code
- `site/index.html` – static site (calls the API)
- `backup-upload-only-policy.json` – least-privilege IAM policy
- `cleanup.sh` – deletes every resource
