#!/usr/bin/env bash
# demo.sh - re-run proof commands per stage (pause between for screenshots)
pause() { echo; read -rp ">>> Screenshot now, then press Enter for next stage..." _; clear; }
hdr()   { echo -e "\n\033[1;36m========== $* ==========\033[0m\n"; }
clear

hdr "STAGE 1 - LAMP: services, DB least privilege"
systemctl is-active apache2 mysql
mysql -u labuser -p"$(cat ~/.labdb_pass)" -e "SELECT id,name,status FROM labdb.equipment; SHOW GRANTS;" 2>/dev/null
ls -l /etc/labapp/config.php /var/www/labapp
curl -s -o /dev/null -w "App HTTP status: %{http_code}\n" localhost
pause

hdr "STAGE 1 - Firewall + MySQL localhost only"
sudo ufw status verbose
sudo ss -tlnp | grep -E ':3306|:33060|:80 ' | awk '{print $1, $4}'
pause

hdr "STAGE 2 - Auto-restart test + backups + cron"
sudo systemctl stop apache2
sudo /usr/local/bin/lab-maintenance.sh
sudo ls -lh /var/backups/labdb/
cat /etc/cron.d/lab-maintenance
pause

hdr "STAGE 3 - Docker Compose"
(cd ~/labapp-docker && docker compose ps)
curl -s localhost:8080 | grep -o '<title>.*</title>'
pause

hdr "STAGE 5 - Node + MongoDB REST API"
API=http://127.0.0.1:3000/api/equipment
curl -s -X POST $API -H 'Content-Type: application/json' -d '{"name":"MacBook Pro 14","category":"Laptop","assetTag":"ASU-LT-0'$RANDOM'"}' | jq -c
curl -s $API | jq -c '.[] | {name, assetTag, status}'
curl -s -w ' HTTP %{http_code}\n' -X POST $API -H 'Content-Type: application/json' -d '{"name":{"$gt":""}}'
curl -s -w ' HTTP %{http_code}\n' $API/not-an-id
pause

hdr "STAGE 6 - R analysis"
(cd ~/math-report && Rscript analyze.R)
pause

hdr "STAGE 7 - Perl log parser"
sudo ~/it-support-homelab/07-perl-log-parser/top_ips.pl -n 5 /var/log/apache2/labapp_access.log
echo -e "\nDone."
