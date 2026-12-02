# Installing from scratch

Arch Linux + Hyprland, dual boot with Windows. Target layout:

| Disk | Size | Partitions | Used for |
| --- | --- | --- | --- |
| **ADATA LEGEND 900** (`nvme-ADATA_LEGEND_900_4N32226P48T6`) | 2 TB | 1 GiB EFI · rest **btrfs** | Arch Linux (`/`, `/home`, …) |
| **Samsung 980 PRO** (`nvme-Samsung_SSD_980_PRO_1TB_S5GXNF1TC01743A`) | 1 TB | Windows (~431 GiB, its own EFI) · **500 GiB ext4** | Windows · `/mnt/games` (Steam/Proton) |
| **Seagate HDD** (`ata-ST2000DM008-2UB102_WFL68T56`) | 2 TB | *kept as is*: NTFS "Shared Data" · ext4 "data" | `/mnt/shared` · `/mnt/data` |

> ⚠️ The NVMe names (`nvme0n1`/`nvme1n1`) can swap between boots. Every destructive
> command below uses `/dev/disk/by-id/…` paths. **Never** run a partitioning or
> `mkfs` command against the HDD (`ata-ST2000DM008…`); it holds your backup.

The order matters. Windows goes in first, while the ADATA has no EFI partition,
so Windows Setup can only put its bootloader on the Samsung. Arch then gets
its own EFI partition on the ADATA, and GRUB adds Windows to its menu through `os-prober`.

---

## 0. Before wiping anything

1. **Push the dotfiles** (this branch) to GitHub/GitLab, *and* copy the repo to the HDD:
   ```sh
   cd ~/.dotfiles && git push github reinstall && git push origin reinstall
   rsync -a ~/.dotfiles/ /mnt/data/backup/dotfiles/
   ```
2. **Back up home** to the HDD (`/mnt/data` has ~1.5 TB free; home is ~530 GB).
   Build outputs and caches are skipped because they can be regenerated:
   ```sh
   rsync -aHAX --info=progress2 \
     --exclude='.cache/' --exclude='target/' --exclude='node_modules/' \
     --exclude='.local/share/Trash/' --exclude='miniforge3/' --exclude='.rustup/' \
     ~/ /mnt/data/backup/home/
   sudo rsync -a /etc/ /mnt/data/backup/etc/          # for reference only
   pacman -Qqe > /mnt/data/backup/pkglist.txt          # what was installed
   ```
   Check these made it: `~/.ssh` (old keys, kept until the new ones are authorized everywhere),
   `~/.config/sops/age/` (see below), `~/Documents`, `~/Dev`,
   `~/Pictures/wallpapers/current.png` (hyprpaper and hyprlock use it), `~/obsidian`, `~/Zotero`.

   > **Keep the age key in the backup.** The home cluster is not set up on the new install,
   > but `~/.config/sops/age/keys.txt` is the only way to decrypt the sops secrets in
   > `home-cluster` and `home-infrastructure`. Copy it to a second place too (1Password, as a
   > document) so it survives the HDD. It is not restored. SSH and GPG keys are regenerated
   > on the new install (step 6).
3. **Games:** `/mnt/games` (ADATA, ~272 GB used) is wiped. Copy the Steam
   library to the HDD if you don't want to redownload it:
   `rsync -a --info=progress2 /mnt/games/ /mnt/data/backup/games/`
4. **Windows:** the current Windows partition (on the ADATA) is wiped too. Back up anything
   you need from it from inside Windows first.
