{...}: {
  flake.nixosModules.yogaConfiguration = {
    config,
    lib,
    ...
  }: {
    networking.hostName = "yoga";
    system.stateVersion = "26.05";

    # Keep fingerprint authentication scoped to the lock screen and greeter.
    services.synaptics-tudor-fingerprint.enable = true;
    services.fprintd.enablePam = false;
    nixc.hyprlock.fingerprint = true;

    security.pam.services = {
      # SDDM normally uses login for all four PAM stacks. Give it its own
      # auth stack while keeping login's account, password, and session checks.
      sddm.rules.auth.login.modulePath = lib.mkForce "sddm-local-auth";
      sddm-local-auth = {
        allowNullPassword = false;
        fprintAuth = true;
        # A correct password should succeed immediately. An empty or
        # incorrect one gives the user one short chance to scan a finger.
        rules.auth.fprintd = {
          order = config.security.pam.services.sddm-local-auth.rules.auth.unix.order + 10;
          settings = {
            "max-tries" = 1;
            timeout = 10;
          };
        };
      };
    };

    # Limine is signed with the sbctl keys enrolled in this machine's firmware
    # (2026-11-05) and its config is hash-locked (docs/roadmap-hardening.md,
    # Phase 4). Keys live in /var/lib/sbctl: back them up.
    boot.loader.limine.secureBoot.enable = true;

    # GNOME text-scaling-factor: scales GTK apps and the *whole* UI of
    # Electron apps and browsers (LibreWolf, Brave) without touching the
    # monitor scale (kitty, quickshell). Browsers react much more than
    # Electron apps, so keep 1.0 and zoom Obsidian/VSCodium in-app (Ctrl +).
    # System dconf *default*: `gsettings set` overrides it, `reset` falls back.
    programs.dconf.profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface".text-scaling-factor = 1.00;
      }
    ];

    # Always charge to 100% (no Lenovo "conservation mode" 60% limit).
    #
    # Two things can turn the limit on at boot:
    # - upower: it remembers a "charge threshold" toggle in
    #   /var/lib/upower/charging-threshold-status and re-applies it when it
    #   starts. That file said 1, so upower (starting after the service
    #   below) switched the limit back on every boot. tmpfiles writes 0 into
    #   it on every boot, before upower starts.
    # - the firmware/kernel default, which the service below overrides.
    systemd.tmpfiles.rules = [
      "f+ /var/lib/upower/charging-threshold-status 0644 root root - 0"
    ];

    systemd.services.disable-conservation-mode = {
      description = "Disable Lenovo battery conservation mode";
      # Run after upower, so its saved setting can never win.
      after = ["upower.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      # charge_types replaces the deprecated ideapad conservation_mode file:
      # "Standard" charges to 100%, "Long_Life" stops at ~60%.
      script = ''
        for f in /sys/class/power_supply/BAT*/charge_types; do
          [ -e "$f" ] && echo Standard > "$f"
        done
      '';
    };
  };
}
