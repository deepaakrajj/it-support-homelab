# Help Desk Tickets – Resolved

Real issues diagnosed and resolved while building this homelab, written in standard help desk format.

---

## TKT-001 – Web app returns HTTP 500
| Field | Detail |
|---|---|
| **Priority** | High (site down) |
| **Category** | Web server / Apache |
| **Reported** | Lab Equipment Checkout app shows "HTTP ERROR 500" |

**Diagnosis**
1. Confirmed services running: `systemctl is-active apache2 mysql` → active
2. Checked error log: `sudo tail /var/log/apache2/labapp_error.log`
3. Log showed `Failed to open stream: Permission denied` on `index.php`
4. `ls -l /var/www/labapp` → files `deepak:deepak`, mode `640` → Apache (`www-data`) cannot read

**Resolution**
```bash
sudo chgrp -R www-data /var/www/labapp
sudo chmod 2750 /var/www/labapp   # setgid: new files inherit www-data group
```
**Verification:** `curl -s -o /dev/null -w "%{http_code}" localhost` → `200`
**Prevention:** setgid on web root so future files get the correct group.

---

## TKT-002 – Sensitive file publicly reachable
| Field | Detail |
|---|---|
| **Priority** | Medium (security) |
| **Category** | Security / Apache |
| **Reported** | Log review showed `/db.php` returning HTTP 200 |

**Diagnosis:** Perl log analyzer on the Apache access log flagged `GET /db.php` → 200. Include files should never be served directly.

**Resolution:** Added to the Apache vhost:
```apache
<Files "db.php">
    Require all denied
</Files>
```
`sudo apache2ctl configtest && sudo systemctl reload apache2`
**Verification:** `/db.php` → `403`, app → `200`

---

## TKT-003 – User cannot run Docker commands
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Category** | Software / Docker on WSL2 |
| **Reported** | `permission denied ... unix:///var/run/docker.sock` |

**Diagnosis:** User not in `docker` group (`id -nG`). Docker Desktop WSL integration kept crashing after `wsl --shutdown`.

**Resolution**
1. Disabled Docker Desktop WSL integration; installed native engine: `sudo apt install docker.io docker-compose-v2`
2. `sudo usermod -aG docker $USER`
3. `newgrp` missing on Ubuntu 26.04 → fresh login shell: `exec su -l $USER`

**Verification:** `docker run --rm hello-world` → "Hello from Docker!"
**Note:** `docker` group is root-equivalent – grant only to admins.

---

## TKT-004 – Backup files "not found"
| Field | Detail |
|---|---|
| **Priority** | Low |
| **Category** | Linux / permissions |
| **Reported** | `zcat: /var/backups/labdb/labdb-*.sql.gz: No such file or directory` |

**Diagnosis:** Backup dir is `700 root` by design. The user's shell expands `*` before `sudo` runs, can't list the dir, so the glob stays literal.

**Resolution:** `sudo sh -c 'zcat /var/backups/labdb/labdb-*.sql.gz | head'`
**Lesson:** Permissions working as designed, not a bug.

---

## TKT-005 – MATLAB/Octave script fails to save plot
| Field | Detail |
|---|---|
| **Priority** | Low |
| **Category** | Math software |
| **Reported** | `print: rendering with fltk toolkit requires visible figure` |

**Diagnosis:** `octave-cli` has no GUI toolkit in WSL → falls back to FLTK → can't render headless.

**Resolution:** `octave --no-gui usage_forecast.m` (uses qt toolkit)
**Verification:** `forecast.png` created. libEGL/MESA warnings are WSL virtual-GPU noise.

---

## Ticket Handling Approach
1. **Acknowledge** – what the user sees, when it started, what changed
2. **Reproduce** – see the error yourself
3. **Check logs first** – Apache error log, `journalctl -u <service>`, Event Viewer on Windows
4. **Fix the cause, not the symptom** – e.g. setgid, never `chmod 777`
5. **Verify** with the user, document, close the ticket
