#!/bin/bash
# example script backing up your immich data with restic
set -e

SCRIPT_DIR="$(realpath "$(dirname "$0")")"


# the critical password for decrypting your backups
export RESTIC_PASSWORD="CHANGE_ME"
# update to match the parent dir of UPLOAD_LOCATION in your .env
export IMMICH_DIR=/CHANGE_ME/path/to/your/immich/

# location to ship backups to
# https://restic.readthedocs.io/en/latest/030_preparing_a_new_repo.html
export RESTIC_REPOSITORY="CHANGE_ME"
# for example:
#export RESTIC_REPOSITORY="/mnt/my-ssd/immich"           # example external SSD
#export RESTIC_REPOSITORY="my-server:/mnt/my-ssd/immich" # example remote server

# example: for an AWS S3 backup create a bucket and access keys and place below
# (replace us-east-1 with the region containing your bucket)
#export RESTIC_REPOSITORY="s3:s3.us-east-1.amazonaws.com/YOUR_BUCKET_NAME/optional/prefix/here"
#export AWS_ACCESS_KEY_ID="CHANGE_ME"
#export AWS_SECRET_ACCESS_KEY="CHNAGE_ME"


main() {
  # take a backup, excluding the live DB and caches which are reproducible upon restore
  # (will backup the the latest daily snpahots)
  restic backup "$IMMICH_DIR" --exclude "postgres/" --exclude ".immich" --exclude "library/thumbs/" --exclude "library/encoded-video/" "$@"

  # view backups
  restic snapshots
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
