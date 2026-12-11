# Rooting notes (Redmi K20 Pro)

The offline FM engine needs root. The phone runs Evolution X 12.4 (Android 17) with Magisk 31.1.

The boot images used here are not stored in the repository (each is 134 MB). To undo root, flash the
original boot image of your own ROM build:

    fastboot flash boot ORIGINAL-boot-<build>.img

Magisk keeps the untouched original at `/data/magisk_backup_<sha1>/boot.img.gz` on the phone.