5. Write the Arch ISO to a USB stick (<https://archlinux.org/download/>), and have
   a Windows 11 USB ready (Media Creation Tool).

## 1. Wipe both NVMe drives (from the Arch ISO)

Boot the Arch ISO (UEFI mode; Secure Boot stays off).

```sh
ls -l /dev/disk/by-id/ | grep -v part      # confirm the three disks
ADATA=/dev/disk/by-id/nvme-ADATA_LEGEND_900_4N32226P48T6
SAMSUNG=/dev/disk/by-id/nvme-Samsung_SSD_980_PRO_1TB_S5GXNF1TC01743A
sgdisk --zap-all "$ADATA"
sgdisk --zap-all "$SAMSUNG"
```

## 2. Install Windows on the Samsung

1. Boot the Windows USB. At *"Where do you want to install Windows?"*:
   - pick the **931.5 GB** disk (the Samsung), select its unallocated space → **New**
   - size: **441344 MB** (431 GiB) → *Apply*. Windows adds EFI, MSR and recovery partitions.
   - install into the new primary partition. **Leave the remaining ~500 GiB unallocated.**
   - do not touch the 1.8 TB HDD or the 1.9 TB ADATA.
2. After setup, inside Windows (admin terminal):
   ```bat
   powercfg /h off
   reg add "HKLM\System\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
   ```
   `powercfg /h off` disables hibernation and Fast Startup, which would otherwise keep the shared NTFS
   partition locked for Linux. The registry line makes Windows keep the clock in UTC, as Linux does.

## 3. Partition for Linux (Arch ISO again)

```sh
ADATA=/dev/disk/by-id/nvme-ADATA_LEGEND_900_4N32226P48T6
SAMSUNG=/dev/disk/by-id/nvme-Samsung_SSD_980_PRO_1TB_S5GXNF1TC01743A

# Samsung: games partition in the space Windows left free
sgdisk -n 0:0:0 -t 0:8300 -c 0:games "$SAMSUNG"
partprobe; sgdisk -p "$SAMSUNG"            # note the new partition number, e.g. 5
mkfs.ext4 -L games "$SAMSUNG-part5"        # ← use the number printed above

# ADATA: EFI + btrfs
sgdisk -n 1:0:+1G -t 1:ef00 -c 1:EFI -n 2:0:0 -t 2:8300 -c 2:arch "$ADATA"
partprobe
mkfs.fat -F32 -n EFI "$ADATA-part1"
mkfs.btrfs -L arch "$ADATA-part2"
```

### btrfs subvolumes

Only `@` (the system) is snapshotted. Everything that changes often or is large
gets its own subvolume, so it stays out of snapshots: `/home` (cargo `target/`
dirs), logs, caches, Docker.

```sh
mount "$ADATA-part2" /mnt
for sv in @ @home @log @cache @snapshots @docker; do btrfs subvolume create /mnt/$sv; done
umount /mnt

o=noatime,compress=zstd:1
mount -o $o,subvol=@ "$ADATA-part2" /mnt
mount --mkdir -o $o,subvol=@home      "$ADATA-part2" /mnt/home
mount --mkdir -o $o,subvol=@log       "$ADATA-part2" /mnt/var/log
mount --mkdir -o $o,subvol=@cache     "$ADATA-part2" /mnt/var/cache
mount --mkdir -o $o,subvol=@snapshots "$ADATA-part2" /mnt/.snapshots
mount --mkdir -o $o,subvol=@docker    "$ADATA-part2" /mnt/var/lib/docker
mount --mkdir "$ADATA-part1" /mnt/efi                # EFI; kernels stay in /boot on btrfs
mount --mkdir "$SAMSUNG-part5" /mnt/mnt/games
```

`/boot` stays on the btrfs root, so kernels and modules are snapshotted together. That
keeps a snapshot booted from GRUB consistent.

## 4. Base system

```sh
reflector --country Germany,Poland --latest 10 --sort rate --save /etc/pacman.d/mirrorlist
pacstrap -K /mnt base base-devel linux linux-headers linux-firmware intel-ucode \
  btrfs-progs dosfstools ntfs-3g grub efibootmgr os-prober grub-btrfs inotify-tools \
  snapper snap-pac zram-generator nvidia-open nvidia-utils \
  networkmanager sudo zsh git stow neovim
genfstab -U /mnt >> /mnt/etc/fstab
```

Add the HDD to `/mnt/etc/fstab`. These UUIDs are the existing partitions, unchanged:

```fstab
UUID=2CF4E53CF4E50942                     /mnt/shared  ntfs3  defaults,uid=1000,gid=1000,umask=022,nofail  0 0
UUID=b19682b1-da96-42b0-965e-ac7f0281a242 /mnt/data    ext4   defaults,noatime,nofail                     0 2
```

Then check the generated lines: the btrfs entries should read
`rw,noatime,compress=zstd:1,…,subvol=/@…`, and `/mnt/games` should be ext4 with `noatime`
(add it if missing). `nofail` keeps boot working if the HDD dies.

## 5. Configure (chroot)

```sh
arch-chroot /mnt
ln -sf /usr/share/zoneinfo/Europe/Berlin /etc/localtime && hwclock --systohc
sed -i 's/^#en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen && locale-gen
echo LANG=en_US.UTF-8 > /etc/locale.conf
echo desktop-linux > /etc/hostname
passwd                                              # root password
useradd -m -G wheel -s /bin/zsh sobczal && passwd sobczal
EDITOR=nvim visudo                                  # uncomment: %wheel ALL=(ALL:ALL) ALL
```

### Dotfiles and system files

Copy the repo from the HDD backup (no SSH keys are needed yet):

```sh
mount --mkdir /dev/disk/by-uuid/b19682b1-da96-42b0-965e-ac7f0281a242 /mnt/data
cp -a /mnt/data/backup/dotfiles /home/sobczal/.dotfiles
chown -R sobczal:sobczal /home/sobczal/.dotfiles
cd /home/sobczal/.dotfiles && git checkout reinstall    # until it is merged into main
cp -r system/etc/{mkinitcpio.conf.d,modprobe.d,sysctl.d} /etc/
cp system/etc/systemd/zram-generator.conf /etc/systemd/
mkinitcpio -P
```

### Bootloader (GRUB, with Windows and snapshot entries)

In `/etc/default/grub` set:

```sh
GRUB_CMDLINE_LINUX_DEFAULT="loglevel=3 quiet nvidia_drm.modeset=1 nvidia_drm.fbdev=1"
GRUB_DISABLE_OS_PROBER=false
```

```sh
grub-install --target=x86_64-efi --efi-directory=/efi --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg      # should print "Found Windows Boot Manager"
```

If Windows is not found, finish the install anyway, then run `sudo grub-mkconfig -o
/boot/grub/grub.cfg` again after the first boot (os-prober needs the Samsung EFI
partition to be readable, and that sometimes fails inside the ISO's chroot).

### Snapper

`create-config` wants to create `/.snapshots` itself, so let it, then replace it with the `@snapshots` subvolume:

```sh
umount /.snapshots && rmdir /.snapshots
snapper --no-dbus -c root create-config /
btrfs subvolume delete /.snapshots
mkdir /.snapshots && mount -a && chmod 750 /.snapshots
cp system/etc/snapper/configs/root /etc/snapper/configs/root
```

```sh
systemctl enable NetworkManager
exit; umount -R /mnt; reboot
```

In the firmware boot menu, put **GRUB** (on the ADATA) first.

## 6. First boot: bootstrap

Log in on the text console as `sobczal`, then:

```sh
nmtui                                             # only if you need Wi-Fi
cd ~/.dotfiles && ./bootstrap.sh                  # ./bootstrap.sh --help for options
reboot
```

`bootstrap.sh` installs every package in `packages/` (official + AUR via paru), links the
dotfiles with stow, installs `system/etc` files, enables services, and sets the shell and GTK theme.
See [README.md](README.md) for what each piece is.

After the reboot, **tuigreet** shows up on tty1. Log in and Hyprland starts through uwsm.

### New SSH and GPG keys

After logging into Hyprland:

```sh
# SSH: one personal key; ssh-agent.socket is already running
ssh-keygen -t ed25519 -C "sobczal@desktop-linux" -f ~/.ssh/id_ed25519
cp /mnt/data/backup/home/.ssh/config ~/.ssh/config          # host aliases
nvim ~/.ssh/config     # drop the cluster-rpi-* / ansible-cluster-rpi-* blocks (home cluster not used)
ssh-add ~/.ssh/id_ed25519

# GPG (optional: commit signing)
gpg --quick-generate-key "Łukasz Sobczak <81999946+sobczal2@users.noreply.github.com>" ed25519 sign 2y
```

Register the new public key **before** removing any old one:

1. GitHub and GitLab: `gh auth login` (pick SSH and upload `~/.ssh/id_ed25519.pub`), and the GitLab web UI.
   Test with `ssh -T git@github.com` and `ssh -T git@gitlab.com`.
2. Thesis VMs: add the new key to their `authorized_keys` (or keep `thesis-vms` until they are retired).
3. Once everything works with the new key, remove the old public keys from GitHub/GitLab
   and the VMs, then delete `/mnt/data/backup/home/.ssh`.

To sign commits with the GPG key: `git config --global user.signingkey <KEYID>` and
`git config --global commit.gpgsign true` (put these in `~/.gitconfig.local` or the repo's `git/.gitconfig`),
then upload `gpg --armor --export <KEYID>` to GitHub/GitLab.


## 7. Restore data

```sh
rsync -aHAX --info=progress2 /mnt/data/backup/home/{Dev,Documents,Pictures,obsidian,Zotero} ~/
mkdir -p ~/Pictures/wallpapers   # hyprpaper/hyprlock need ~/Pictures/wallpapers/current.png
sudo chown -R sobczal:sobczal /mnt/games
rsync -a --info=progress2 /mnt/data/backup/games/ /mnt/games/    # if you backed up Steam
```

Steam → Settings → Storage → add `/mnt/games/SteamLibrary` (or wherever the library ended up).
For a Proton game: Properties → Compatibility. For gamemode and the FPS overlay, use the launch options
`gamemoderun mangohud %command%`.

Sign in to 1Password, Chrome, Spotify, JetBrains Toolbox and Discord. Git HTTPS tokens now go to
the GNOME keyring (`credential.helper = libsecret`) instead of `~/.git-credentials`.

## 8. Checks

```sh
hyprctl configerrors                               # empty
~/.config/hypr/scripts/check_config.sh             # all OK
systemctl --user --failed; systemctl --failed      # nothing failed
swapon --show                                      # /dev/zram0
snapper list                                       # snapshots appear after pacman runs
findmnt -t btrfs,ext4,ntfs3                        # /, /home, /mnt/games, /mnt/data, /mnt/shared
hyprctl -j monitors | jq '.[] | {name, refreshRate, vrr}'   # 239.95 and 180.08 Hz
```

Then reboot once more and pick **Windows Boot Manager** in GRUB to confirm dual boot works.

## Recovering from a bad update

Every `pacman` transaction takes a pre/post snapshot (snap-pac). If the system breaks:

1. Reboot → GRUB → **Arch Linux snapshots** → pick the snapshot from before the update.
   It boots read-only, with an overlay (grub-btrfs-overlayfs).
2. Make that snapshot the new root permanently, from the booted snapshot or the ISO:
   ```sh
   sudo mount -o subvolid=5 /dev/disk/by-label/arch /mnt
   sudo mv /mnt/@ /mnt/@.broken
   sudo btrfs subvolume snapshot /mnt/@snapshots/<N>/snapshot /mnt/@
   sudo umount /mnt && reboot
   ```
   Later, delete `@.broken` with `sudo btrfs subvolume delete`.
