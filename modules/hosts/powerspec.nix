{
  self,
  inputs,
  ...
}:
let
  hostname = "powerspec";
  timezone = "America/New_York";
  architecture = "x86_64-linux";
in
{
  flake.nixosConfigurations."${hostname}" = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      { _module.args.inputs = inputs; }

      self.nixosModules."${hostname}-configuration"
      self.nixosModules."${hostname}-hardware"
      self.nixosModules.variables
      self.nixosModules.home-manager
      (
        { config, lib, ... }:
        {
          nixpkgs.hostPlatform = lib.mkDefault "${architecture}";

          storage = {
            lvm-luks-btrfs = {
              enable = true;
              osDisks = [
                "/dev/nvme0n1"
              ];
              swapSize = "4G";
            };
          };

          features = {
            boot = {
              grub-luks-btrfs.enable = true;
              plymouth.enable = true;
              kernel = "vanilla-latest";
            };

            display-manager = "dux-greeter";
            desktop-environment = "mango";

            display = {
              kanshi = {
                enable = true;
                profiles = [
                  {
                    profile.name = "triple-monitor";
                    profile.outputs = [
                      {
                        criteria = "LG Electronics LG ULTRAGEAR 112NTTQC0153";
                        status = "enable";
                        mode = "2560x1440@165";
                        position = "5120,0";
                        scale = 1.0;
                      }
                      {
                        criteria = "LG Electronics LG ULTRAGEAR 305MXUN80518";
                        status = "enable";
                        mode = "2560x1440@165";
                        position = "2560,0";
                        scale = 1.0;
                      }
                      {
                        criteria = "LG Electronics LG ULTRAGEAR 111NTUWM4574";
                        status = "enable";
                        mode = "2560x1440@165";
                        position = "0,0";
                        scale = 1.0;
                      }
                      {
                        criteria = "HEADLESS-1";
                        status = "disable";
                      }
                    ];
                  }
                ];
              };
            };

            terminal = {
              bash.enable = true;
              fish.enable = true;
              tmux.enable = true;
              emulator = "ghostty";
            };

            editor = {
              vscode.enable = true;
              zed.enable = false;
              vim.enable = true;
              nano.enable = false;
              gui = "code";
              terminal = "vim";
            };

            browser = {
              zen.enable = true;
              default = "zen";
            };

            office = {
              drawy.enable = true;
              freecad.enable = true;
              gnucash.enable = true;
              libreoffice.enable = true;
              obsidian.enable = true;
              okular.enable = true;
              orca-slicer.enable = true;
              qalculate.enable = true;
              sweethome3d.enable = true;
              thunderbird.enable = true;
              zathura.enable = true;
            };

            networking = {
              ssh-server.enable = false;
              ssh-client.enable = true;
              vpn = {
                enable = true;
                home = false;
                proton = true;
              };
              location.enable = true;
            };

            file-sharing = {
              nextcloud.enable = true;
              syncthing.enable = true;
              localsend.enable = true;
              samba-client = {
                enable = true;
                fileserver.enable = true;
                mediaserver.enable = true;
              };
            };

            media = {
              scraper.enable = true;
              video.enable = true;
              audio.enable = true;
              image.enable = true;
              management.enable = true;
            };

            gaming = {
              gamemode.enable = true;
              gamescope.enable = true;
              steam.enable = true;
              wine.enable = true;
              vkbasalt.enable = true;
              sunshine.enable = true;
              moonlight.enable = false;
              lutris.enable = true;
              faugus.enable = false;
              mangohud.enable = true;
              chiaki.enable = true;
              prism-launcher.enable = true;
              vintage-story.enable = true;
              hytale-launcher.enable = true;
              heroic.enable = true;
            };

            hardware = {
              bluetooth.enable = true;
              sound.enable = true;
              printing = {
                enable = true;
                hp.enable = false;
                epson.enable = true;
              };
              scanning = {
                enable = true;
                hp.enable = false;
                epson.enable = true;
              };
              system76.enable = false;
              controller = {
                xbox.enable = true;
                racing-wheel = {
                  enable = true;
                  logitech.enable = true;
                };
              };
              power = {
                handle-power-keys.enable = true;
                ignore-lid-switch.enable = false;
                disable-wakeup-triggers.enable = true;
                thermald.enable = false;
                auto-cpufreq.enable = false;
              };
              graphics = {
                amd-gpu.enable = true;
                nvidia-gpu.enable = false;
              };
              firmware.enable = true;
            };

            comms = {
              beeper.enable = true;
              signal.enable = true;
              zoom.enable = true;
            };

            phone = {
              kdeconnect.enable = true;
              android-tools.enable = true;
            };

            security = {
              sops.enable = true;
              secret-service.enable = true;
              bitwarden.enable = false;
              keepass.enable = true;
            };

            fonts = {
              enable = true;
              nerd.enable = true;
              emojis.enable = true;
              japanese.enable = true;
              korean.enable = true;
            };

            virtualization = {
              qemu.enable = true;
              libvirt.enable = true;
              virt-manager.enable = true;
            };
          };

          primaryUser = {
            name = "Sravan Balaji";
            email = "sr98vn@gmail.com";
            username = "sravan";
            nixosConfigPath = /home/${config.primaryUser.username}/.config/nixos;
          };

          imports = [ self.nixosModules.admin ];
          home-manager.users."${config.primaryUser.username}" = {
            imports = [
              self.homeModules.admin
              self.homeModules.comms
              self.homeModules.data-dirs
              self.homeModules.desktop-environment
              self.homeModules.development
              self.homeModules.editor
              self.homeModules.file-sharing
              self.homeModules.gaming
              self.homeModules.git
              self.homeModules.media
              self.homeModules.networking
              self.homeModules.office
              self.homeModules.phone
              self.homeModules.security
              self.homeModules.terminal
              self.homeModules.web-browser
            ];
          };
        }
      )
    ];
  };

  flake.nixosModules."${hostname}-configuration" = {
    imports = [
      self.nixosModules.bluetooth
      self.nixosModules.boot-animation
      self.nixosModules.boot-loader
      self.nixosModules.controller
      self.nixosModules.core
      self.nixosModules.data-dirs
      self.nixosModules.desktop-environment
      self.nixosModules.development
      self.nixosModules.display-manager
      self.nixosModules.editor
      self.nixosModules.file-sharing
      self.nixosModules.firmware
      self.nixosModules.fonts
      self.nixosModules.gaming
      self.nixosModules.git
      self.nixosModules.graphics
      self.nixosModules.kernel
      self.nixosModules.location
      self.nixosModules.networking
      self.nixosModules.office
      self.nixosModules.partitions
      self.nixosModules.phone
      self.nixosModules.power
      self.nixosModules.printer
      self.nixosModules.removable-media
      self.nixosModules.security
      self.nixosModules.sound
      self.nixosModules.system76
      self.nixosModules.utils
      self.nixosModules.virtualization
    ];

    networking.hostName = "${hostname}";
    time.timeZone = "${timezone}";

    # Do not change, this is a safety anchor to prevent
    # system from breaking or losing data during an upgrade
    system.stateVersion = "25.11";
  };

  flake.nixosModules."${hostname}-hardware" =
    {
      modulesPath,
      lib,
      ...
    }:
    {
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "ahci"
        "xhci_pci"
        "usb_storage"
        "usbhid"
        "uas"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [ "dm-snapshot" ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      nixpkgs.hostPlatform = lib.mkDefault "${architecture}";
    };
}
