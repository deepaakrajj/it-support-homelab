# KB: Set Up ASU Email (Microsoft 365 / Outlook)

**Audience:** SoMSS faculty, staff, student workers
**Applies to:** Windows, macOS, iPhone/iPad, Android, web
**Reference:** SoMSS Outlook 365 guide (math.asu.edu/resources/computing-resources/O365) – always confirm against the current ASU Service Center article before a user session.

---

## Before You Start (checklist)
- [ ] User knows their **ASURITE ID** and password
- [ ] **Duo MFA** is enrolled and their phone is with them
- [ ] Device OS and Outlook are up to date
- [ ] Confirm account type: faculty/staff/student worker vs. student

## Account Details
| Setting | Value |
|---|---|
| Email | `ASURITE@asu.edu` |
| Sign-in username (if prompted) | `ASURITE@asurite.asu.edu` |
| Password | ASURITE password |
| Server (manual setup only) | `outlook.office365.com` |
| Domain (manual setup only) | `asurite` |
| MFA | Duo push / passcode |

---

## 1. Web (fastest – use to confirm the account works first)
1. Open **outlook.office365.com** (or MyApps → Microsoft 365)
2. Sign in with ASU credentials → approve **Duo**
3. If web works but a device doesn't → problem is the device/app, not the account

## 2. Outlook for Windows (Microsoft 365 desktop)
1. Open Outlook → **File → Add Account** (or the first-run wizard)
2. Enter `ASURITE@asu.edu` → **Connect**
3. If the login window asks again, use `ASURITE@asurite.asu.edu` + password
4. Approve **Duo** → select "Remember me"
5. Wait for the mailbox to sync (first sync can take several minutes)
- Do **not** choose manual server settings unless autodiscover fails

## 3. Outlook for Mac
1. Open Outlook → **Outlook → Settings → Accounts → +**
2. Enter `ASURITE@asu.edu` → Continue → sign in → **Duo**
3. Allow Keychain access if prompted

## 4. iPhone / iPad
**Recommended:** Microsoft **Outlook** app (App Store) → Add Account → `ASURITE@asu.edu` → sign in → Duo
**Native Mail app (manual):** Settings → Mail → Accounts → Add Account → **Exchange**
| Field | Value |
|---|---|
| Email | `ASURITE@asu.edu` |
| Server | `outlook.office365.com` |
| Domain | `ASURITE` |
| Username | `ASURITE@asurite.asu.edu` |

## 5. Android
**Recommended:** Microsoft **Outlook** app (Play Store) → Add Account → `ASURITE@asurite.asu.edu` → password → Duo

---

## Troubleshooting
| Symptom | Likely Cause | Fix |
|---|---|---|
| Password keeps prompting | Wrong username format | Use `ASURITE@asurite.asu.edu` |
| No Duo push | Phone changed / Duo not enrolled | Use passcode; re-enroll Duo via ASU |
| Works on web, not desktop | Cached old profile | Outlook: remove account, re-add; Windows: clear Credential Manager entries for Office |
| Mail stuck / not syncing | Old Outlook profile from on-prem Exchange | Create new Outlook profile (Control Panel → Mail → Show Profiles → Add) |
| Mobile can't connect | Native app blocked/old settings | Switch to Outlook mobile app |
| Locked out | Too many bad passwords | Wait / reset ASURITE password, then retry |
| Account doesn't exist | New hire not provisioned yet | Escalate to ASU Service Center |

## Escalate to ASU Service Center when
- Account not provisioned / mailbox missing
- License issues (no Microsoft 365 apps)
- Duo device lost and user can't self-recover
- Shared/departmental mailbox access requests

## Security Reminders for Users
- Never share ASURITE password or approve a Duo push you didn't start
- Report phishing using Outlook's **Report** button
- Lock devices with a PIN/biometrics before adding ASU email
