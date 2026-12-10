{ config, pkgs, inputs, lib, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./modules/zsh/zsh.nix
      ./modules/anyrun
      ./modules/dwl
      ./modules/fastfetch
      ./modules/foot
      ./modules/hyprland
      ./modules/mango
      ./modules/niri
      ./modules/rofi
      ./modules/terminal
      ./modules/theme
      ./modules/waybar
      ./modules/maybar
      ./modules/wallpaper
      ./modules/neovim
      ./modules/btop
      ./modules/xdg-desktop-portal
    ];

  # Use latest kernel.
  # boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-x86_64-v3;

  
  # Make booting silent except for errors
  boot.kernelParams = [
    "loglevel=3"
  ];



  finit.runlevel = 3;

  finit.rlimits = {
  	"nofile" = 524288; # Required for Esync
  };

  finit.services.nix-daemon = {
    environment.CURL_CA_BUNDLE = config.security.pki.caBundle;
  };

  # /tmp permissions fix
  finit.tmpfiles.rules = lib.mkAfter [
  "d /tmp 1777 root root -"
  ];

  providers.privileges.rules = lib.optionals config.services.mdevd.enable [
    {
      users = [ "mrn1" ];
      command = "/run/current-system/sw/bin/poweroff";
      groups = [ config.services.seatd.group ];
      requirePassword = false;
    }
    {
      users = [ "mrn1" ];
      command = "/run/current-system/sw/bin/shutdown";
      groups = [ config.services.seatd.group ];
      requirePassword = false;
    }
    {
      users = [ "mrn1" ];
      command = "/run/current-system/sw/bin/reboot";
      groups = [ config.services.seatd.group ];
      requirePassword = false;
    }
    {
      users = [ "mrn1" ];
      command = "/run/current-system/sw/bin/suspend";
      groups = [ config.services.seatd.group ];
      requirePassword = false;
    }
    /*
    {
      command = "/run/current-system/sw/bin/brightnessctl";
      groups = [ config.services.seatd.group ];
      requirePassword = false;
    }
    */
  ];

  # Audio priority
  environment.etc."security/limits.conf".text = ''
    @audio   -   rtprio     95
    @audio   -   nice       -19
    @audio   -   memlock    4194304
  '';

  # Zsh boot error fix
  environment.etc."set-environment".text = ''
  '';

  services.nix-daemon = {
    enable = true;
    # package = pkgs.lixPackageSets.stable.lix;
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      trusted-users = [
        "root"
        "@wheel"
      ];
    };
  };

  programs = {

  nix-ld.enable = true;
  nix-ld.libraries = with pkgs; [
    libz
    libgpg-error
    libuuid
    mesa
    stdenv.cc.cc
    gcc
    glibc
    fuse3
    glib
    nspr
    pango
    gtk3
    cairo
    cups
    atk
    dbus
    expat
    libgbm
    nss_latest
    alsa-lib
    libxkbcommon
    libGL
    libGLU
    fontconfig
    freetype
    libSM
    libICE
    libxcb
    libxcomposite
    libx11
    libXdamage
    libxfixes
    libxext
    libxrandr
    libxi
    libxtst
    libxrender
  ];

    pipewire = {
      enable = true;
    };

    wireplumber = {
      enable = true;
    };

    limine = {
      enable = true;
      settings.editor_enabled = true; # Disable on systems that need security
      settings.timeout = 1;
      settings.quiet = true;
      force = true;
    };

    sudo.enable = true;

    bash = {
    	enable = true;
    };

    niri.enable = true;

    # hyprland.enable = true;

    spicetify =
      let
        spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
      in
        {
        enable = true;
        enabledExtensions = with spicePkgs.extensions; [
          adblock
          hidePodcasts
          keyboardShortcut
        ];
        # theme = spicePkgs.themes.text;
        # colorScheme = "RosePine";
      };

      xwayland-satellite.enable = true;

      plymouth = {
       enable = true;
      };

  };

  boot = {
    loader.efi.canTouchEfiVariables = true;
  };


  services = {

    getty.enable = true;

    autologin = {
      enable = true;
      user = "mrn1";
      command = pkgs.writeShellScript "autologin.sh" ''
        export QT_QPA_PLATFORMTHEME=gtk3
        exec dbus-run-session niri --session > /dev/null 2>&1
      '';
    };
      # Audio setup
      mdevd.hotplugRules = lib.mkMerge [
    (lib.mkAfter ''
      SUBSYSTEM=input;.* root:input 660
      SUBSYSTEM=sound;.* root:audio 660
    '')

    ''
      grsec       root:root 660
      kmem        root:root 640
      mem         root:root 640
      port        root:root 640
      console     root:tty 600 @chmod 600 $MDEV
      card[0-9]   root:video 660 =dri/

      # alsa sound devices and audio stuff
      pcm.*       root:audio 0660 =snd/
      control.*   root:audio 0660 =snd/
      midi.*      root:audio 0660 =snd/
      seq         root:audio 0660 =snd/
      timer       root:audio 0660 =snd/
      card[0-9]   root:video 660 =dri/

      adsp        root:audio 0660 >sound/
      audio       root:audio 0660 >sound/
      dsp         root:audio 0660 >sound/
      mixer       root:audio 0660 >sound/
      sequencer.* root:audio 0660 >sound/

      event[0-9]+ root:input 660 =input/
      mice        root:input 660 =input/
      mouse[0-9]+ root:input 660 =input/

      rfkill      root:${config.services.seatd.group} 660

      # For using brillo/brightness commands without su privileges
      -SUBSYSTEM=backlight;.* root:root 0600 @chgrp video /sys/class/backlight/$MDEV/brightness
      -SUBSYSTEM=backlight;.* root:root 0600 @chmod g+w /sys/class/backlight/$MDEV/brightness

      -SUBSYSTEM=leds;.* root:root 0600 @chgrp input /sys/class/leds/$MDEV/brightness
      -SUBSYSTEM=leds;.* root:root 0600 @chmod g+w /sys/class/leds/$MDEV/brightness
    ''
  ];

    rtkit.enable = true;
    rtkit.extraGroups = lib.optionals (config.services.elogind.enable == false) [
 	   config.services.seatd.group
    ];

    polkit.enable = true;

    sysklogd.enable = true;

    # For Theming
    dbus = {
      packages = [
        pkgs.dconf
      ];
      enable = true;
    };

    mdevd.enable = true;
    mdevd.nlgroups = 4;

    dhcpcd = {
      enable = true;
       };

    iwd.enable = true;

    seatd.enable = true;

    flatpak.enable = true;

    # For bluetooth
    bluetooth = {
     enable = true;
     settings = {
       General = {
         Experimental = true;
       };
       Policy = {
         AutoEnable = true;
       };
     };
    };

    # For time syncing
    chrony.enable = true;

 };

 hardware.firmware = with pkgs; [
    linux-firmware
    sof-firmware
    wireless-regdb
  ];

 xdg.autostart.enable = true;
  # Enable icons
  xdg.icons.enable = true;
  xdg.mime.enable = true;
  xdg.portal.enable = true;

  xdg.portal.portals = [
    pkgs.xdg-desktop-portal-gnome
    pkgs.xdg-desktop-portal-gtk
  ];

  fonts = {
	  fontconfig.enable = true;
	  enableDefaultPackages = true;
	  packages = with pkgs; [
		  nerd-fonts.jetbrains-mono
	  ];
  };

