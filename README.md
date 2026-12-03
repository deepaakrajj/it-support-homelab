# IT Support Homelab

Hands-on homelab built on Ubuntu 26.04 (WSL2) to practice the day-to-day work of a computing support specialist: Linux administration, LAMP web apps, shell automation, containers, REST APIs, cloud, and math/scientific software.

**Author:** Deepak Raj Vinoj Rajishree, MS Computer Science (Cybersecurity), Arizona State University

| # | Project | Tools |
|---|---------|-------|
| 1 | [Lab Equipment Checkout app](01-lamp-app) | Apache, MySQL 8.4, PHP 8.5, HTML5, Bootstrap 5, ufw |
| 2 | [Backup + health-check automation](02-admin-script) | Bash, mysqldump, gzip, cron, systemd |
| 3 | [Containerized app](03-docker) | Docker, Docker Compose, MySQL volume |
| 4 | [AWS deployment](04-aws) | AWS CLI, IAM, S3, CloudFront, Lambda, API Gateway, Budgets |
| 5 | [Equipment REST API](05-node-mongo-api) | Node.js, Express 5, MongoDB 8, curl, jq |
| 6 | [Automated equipment report](06-math-report) | R, LaTeX (TeX Live), MySQL export |
| 7 | [Apache log analyzer](07-perl-log-parser) | Perl |

---

## 1. LAMP: Lab Equipment Checkout
PHP + Bootstrap 5 web app to list lab equipment, check items out/in, and add new items.

**Security highlights**
- All queries use PDO **prepared statements** (SQL injection safe); output escaped with `htmlspecialchars` (XSS safe)
- **CSRF tokens** on every form; session cookies `HttpOnly` + `SameSite=Strict`
- DB credentials stored **outside the web root** in `/etc/labapp/config.php` (`root:www-data`, `640`)
- **Least-privilege DB user**: `labuser` has only `SELECT, INSERT, UPDATE` on `labdb`
- Atomic checkout (`UPDATE ... WHERE status='available'`) prevents double checkout
- Apache vhost: directory listing off, `ServerTokens Prod`, security headers (`X-Frame-Options`, `X-Content-Type-Options`)
- **ufw**: default deny inbound, only SSH (22) + HTTP (80); MySQL bound to `127.0.0.1`

**Setup**
```bash
sudo apt install -y apache2 mysql-server php libapache2-mod-php php-mysql
sudo mysql < schema.sql                      # set a real password first
sudo mkdir -p /etc/labapp && sudo cp config.example.php /etc/labapp/config.php
sudo cp labapp.conf /etc/apache2/sites-available/
sudo a2enmod headers && sudo a2dissite 000-default && sudo a2ensite labapp
sudo mkdir -p /var/www/labapp && sudo cp index.php db.php /var/www/labapp/
sudo chgrp -R www-data /var/www/labapp && sudo chmod 2750 /var/www/labapp
sudo systemctl reload apache2 && sudo bash firewall.sh
```

## 2. Bash Admin Script + Cron
`lab-maintenance.sh` runs daily at 02:30 via `/etc/cron.d`:
- Checks `apache2` and `mysql`; **auto-restarts** any service that is down
- `mysqldump` backup → timestamped `.sql.gz`, integrity-checked with `gzip -t`, `chmod 600`
- Retention: keeps the newest **7** backups
- Logs disk + memory usage; warns at 85% disk
- Uses a dedicated read-only `labbackup` DB user via `--defaults-extra-file` (no password on the command line)

Tested by stopping Apache on purpose → script detected it and restarted it.

## 3. Docker Compose
Same app as two containers: `php:8.4-apache` + `mysql:8.4` with a named volume.
- DB has **no published port**; web bound to `127.0.0.1:8080` only
- Credentials injected via `.env` (git-ignored), not hardcoded
- DB healthcheck + `depends_on: service_healthy`
- Data persists across `docker compose down/up` (volume test)

```bash
cp .env.example .env    # set passwords
docker compose up -d --build
```

## 4. AWS
See [04-aws](04-aws).

