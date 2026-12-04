# IT Support Homelab

Hands-on homelab covering the work of a computing support specialist: Linux administration, LAMP web apps, shell automation, containers, REST APIs, AWS, macOS/Windows administration, math/statistical software, hardware troubleshooting, and help desk documentation.

**Author:** Deepak Raj Vinoj Rajishree – MS Computer Science (Cybersecurity), Arizona State University
**Environment:** Windows 11 + WSL2 (Ubuntu 26.04, systemd); AWS (us-east-2); GitHub Actions macOS/Windows runners

> **Security highlights:** least privilege everywhere (DB users, upload-only IAM user), SQLi/XSS/CSRF defenses, log analysis that caught scanner probes and an exposed config file, private S3 behind CloudFront OAC, API throttling, leaked-key rotation, Docker/ufw bypass mitigated.

| # | Project | Tools |
|---|---|---|
| 01 | [Lab Equipment Checkout app](01-lamp-app) | Apache, MySQL 8.4, PHP 8.5, HTML5, Bootstrap 5, ufw |
| 02 | [Backup + health-check automation](02-admin-script) | Bash, mysqldump, cron, systemd, AWS S3 |
| 03 | [Containerized app](03-docker) | Docker, Docker Compose |
| 04 | [AWS](04-aws) | IAM, S3, CloudFront, Lambda, API Gateway, VPC/NAT Gateway, Budgets |
| 05 | [Equipment REST API](05-node-mongo-api) | Node.js, Express 5, MongoDB 8 |
| 06 | [Automated equipment report](06-math-report) | R, LaTeX |
| 07 | [Apache log analyzer](07-perl-log-parser) | Perl |
| 08 | [macOS + Windows admin](08-macos-windows-admin) | Bash (macOS), PowerShell, GitHub Actions |
| 09 | [Server health check](09-python-admin) | Python |
| 10 | [MATLAB-compatible analysis](10-matlab-octave) | GNU Octave |
| 11 | [Math & statistical software](11-math-software) | Stata, SAS, Maple, Mathematica, R |
| 12 | [Help desk docs](12-helpdesk-docs) | Tickets, ASU email KB, hardware/BIOS runbook, OS install guide |

---

## 01 – LAMP: Lab Equipment Checkout
PHP + Bootstrap 5 app to list, check out, return, and add lab equipment.
- PDO **prepared statements** (SQL injection), `htmlspecialchars` (XSS), **CSRF tokens**, HttpOnly/SameSite cookies
- DB credentials **outside the web root** (`/etc/labapp/config.php`, `root:www-data 640`)
- **Least-privilege DB user** (`SELECT, INSERT, UPDATE` on `labdb` only)
- Apache vhost: no directory listing, `ServerTokens Prod`, security headers, `db.php` denied (403)
- **ufw** default-deny (SSH + HTTP only); MySQL bound to `127.0.0.1`

![App](screenshots/01-app-checkout.png)
![Duplicate check](screenshots/01-app-duplicate.png)
![Least privilege](screenshots/01-lamp-db-perms.png)
![Firewall](screenshots/01-firewall.png)
![db.php blocked](screenshots/01-db-php-403-fix.png)

## 02 – Bash Backup + Health Check (cron)
`lab-maintenance.sh` runs daily via `/etc/cron.d`:
- Auto-restarts `apache2`/`mysql` if down
- `mysqldump` → gzip → integrity check → keep newest 7
- **Offsite copy to S3** using an upload-only IAM user
- Logs disk + memory usage, warns at 85% disk

![Maintenance](screenshots/02-backup-restart-cron.png)

## 03 – Docker Compose
`php:8.4-apache` + `mysql:8.4` with a named volume, healthcheck, `.env` secrets. DB has no published port; web bound to `127.0.0.1:8080` (Docker bypasses ufw).

![Compose](screenshots/03-docker-compose.png)

## 04 – AWS
Budget alert first → private encrypted S3 backups → private S3 site behind **CloudFront (OAC)** → **Lambda + API Gateway** JSON API (throttled) called live from the site → **VPC + NAT Gateway** built, verified, deleted. Details: [04-aws](04-aws).

![Full stack](screenshots/04-aws-full-stack.png)
![S3 backup + least privilege](screenshots/04-aws-s3-backup.png)
![NAT Gateway](screenshots/04-aws-nat.png)
![Budget](screenshots/04-aws-budget.png)

