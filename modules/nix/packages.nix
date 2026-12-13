{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.sys.pkgs;
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages =
      with pkgs;
      [
        cachix
        cmake
        gcc
      ]
      ++ lib.optionals cfg.home.enable [ ]
      ++ lib.optionals cfg.phone.enable [ ]
      ++ lib.optionals cfg.server.enable [ ]
      ++ lib.optionals cfg.work.enable [ ];

    programs = {
      gnupg.agent.enable = true;
      java.enable = true;
      nix-ld.enable = true;
      zsh.enable = true;
    }
    // lib.optionalAttrs cfg.home.enable {
      appimage.enable = true;
      gamemode.enable = true;
      ghidra = {
        enable = true;
        package = pkgs.ghidra-bin;
      };
      hyprland = {
        enable = (cfg.home.wm == "hyprland");
        xwayland.enable = true;
      };
      hyprlock.enable = (cfg.home.wm == "hyprland");
      kdeconnect.enable = true;
      ssh = {
        enableAskPassword = false;
        startAgent = (cfg.home.wm == "hyprland");
      };
      steam = {
        enable = true;
        extraCompatPackages = with pkgs; [ proton-ge-bin ];
        gamescopeSession.enable = true;
        protontricks.enable = true;
      };
      virt-manager.enable = true;
      wireshark.enable = true;
      ydotool.enable = true;
    }
    // lib.optionalAttrs cfg.phone.enable { }
    // lib.optionalAttrs cfg.server.enable { }
    // lib.optionalAttrs cfg.work.enable { };

    security = {
      polkit.enable = true;
      rtkit.enable = true;
    };

    services = {
      openssh.enable = true;
    }
    // lib.optionalAttrs cfg.home.enable {
      flatpak.enable = true;
      guix.enable = true;
    };

    virtualisation =
      lib.optionalAttrs cfg.home.enable {
        waydroid = {
          enable = true;
          package = pkgs.waydroid-nftables;
        };
        libvirtd = {
          enable = true;
          qemu.swtpm.enable = true;
        };
      }
      // lib.optionalAttrs cfg.server.enable {
        podman.enable = true;
      };

    xdg.portal.enable = cfg.home.enable;
  };

  options = {
    sys.pkgs = {
      enable = lib.mkEnableOption "Enable System Packages";
      home = {
        enable = lib.mkEnableOption "Enable System Home Packages";
        wm = lib.mkOption {
          default = "hyprland";
          description = "Window Manager to use";
          type = lib.types.enum [ "hyprland" ];
        };
      };
      phone.enable = lib.mkEnableOption "Enable System Phone Packages";
      server.enable = lib.mkEnableOption "Enable System Server Packages";
      work.enable = lib.mkEnableOption "Enable System Work Packages";
    };
  };
}
