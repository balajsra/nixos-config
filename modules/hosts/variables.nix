{ lib, ... }:

{
  flake.nixosModules.variables = {
    options = {
      storage = {
        lvm-luks-btrfs = {
          enable = lib.mkEnableOption "LVM on LUKS on BTRFS Layout";

          osDisks = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ "/dev/sda" ];
            description = "List of disks to partition";
          };

          swapSize = lib.mkOption {
            type = lib.types.str;
            default = "8G";
            description = "Size of the swap file";
          };
        };
      };

      features = {
        boot = {
          plymouth.enable = lib.mkEnableOption "Plymouth Boot Animation";
          grub-luks-btrfs.enable = lib.mkEnableOption "GRUB with LUKS and BTRFS support";
          kernel = lib.mkOption {
            type = lib.types.enum [
              "vanilla-stable"
              "vanilla-latest"
              "liqorix-latest"
              "xanmod-stable"
              "xanmod-latest"
              "zen-latest"
            ];
            default = "vanilla-stable";
            description = "Which kernel package to use";
          };
        };

        display-manager = lib.mkOption {
          type = lib.types.enum [
            "gdm"
            "greetd"
            "dux-greeter"
          ];
          default = "gdm";
          description = "Which display manager to enable for this host";
        };

        desktop-environment = lib.mkOption {
          type = lib.types.enum [
            "gnome"
            "mango"
          ];
          default = "gnome";
          description = "Which desktop environment to enable for this host";
        };

        display = {
          kanshi = {
            enable = lib.mkEnableOption "Kanshi output autoconfiguration daemon";
            profiles = lib.mkOption {
              type = with lib.types; listOf attrs;
              default = [ ];
              description = "Per-host Kanshi profile configuration list";
            };
          };
        };

        terminal = {
          bash.enable = lib.mkEnableOption "Enable bash shell";
          fish.enable = lib.mkEnableOption "Enable fish shell";
          tmux.enable = lib.mkEnableOption "Enable Tmux Terminal Multiplexer";
          emulator = lib.mkOption {
            type = lib.types.enum [
              "ghostty"
            ];
            default = "ghostty";
            description = "Which terminal emulator to enable for this host";
          };
        };

        editor = {
          vscode.enable = lib.mkEnableOption "Enable Visual Studio Code";
          zed.enable = lib.mkEnableOption "Enable Zed";
          vim.enable = lib.mkEnableOption "Enable Vim";
          nano.enable = lib.mkEnableOption "Enable Nano";

          gui = lib.mkOption {
            type = lib.types.enum [
              "code" # Visual Studio Code
              "zed"
            ];
            default = "code";
            description = "Default GUI editor";
          };

          terminal = lib.mkOption {
            type = lib.types.enum [
              "vim"
              "nano"
            ];
            default = "vim";
            description = "Default terminal editor";
          };
        };

        browser = {
          zen.enable = lib.mkEnableOption "Enable Zen Browser";
          default = lib.mkOption {
            type = lib.types.enum [
              "zen"
            ];
            default = "zen";
            description = "Default Web Browser";
          };
        };

        office = {
          drawy.enable = lib.mkEnableOption "Enable Drawy Infinite Whiteboard";
          freecad.enable = lib.mkEnableOption "Enable FreeCAD";
          gnucash.enable = lib.mkEnableOption "Enable GNUCash";
          libreoffice.enable = lib.mkEnableOption "Enable Libre Office";
          obsidian.enable = lib.mkEnableOption "Enable Obsidian";
          okular.enable = lib.mkEnableOption "Enable Okular";
          orca-slicer.enable = lib.mkEnableOption "Enable Orca Slicer";
          qalculate.enable = lib.mkEnableOption "Enable Qalculate";
          sweethome3d.enable = lib.mkEnableOption "Enable SweetHome3D";
          thunderbird.enable = lib.mkEnableOption "Enable Thunderbird";
          zathura.enable = lib.mkEnableOption "Enable Zathura";
        };

        networking = {
          ssh-server.enable = lib.mkEnableOption "Enable SSH server";
          ssh-client.enable = lib.mkEnableOption "Enable SSH client";
          vpn = {
            enable = lib.mkEnableOption "Enable VPN support";
            home = lib.mkEnableOption "Enable home VPN configurations";
            proton = lib.mkEnableOption "Enable Proton VPN configurations";
          };
          location.enable = lib.mkEnableOption "Enable location service";
        };

        file-sharing = {
          nextcloud.enable = lib.mkEnableOption "NextCloud Client";
          syncthing.enable = lib.mkEnableOption "Syncthing file sync";
          localsend.enable = lib.mkEnableOption "Localsend file transfer";
          samba-client = {
            enable = lib.mkEnableOption "Enable Samba Client";
            fileserver.enable = lib.mkEnableOption "Enable Fileserver Samba Client Connection";
            mediaserver.enable = lib.mkEnableOption "Enable Mediaserver Samba Client Connection";
          };
        };

        media = {
          scraper.enable = lib.mkEnableOption "Enable Media scrapers";
          video.enable = lib.mkEnableOption "Enable Video applications";
          audio.enable = lib.mkEnableOption "Enable Audio applications";
          image.enable = lib.mkEnableOption "Enable Image applications";
          management.enable = lib.mkEnableOption "Enable media management applications";
        };

        gaming = {
          gamemode.enable = lib.mkEnableOption "Enable Gamemode";
          gamescope.enable = lib.mkEnableOption "Enable Gamescope";
          steam.enable = lib.mkEnableOption "Enable Steam";
          wine.enable = lib.mkEnableOption "Enable Wine/Proton";
          vkbasalt.enable = lib.mkEnableOption "Enable VkBasalt";
          sunshine.enable = lib.mkEnableOption "Enable Sunshine Game Streaming Server";
          moonlight.enable = lib.mkEnableOption "Enable Moonlight Game Streaming Client";
          lutris.enable = lib.mkEnableOption "Enable Lutris";
          faugus.enable = lib.mkEnableOption "Enable Faugus";
          mangohud.enable = lib.mkEnableOption "Enable MangoHUD";
          chiaki.enable = lib.mkEnableOption "Enable Chiaki PlayStation Remote Play Client";
          prism-launcher.enable = lib.mkEnableOption "Enable Prism Launcher";
          vintage-story.enable = lib.mkEnableOption "Enable Vintage Story";
          hytale-launcher.enable = lib.mkEnableOption "Enable Hytale Launcher";
          heroic.enable = lib.mkEnableOption "Enable Heroic Games Launcher";
        };

        hardware = {
          bluetooth.enable = lib.mkEnableOption "Enable Bluetooth support";
          sound.enable = lib.mkEnableOption "Enable sound support";
          printing = {
            enable = lib.mkEnableOption "Enable printing support";
            hp.enable = lib.mkEnableOption "Enable HP printer support";
            epson.enable = lib.mkEnableOption "Enable Epson printer support";
          };
          scanning = {
            enable = lib.mkEnableOption "Enable scanning support";
            hp.enable = lib.mkEnableOption "Enable HP scanner support";
            epson.enable = lib.mkEnableOption "Enable Epson scanner support";
          };
          system76.enable = lib.mkEnableOption "Enable System76 hardware support";
          controller = {
            xbox.enable = lib.mkEnableOption "Enable Xbox Controller Drivers";
            racing-wheel = {
              enable = lib.mkEnableOption "Enable racing wheel software";
              logitech.enable = lib.mkEnableOption "Enable Logitech racing wheel drivers";
            };
          };
          power = {
            handle-power-keys.enable = lib.mkEnableOption "Enable handling power keys";
            ignore-lid-switch.enable = lib.mkEnableOption "Ignore laptop lid power signal";
            disable-wakeup-triggers.enable = lib.mkEnableOption "Disable all wakeup triggers other than power button";
            thermald.enable = lib.mkEnableOption "Enable Intel CPU Thermal Daemon";
            auto-cpufreq.enable = lib.mkEnableOption "Enable Auto CPU Freq Power Management Utility";
          };
          graphics = {
            amd-gpu.enable = lib.mkEnableOption "Enable support for AMD GPU";
            nvidia-gpu.enable = lib.mkEnableOption "Enable support for NVIDIA GPU";
          };
          firmware.enable = lib.mkEnableOption "Enable firmware updating";
        };

        comms = {
          beeper.enable = lib.mkEnableOption "Enable Beeper";
          signal.enable = lib.mkEnableOption "Enable Signal";
          zoom.enable = lib.mkEnableOption "Enable Zoom";
        };

        phone = {
          kdeconnect.enable = lib.mkEnableOption "Enable KDE Connect";
          android-tools.enable = lib.mkEnableOption "Enable Android Tools";
        };

        security = {
          sops.enable = lib.mkEnableOption "Enable sops-nix";
          secret-service.enable = lib.mkEnableOption "Enable Secret Service";
          bitwarden.enable = lib.mkEnableOption "Enable Bitwarden";
          keepass.enable = lib.mkEnableOption "Enable KeePass";
        };

        fonts = {
          enable = lib.mkEnableOption "Enable font packages";
          nerd.enable = lib.mkEnableOption "Enable nerd fonts";
          emojis.enable = lib.mkEnableOption "Enable emoji fonts";
          japanese.enable = lib.mkEnableOption "Enable Japanese fonts";
          korean.enable = lib.mkEnableOption "Enable Korean fonts";
        };

        virtualization = {
          qemu.enable = lib.mkEnableOption "Enable QEMU";
          libvirt.enable = lib.mkEnableOption "Enable libvirt";
          virt-manager.enable = lib.mkEnableOption "Enable virt-manager";
        };
      };

      primaryUser = {
        name = lib.mkOption {
          type = lib.types.str;
          default = "Unknown User";
          description = "Name of primary user";
        };

        email = lib.mkOption {
          type = lib.types.str;
          default = "john.doe@gmail.com";
          description = "Email of primary user";
        };

        username = lib.mkOption {
          type = lib.types.str;
          default = "unknown";
          description = "Username of primary user";
        };

        nixosConfigPath = lib.mkOption {
          type = lib.types.path;
          default = /etc/nixos;
          description = "The absolute path to NixOS configuration";
        };
      };
    };
  };
}