## 05 – Node.js + MongoDB REST API
Express 5 CRUD on `/api/equipment` with field whitelisting (blocks NoSQL operator injection), unique index (409 on duplicates), MongoDB in Docker with auth, localhost-only.

![REST API](screenshots/05-rest-api.png)

## 06 – R + LaTeX Report
MySQL `labdb` → R (chart, table, utilization) → LaTeX PDF with equation, table, figure.

![R](screenshots/06-r-analysis.png)
![Report](screenshots/06-latex-report-p1.png)
![Chart](screenshots/06-latex-report-p2.png)

## 07 – Perl Log Analyzer
Top IPs, top pages, status codes, 4xx/5xx – surfaced scanner probes (`/.env`, `/wp-login.php`) and the exposed `/db.php`.

![Perl](screenshots/07-perl-log-parser.png)

## 08 – macOS + Windows Administration
- `mac_admin.sh` runs on a **real macOS runner** (GitHub Actions): FileVault, Gatekeeper, SIP, firewall, updates, users, launchd, Homebrew – flagged FileVault/SIP/firewall off on the CI VM
- `win_admin.ps1` on a Windows 11 PC + a Windows runner: OS, hardware, **BIOS version**, disks, Defender, firewall, users, stopped services, hotfixes

![macOS](screenshots/08-macos-runner.png)
![Windows](screenshots/08-windows-local.png)
![Both runners](screenshots/08-actions-both.png)

## 09 – Python Health Check
Checks services, HTTP endpoints, disk, memory, backup age; JSON output; **exit code 1 on any problem** for cron/monitoring.

![OK](screenshots/09-python-ok.png)
![Failure detected](screenshots/09-python-fail.png)

## 10 – MATLAB-compatible (GNU Octave)
Linear regression forecast (`polyfit`, R²), linear system `A\b`, plot export – same `.m` syntax as MATLAB.

![Octave](screenshots/10-octave-chart.png)

## 11 – Math & Statistical Software
Stata `.dta` + SAS `.xpt` conversion and verification (R `haven`), Maple (Maple Learn), Mathematica (Wolfram Cloud). Details: [11-math-software](11-math-software).

![Stata/SAS](screenshots/11-stata-sas-formats.png)
![Maple](screenshots/11-maple.png)
![Mathematica](screenshots/11-mathematica.png)

## 12 – Help Desk Documentation
- [5 resolved tickets](12-helpdesk-docs/helpdesk-tickets.md) in standard ticket format
- [ASU email setup KB](12-helpdesk-docs/asu-email-setup-kb.md) – Microsoft 365/Outlook, Duo, all platforms + troubleshooting
- [Hardware / BIOS / POST runbook](12-helpdesk-docs/hardware-bios-runbook.md)
- [OS install guide](12-helpdesk-docs/os-install-guide.md) – Ubuntu, Windows, macOS + my Ubuntu/Kali dual-boot experience

---

## Problems I Hit and Fixed
| Problem | Cause | Fix |
|---|---|---|
| HTTP 500 on PHP app | Apache (`www-data`) couldn't read `640` files owned by my group | `chgrp www-data` + **setgid** (`2750`) on web root |
| `/db.php` publicly reachable | Include file inside web root | Found with my Perl parser; `<Files "db.php"> Require all denied` |
| `zcat` "No such file" on backups | User shell expands glob before `sudo`; dir is root-only | `sudo sh -c '...'` |
| Docker Desktop WSL integration crashing | Fragile WSL proxy | Native Docker Engine in Ubuntu |
| `newgrp` missing (Ubuntu 26.04) | Not installed | `exec su -l $USER` |
| Docker ports bypass ufw | Docker manages its own iptables | Bind to `127.0.0.1`, no DB port |
| Octave plot export failed | `octave-cli` falls back to FLTK headless | `octave --no-gui` (qt toolkit) |
| Stata file failed equality check | `.dta` columns carry format metadata | Compare values with attributes ignored |
| AWS `CreateBucket` explicit deny (SCP) | Account restricts allowed Regions | Tested Regions → `us-east-2` |
| AWS access key exposed during setup | Pasted in plain text | **Rotated immediately**, old key deleted |
| `~/.aws/credentials` world-readable | Default file mode | `chmod 600` |

## Security Notes
No secrets in this repo (scanned with Gitleaks): real credentials live in `/etc/labapp/` (root-only) and git-ignored `.env` files; `*.example` files show the format. Cron runs only while WSL is running.