## 5. Node.js + MongoDB REST API
Express 5 API with full CRUD on `/api/equipment`.

| Method | Route | Result |
|--------|-------|--------|
| GET | `/api/equipment[?status=]` | list |
| GET | `/api/equipment/:id` | one item / 404 |
| POST | `/api/equipment` | 201 / 400 / 409 duplicate |
| PUT | `/api/equipment/:id` | partial update |
| DELETE | `/api/equipment/:id` | 204 / 404 |

- Field whitelist + type checks → blocks **NoSQL operator injection** (`{"$gt":""}` → 400)
- Unique index on `assetTag` → 409 on duplicates
- MongoDB in Docker with auth enabled, bound to localhost; API listens on `127.0.0.1` only

```bash
npm install && node --env-file=.env server.js
curl -s localhost:3000/api/equipment | jq
```

## 6. Math Software: R + LaTeX
Pipeline: MySQL `labdb` → TSV export → **R** (bar chart, summary table, utilization rate) → **LaTeX** PDF report with equation, table, and figure.
```bash
Rscript analyze.R && pdflatex report.tex
```

## 7. Perl Log Analyzer
`top_ips.pl` parses the Apache combined log: top IPs, most requested pages, status code breakdown, and 4xx/5xx errors (surfaces scanner probes like `/wp-login.php`, `/.env`).
```bash
sudo ./top_ips.pl -n 10 /var/log/apache2/labapp_access.log
```

---

## Problems I Hit and Fixed
| Problem | Cause | Fix |
|---------|-------|-----|
| **HTTP 500** on the PHP app | Files created with my user's group; Apache (`www-data`) couldn't read `640` files ("Permission denied" in error log) | `chgrp -R www-data` + **setgid** (`chmod 2750`) on web root so new files inherit the group |
| `zcat: No such file` on backups | My shell expanded the `*` glob, but the backup dir is root-only (`700`) | Let root's shell expand it: `sudo sh -c 'zcat ...*.gz'` |
| Docker Desktop WSL integration kept crashing after `wsl --shutdown` | Desktop's WSL proxy is fragile | Switched to **native Docker Engine** (`docker.io`) inside Ubuntu |
| `newgrp` not found (Ubuntu 26.04) | Not installed by default | Started a fresh login shell: `exec su -l $USER` |
| Docker-published ports would bypass ufw | Docker writes its own iptables rules | Bound ports to `127.0.0.1` and published no DB port |
| `/db.php` directly reachable (HTTP 200) | Include file sat inside web root | Found via my Perl log parser; denied with `<Files "db.php"> Require all denied` (now 403) |
| `mysqldump` access errors with app user | App user intentionally lacks `LOCK TABLES` | Separate least-privilege `labbackup` user |

## Notes
- No secrets in this repo: real credentials live in `/etc/labapp/` and git-ignored `.env` files; `*.example` files show the format
- Environment: Windows 11 + WSL2 (Ubuntu 26.04, systemd enabled). Cron only runs while WSL is running.

## Screenshots
See [`screenshots/`](screenshots).

### Stage 1: LAMP app
![App checkout](screenshots/01-app-checkout.png)
![Duplicate asset tag](screenshots/01-app-duplicate.png)
![DB least privilege + permissions](screenshots/01-lamp-db-perms.png)
![Firewall](screenshots/01-firewall.png)
![db.php blocked](screenshots/01-db-php-403-fix.png)

### Stage 2: Backup + auto-restart
![Maintenance script](screenshots/02-backup-restart-cron.png)

### Stage 3: Docker
![Docker Compose](screenshots/03-docker-compose.png)

### Stage 5: REST API
![REST API](screenshots/05-rest-api.png)

### Stage 6: R + LaTeX
![R analysis](screenshots/06-r-analysis.png)
![LaTeX report](screenshots/06-latex-report-p1.png)
![LaTeX chart](screenshots/06-latex-report-p2.png)

### Stage 7: Perl log analyzer
![Perl parser](screenshots/07-perl-log-parser.png)
