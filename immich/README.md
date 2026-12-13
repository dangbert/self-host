# Immich

https://immich.app/ is a great open source tool for self-hosting and accessing your photos and videos.  See https://demo.immich.app to try a demo and see if it might be right for you. Then proceed below to set up your own instance.

## Setup

````bash
# initial setup
git clone https://github.com/dangbert/self-host.git && cd self-host/immich
cp example.env .env
````

Now edit [.env](./.env) as needed (at least set `UPLOAD_LOCATION` and `DB_DATA_LOCATION`)

Launch site locally:

````bash
docker compose up -d

# inspect running processes as desired
docker compose ps
docker compose logs -f

# if you ever change .env or docker-compose.yml relaunch like so:
docker compose down && docker compose up -d
````

Now visit http://localhost:2283 and create your initial admin account. Afterwards you may set `IMMICH_ALLOW_SETUP=false` in your .env (and restart) for [extra security](https://github.com/immich-app/immich/releases/tag/v2.5.0).

### Production Use

For production use, consider also buying a domain, running Nginx in front of your Immich instance, and configuring a firewall. If you don't want it to be publicly accessible, you can also run your own VPN like https://netbird.io for additional security.

If you'd like a guide on exposing Immich via Nginx (with Letsencrypt for HTTPS) just let Dan know.

## Upgrading Immich

Consider taking a backup first if you want to be careful.

1. Find the latest release here https://github.com/immich-app/immich/releases

2. Bump `IMMICH_VERSION` in your [.env](./.env) file accordingly. Also consider reading the releases notes between your previous version at the latest in case there are any special considerations.

3. relaunch: `docker compose up -d`


## Backups

Immich automatically makes daily DB backups for you https://docs.immich.app/administration/backup-and-restore/ (which does NOT backup your media assets).
* These are stored on your same machine, just see your `immich/library/backups` directory (depends on your `UPLOAD_LOCATION`)
* You can also [manually trigger a DB backup](https://docs.immich.app/administration/backup-and-restore/#creating-a-backup).

Note: backups are your responsibility, consider following the ["3-2-1 Backup strategy"](https://en.wikipedia.org/wiki/Glossary_of_backup_terms).

For backing up your images/videos and DB to an offsite and/or local location consider using [restic](https://restic.net/#installation) which manages *incremental*, encrypted backups to your location of choice.

### Restic Example

First edit or fork ./example.backup.sh to set your encryption password, immich directory, and backup location. Carefully backup your encryption password (off your server) as well)! If your server disappears your goal is to be able to restore.


NOTE: consider [manually triggering a DB dump](https://docs.immich.app/administration/backup-and-restore/#creating-a-backup) just before taking a restic snapshot below. Otherwise the database portion of your backup may be up to 24 hours old.

````bash
# take a backup
bash ./example.backup.sh

# view backups
source example.backup.sh
restic snapshots

# list files in the latest backup
restic ls latest

# diff backups by ID
restic diff <snapshot1> <snapshot2>
````

#### Restoring From a Backup

NOTE: It's a good idea to test this proccess before you need it in case there are any gaps.

````bash
source example.backup.sh

# restore a backup into a local directory
restic restore --target /CHANGE_ME/immich <snapshot_id>
````

* Then ensure your .env file points to this directory and relaunch immich with `docker compose down && docker compose up -d`.

* restore your DB [as documented here](https://docs.immich.app/administration/backup-and-restore/#restoring-a-database-backup)

---

## Future Work
* consider running Immich in [rootless mode](docker-compose.rootless.yml)

* optionally pin docker image manifest hashes

