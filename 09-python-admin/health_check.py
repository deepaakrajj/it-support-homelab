#!/usr/bin/env python3
"""
health_check.py - Linux server health check for the lab LAMP stack.

Checks: systemd services, web app HTTP status, disk + memory usage,
and how old the newest MySQL backup is.
Exit code 0 = all OK, 1 = at least one problem (useful for cron/monitoring).

Usage:  sudo python3 health_check.py          # human-readable report
        sudo python3 health_check.py --json   # JSON output for other tools
"""
import argparse            # parse command-line options like --json
import json                # print results as JSON
import shutil              # disk usage
import subprocess          # run system commands (systemctl)
import time                # current time, for backup age
import urllib.request      # make HTTP requests to the web app
from pathlib import Path   # work with file paths

# ---- Settings (change these per server) ----
SERVICES    = ["apache2", "mysql", "docker", "cron"]
URLS        = ["http://localhost/", "http://localhost:8080/", "http://127.0.0.1:3000/api/health"]
BACKUP_DIR  = Path("/var/backups/labdb")
DISK_WARN   = 85      # warn if disk usage % is at or above this
MEM_WARN    = 90      # warn if memory usage % is at or above this
BACKUP_MAX_HOURS = 26 # daily backup + 2h grace period


def check_service(name):
    """Return True if a systemd service is active."""
    result = subprocess.run(["systemctl", "is-active", "--quiet", name])
    return result.returncode == 0          # 0 means "active"


def check_url(url):
    """Return the HTTP status code, or None if the site is unreachable."""
    try:
        with urllib.request.urlopen(url, timeout=5) as resp:
            return resp.status
    except Exception:
        return None


def disk_percent(path="/"):
    """Return disk usage % for a mount point."""
    usage = shutil.disk_usage(path)
    return round(usage.used / usage.total * 100, 1)


def memory_percent():
    """Read /proc/meminfo and return memory usage %."""
    info = {}
    for line in Path("/proc/meminfo").read_text().splitlines():
        key, value = line.split(":")
        info[key] = int(value.split()[0])  # values are in kB
    used = info["MemTotal"] - info["MemAvailable"]
    return round(used / info["MemTotal"] * 100, 1)


def newest_backup_age_hours():
    """Return age in hours of the newest backup, or None if none found."""
    try:
        backups = list(BACKUP_DIR.glob("labdb-*.sql.gz"))
    except PermissionError:
        return "no-permission"             # needs sudo (dir is root-only)
    if not backups:
        return None
    newest = max(backups, key=lambda p: p.stat().st_mtime)
    return round((time.time() - newest.stat().st_mtime) / 3600, 1)


def main():
    parser = argparse.ArgumentParser(description="Lab server health check")
    parser.add_argument("--json", action="store_true", help="output JSON")
    args = parser.parse_args()

    results, problems = {}, []

    # 1. Services
    results["services"] = {s: check_service(s) for s in SERVICES}
    problems += [f"service {s} is down" for s, ok in results["services"].items() if not ok]

    # 2. Web endpoints
    results["urls"] = {u: check_url(u) for u in URLS}
    problems += [f"{u} returned {c}" for u, c in results["urls"].items() if c != 200]

    # 3. Disk + memory
    results["disk_percent"] = disk_percent()
    results["memory_percent"] = memory_percent()
    if results["disk_percent"] >= DISK_WARN:
        problems.append(f"disk at {results['disk_percent']}%")
    if results["memory_percent"] >= MEM_WARN:
        problems.append(f"memory at {results['memory_percent']}%")

    # 4. Backup freshness
    age = newest_backup_age_hours()
    results["backup_age_hours"] = age
    if age == "no-permission":
        problems.append("cannot read backup dir (run with sudo)")
    elif age is None:
        problems.append("no backups found")
    elif age > BACKUP_MAX_HOURS:
        problems.append(f"newest backup is {age}h old")

    results["status"] = "OK" if not problems else "PROBLEM"
    results["problems"] = problems

    # ---- Output ----
    if args.json:
        print(json.dumps(results, indent=2))
    else:
        print("=== Lab Server Health Check ===")
        for s, ok in results["services"].items():
            print(f"  [{'OK' if ok else 'FAIL'}] service {s}")
        for u, c in results["urls"].items():
            print(f"  [{'OK' if c == 200 else 'FAIL'}] {u} -> {c}")
        print(f"  Disk: {results['disk_percent']}%   Memory: {results['memory_percent']}%")
        print(f"  Newest backup age: {age} hours")
        print(f"\nSTATUS: {results['status']}")
        for p in problems:
            print(f"  - {p}")

    raise SystemExit(0 if not problems else 1)  # exit code for cron/monitoring


if __name__ == "__main__":
    main()