hardware.graphics = {
  enable = true;
  enable32Bit = true;
  extraPackages = with pkgs; [
    vulkan-loader
    vulkan-validation-layers
    vulkan-extension-layer
  ];
  extraPackages32 = with pkgs; [
    vulkan-loader
    vulkan-validation-layers
    vulkan-extension-layer
  ];
};

  networking.hostName = "hp"; # Define your hostname.

  # Set your time zone.
  time.timeZone = "Pacific/Auckland";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.mrn1 = {
    isNormalUser = true;
    description = "Me";
    extraGroups = [
	"wheel"
	"video"
	"audio"
	"input"
	"seat"
	"pipewire"
        config.services.seatd.group ];
    packages = with pkgs; [];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages =
  (with pkgs; [
      wget foot nemo-with-extensions nwg-look git appimage-run cargo pavucontrol btop 
      udisks udiskie ffmpeg_6-full waybar pulsemixer swaybg vulkan-tools kdePackages.kdenlive
      grim slurp rose-pine-cursor wl-clipboard qview tray-tui lsfg-vk-ui lsfg-vk 
      rose-pine-hyprcursor fzf gcc gdu protonup-ng protontricks kdiskmark virt-manager qemu_kvm
      mission-center xwayland-satellite wev wgcf wireguard-tools unrar cachix git nixos-rebuild-ng iputils iproute2
      nix-init nixd python3 yad eza rofi waydroid-helper waydroid steam w3m wget bluetui shadow openssh 
      ninja meson plocate gnumake mpv tmux steam-run libsm rofimoji chawan nh hyprlauncher zsh tailscale
      dualsensectl pcsx2 mgba reddit-tui openjdk17 emacs gzip android-tools xdg-desktop-portal-gnome impala bolt-launcher
      cliphist openresolv nodejs obs-studio brillo wl-kbptr hydralauncher gamescope xdotool wvkbd
      fastfetch yazi dtrx gnused caligula swayidle keyd lutris gnutar curl google-chrome warpd 

      # Emacsr dependencies
      cmake libvterm perl libtool diffutils

      # Neovim Stuff
      neovim neovide docker-compose-language-service dockerfile-language-server emmet-language-server nixd nil ripgrep
      tree-sitter
      (python3.withPackages(ps: with ps; [
        python-lsp-server
        flake8
      ]))

      # For theming
      dconf-editor dconf

      inputs.helium.packages.${system}.default 
      inputs.zen-browser.packages."${system}".default
      inputs.pineconemc.packages."${system}".default
      inputs.terminal-wakatime.packages."${system}".default

      (pkgs.callPackage ./pkgs/maybar/maybar-pkg.nix {})
      # (nixos-rebuild-ng.override { nix = pkgs.lixPackageSets.stable.lix; })
      (pkgs.callPackage ./pkgs/rosepine-gtk-theme/rosepine-gtk-theme.nix {})
      (pkgs.callPackage ./pkgs/dracula-circle-icon-theme/dracula-circle-icon-theme.nix {})
      (pkgs.callPackage ./pkgs/cage-xtmapper/cage-xtmapper.nix {})
      # (pkgs.openldap.overrideAttrs (oldAttrs: {
      # doCheck = !pkgs.stdenv.hostPlatform.isi686;
      # }))

  ])

  ++

  (with inputs.pkgs-stable; [
  ]);



}
