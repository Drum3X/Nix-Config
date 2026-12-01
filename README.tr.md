# Nix-Config

[English](README.md) | **Türkçe**

Drum3X'in NixOS config'i: **KDE Plasma 6** masaüstü ve **SDDM**, Home Manager
NixOS modülü olarak, tek bir `nixos-rebuild switch` ile uygulanır.

- Tema, fontlar, ikonlar ve uygulamalar (Konsole, Dolphin, Kate, Ark, Gwenview,
  Okular, Spectacle, Elisa) Plasma'nın varsayılanlarıdır.
- Kısayollar, sanal masaüstleri, klavye düzenleri ve duvar kağıdı slayt
  gösterisi config'ten,
  [plasma-manager](https://github.com/nix-community/plasma-manager) ile
  ayarlanır. Geri kalan her şey Sistem Ayarları'ndan değiştirilir.
- Kodlama ajanları (Claude Code, Claude Desktop, Antigravity Hub, Hermes Agent)
  [llm-agents.nix](https://github.com/numtide/llm-agents.nix)'ten gelir.
- [F-Dpi](https://github.com/Drum3X/F-DPI) (sing-box proxy ve zapret DPI
  bypass) kendi flake'inden gelir.
- Eski ShojiWM + Quickshell (Hyalo) masaüstü artık
  [Drum3X/Hyalo-Shell](https://github.com/Drum3X/Hyalo-Shell) reposunda.

## Yapı

```
flake.nix               inputs, nixosConfigurations.nitro
lib/                    mkHost: nixosSystem + disko + home-manager
hosts/nitro/            donanım, disko (btrfs), my.* seçenekleri
modules/nixos/          sistem modülleri (core, hardware, desktop, network, dev)
modules/home/           Home Manager modülleri (desktop, theme, apps, terminal)
overlays/               pkgs.llm-agents, paket ayarları
users/drum3x/           kullanıcı hesabı + home.nix
justfile                kısa komutlar (`just` listeler)
AGENTS.md               kodlama ajanları için kurallar (CLAUDE.md içe aktarır)
```

Host'a özel her şey `hosts/nitro/default.nix` içindeki `my.*` seçenekleriyle
ayarlanır (`modules/nixos/options.nix`).

## Kurulum

NixOS kurulum ISO'sundan:

```bash
sudo -i
nix-shell -p git
git clone https://github.com/drum3x/nix-config /tmp/nix-config
cd /tmp/nix-config
```

Donanımı karşılaştır (initrd modülleri `hosts/nitro/hardware.nix` ile aynı mı):

```bash
nixos-generate-config --no-filesystems --show-hardware-config
```

**Diski formatla. Bu komut `hosts/nitro/disko.nix` içinde adı yazan KIOXIA
NVMe diskini tamamen siler** (`ls -l /dev/disk/by-id/` ile kontrol et). Windows ayrı
diskte olmalı:

```bash
nix --experimental-features "nix-command flakes" run github:nix-community/disko -- --mode destroy,format,mount hosts/nitro/disko.nix
```

Kurulum ISO'su imzalı değil: kurmadan önce firmware'de Secure Boot'u kapat, ilk
açılıştan sonra tekrar aç. Açılış dosyaları `hosts/nitro/secureboot`'taki
anahtarlarla imzalanır; firmware'e yüklü olanlar bunlar, başka bir şey gerekmez.

Kur ve şifreyi belirle:

```bash
nixos-install --flake .#nitro
nixos-enter --root /mnt -c 'passwd drum3x'
```

Açılıştan sonra repo'yu kalıcı yerine taşı (`my.flakePath`):

```bash
git clone https://github.com/drum3x/nix-config ~/Config
sudo nixos-rebuild switch --flake ~/Config#nitro
```

`bootctl status` `Secure Boot: enabled (user)` göstermeli. Windows systemd-boot
menüsünde yok: firmware'in boot menüsünden (F12) açılır. Firmware systemd-boot'u
bulamazsa girişini ekle:

```bash
sudo efibootmgr --create --disk /dev/disk/by-id/nvme-BG6_KIOXIA_512GB_ZE3CTETUZ2G1 --part 1 --label "Linux Boot Manager" --loader '\EFI\systemd\systemd-bootx64.efi'
```

Yalnızca firmware anahtarları kaybettiyse (BIOS sıfırlaması Acer'ınkileri geri
getirir): "Erase all Secure Boot Settings" ile Setup Mode'a geç (Supervisor
Password ister) ve Secure Boot'u kapalı bırak, çünkü anahtarlar boşken açmak
Acer'ınkileri geri yükler; sonra `sudo sbctl enroll-keys --microsoft` çalıştır,
dbx'i `fwupdmgr update` ile güncelle ve Secure Boot'u aç.

Sonrasında `nh os switch` (repoda `just switch`) aynı işi yapar ve uygulamadan önce paket
farkını gösterir. `just` diğer komutları listeler (diff, test, up, check).

## Notlar

- NVIDIA hibrit: masaüstü Intel iGPU'da çalışır. Bir programı dGPU'da açmak için
  `nvidia-offload <komut>`.
- Duvar kağıtları repoda değil (yaklaşık 60 MB). Slayt gösterisi
  `~/Pictures/Wallpapers` klasörünü okur; yeni bir makinede bu klasörü elle
  kopyalaman gerekir.
