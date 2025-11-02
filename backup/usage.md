# Automate Wekan DB Backup & Restore (Windows)

These scripts automate the **backup** and **restore** of a Wekan instance running in **Docker** on Windows.
They are designed to work together and keep your backups organized with minimal setup.

## Project Structure

Your Wekan project folder should look like this:

```
WeKan/
│
├─ docker-compose.yml
├─ backup/
│  ├─ backup_wekan_log.vbs       ← creates backups automatically
│  ├─ load_wekan_backup.vbs      ← restores a backup
│  ├─ logs/
│  │   ├─ create_backup_log.txt
│  │   └─ load_backup_log.txt
│  ├─ backups/
│  │   ├─ dump_02_11_2025/
│  │   └─ dump_01_11_2025/
│  └─ toRestore/
│      └─ dump/   ← folder containing the dump you want to restore
```

> Both scripts automatically detect their paths based on their location inside the `backup` folder.
> No path configuration is required.

---

## 1. Creating Daily Backups

**Script:** `backup_wekan_log.vbs`

This script:

* Stops the Wekan container
* Dumps the MongoDB database from `wekan-db`
* Copies the dump locally inside `backup/backups/`
* Restarts the containers
* Logs all actions to `backup/logs/create_backup_log.txt`

### Manual execution

Double-click `backup_wekan_log.vbs` or run it with:

```bash
wscript backup_wekan_log.vbs
```

### Automatic daily backup (recommended)

Use **Windows Task Scheduler** to run this script every day automatically.

1. Open **Task Scheduler** → **Create Task**
2. Under **General**, give it a name (e.g., “Wekan Daily Backup”)
3. Under **Triggers**, click **New…** and set it to run **daily**
4. Under **Actions**, click **New…**, then:

   * Action: **Start a program**
   * Program/script:

     ```
     wscript.exe
     ```
   * Add arguments:

     ```
     "C:\<Path to script folder>\backup_wekan_log.vbs"
     ```
5. Save the task. The backup will now run automatically every day.

---

## 2. Restoring a Backup

**Script:** `load_wekan_backup.vbs`

This script:

* Stops the Wekan app container
* Replaces the current database with a selected dump
* Restores MongoDB data from that dump
* Restarts the app container
* Logs all actions to `backup/logs/load_backup_log.txt`

### Steps to restore

1. Identify the dump you want to restore (for example, `dump_02_11_2025`)
   from the `backup/backups/` folder.

2. Copy or move that folder’s **`dump`** subfolder into:

   ```
   WeKan\backup\toRestore\
   ```

   So you end up with:

   ```
   WeKan\backup\toRestore\dump
   ```

3. Run the script manually by double-clicking:

   ```
   load_wekan_backup.vbs
   ```

   or from the command line:

   ```bash
   wscript load_wekan_backup.vbs
   ```

4. The script will log its progress and any errors to:

   ```
   backup\logs\load_backup_log.txt
   ```

---

## Notes

* Both scripts must be kept inside the `WeKan\backup\` folder.
* The **Docker containers must be named** `wekan-app` and `wekan-db`.
  If you use different names, edit the script accordingly.
* Ensure Docker Desktop is running before executing either script.
* Log files are appended automatically; review them periodically.
