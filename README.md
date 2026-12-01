# Nix-Config

**English** | [Türkçe](README.tr.md)

Drum3X's NixOS config: a **KDE Plasma 6** desktop with **SDDM**, and Home
Manager as a NixOS module, applied with a single `nixos-rebuild switch`.

- Theme, fonts, icons and apps (Konsole, Dolphin, Kate, Ark, Gwenview, Okular,
  Spectacle, Elisa) are Plasma's defaults.
- Shortcuts, virtual desktops, keyboard layouts and the wallpaper slideshow are
  set from the config through
  [plasma-manager](https://github.com/nix-community/plasma-manager).
  Everything else is changed in System Settings.
- Coding agents (Claude Code, Claude Desktop, Antigravity Hub, Hermes Agent) come from
  [llm-agents.nix](https://github.com/numtide/llm-agents.nix).
- [F-Dpi](https://github.com/Drum3X/F-DPI), a sing-box proxy and zapret DPI
  bypass, comes from its own flake.
- The old ShojiWM + Quickshell (Hyalo) desktop now lives in
  [Drum3X/Hyalo-Shell](https://github.com/Drum3X/Hyalo-Shell).

## Layout

```
flake.nix               inputs, nixosConfigurations.nitro
lib/                    mkHost: nixosSystem + disko + home-manager
hosts/nitro/            hardware, disko (btrfs), my.* options
modules/nixos/          system modules (core, hardware, desktop, network, dev)
modules/home/           Home Manager modules (desktop, theme, apps, terminal)
overlays/               pkgs.llm-agents, package tweaks
users/drum3x/           user account + home.nix
justfile                short commands (`just` lists them)
AGENTS.md               rules for coding agents (CLAUDE.md imports it)
```

Everything host-specific is set through the `my.*` options in
`hosts/nitro/default.nix` (`modules/nixos/options.nix`).

## Install

From the NixOS installer ISO:

```bash
sudo -i
nix-shell -p git
git clone https://github.com/drum3x/nix-config /tmp/nix-config
cd /tmp/nix-config
```

Compare the hardware (are the initrd modules the same as in
`hosts/nitro/hardware.nix`?):

```bash
nixos-generate-config --no-filesystems --show-hardware-config
```

**Format the disk. This wipes the KIOXIA NVMe named in `hosts/nitro/disko.nix`
completely** (check it with `ls -l /dev/disk/by-id/`). Windows must be on
another disk:

```bash
nix --experimental-features "nix-command flakes" run github:nix-community/disko -- --mode destroy,format,mount hosts/nitro/disko.nix
```

Secure Boot (lanzaboote) signs the boot files at install time, so the keys
must be in place first. The installer ISO is not signed: turn Secure Boot off
in the firmware until the end. If you have a backup of `/var/lib/sbctl` (the
keys already enrolled in the firmware), copy it back; otherwise create new
keys and enroll them again after the first boot:

```bash
mkdir -p /mnt/var/lib && cp -a /path/to/backup/sbctl /mnt/var/lib/
# or
nix run nixpkgs#sbctl -- create-keys --disable-landlock -e /mnt/var/lib/sbctl/keys -d /mnt/var/lib/sbctl/GUID
```

If Windows was reinstalled too, its ESP has a new PARTUUID: put it in
`my.boot.windowsEsp` (`lsblk -o NAME,PARTUUID`), or Windows is missing from the
boot menu.

Install and set the password:

```bash
nixos-install --flake .#nitro
nixos-enter --root /mnt -c 'passwd drum3x'
```

After the first boot, move the repo to its permanent place (`my.flakePath`):

```bash
git clone https://github.com/drum3x/nix-config ~/Config
sudo nixos-rebuild switch --flake ~/Config#nitro
```

Firmware entry for the boot menu: it is not created on the switch from GRUB,
and nixos-install may leave it out too (check with `efibootmgr`):

```bash
sudo efibootmgr --create --disk /dev/disk/by-id/nvme-BG6_KIOXIA_512GB_ZE3CTETUZ2G1 --part 1 --label "Linux Boot Manager" --loader '\EFI\systemd\systemd-bootx64.efi'
```

With new keys, enroll them: put the firmware in Setup Mode (Acer: set a
Supervisor Password, then "Erase all Secure Boot Settings"), then run
`sudo sbctl enroll-keys --microsoft` and `fwupdmgr update` (the erase also clears
the dbx), and turn Secure Boot on. `bootctl status` shows `enabled (user)`.

From then on, `nh os switch` (or `just switch` in the repo) does the same and shows the package
diff before activating. `just` lists the other commands (diff, test, up, check).

## Notes

- NVIDIA hybrid: the desktop runs on the Intel iGPU. To run a program on the
  dGPU, use `nvidia-offload <command>`.
- The wallpapers are not in the repo (about 60 MB). The slideshow reads
  `~/Pictures/Wallpapers`, which has to be copied over by hand on a new machine.
