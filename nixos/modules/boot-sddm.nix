{ config, lib, pkgs, ... }:

let
  hasCustomBg = builtins.pathExists ../assets/sddm-aurora.jpg;

  baseSddm = pkgs.sddm-astronaut.override {
    embeddedTheme = "astronaut";
    themeConfig = {
      ScreenWidth = 1920;
      ScreenHeight = 1080;
      Font = "Noto Sans";
      FontSize = 13;
      RoundCorners = 22;
      HourFormat = "HH:mm";
      DateFormat = "dddd, d MMMM";
      HeaderText = "Welcome back";

      CropBackground = true;
      DimBackground = "0.18";

      # Frosted dark glass login form
      PartialBlur = true;
      FullBlur = false;
      BlurMax = 56;
      Blur = "1.6";
      HaveFormBackground = false;
      FormPosition = "center";

      HeaderTextColor = "#e6f2e8";
      DateTextColor = "#c8dcd0";
      TimeTextColor = "#f0faf2";

      FormBackgroundColor = "#121714";
      BackgroundColor = "#121714";
      DimBackgroundColor = "#0a0e0c";

      LoginFieldBackgroundColor = "#1b241f";
      PasswordFieldBackgroundColor = "#1b241f";
      LoginFieldTextColor = "#e6f2e8";
      PasswordFieldTextColor = "#e6f2e8";
      UserIconColor = "#85da7a";
      PasswordIconColor = "#85da7a";
      PlaceholderTextColor = "#8ea396";

      LoginButtonTextColor = "#0a240e";
      LoginButtonBackgroundColor = "#85da7a";
      SystemButtonsIconsColor = "#d6e8dc";
      SessionButtonTextColor = "#d6e8dc";

      DropdownTextColor = "#e6f2e8";
      DropdownSelectedBackgroundColor = "#29402d";
      DropdownBackgroundColor = "#151c18";

      HighlightTextColor = "#0a240e";
      HighlightBackgroundColor = "#85da7a";
      HighlightBorderColor = "#85da7a";

      HoverUserIconColor = "#a8ec9f";
      HoverPasswordIconColor = "#a8ec9f";
      HoverSystemButtonsIconsColor = "#85da7a";
      HoverSessionButtonTextColor = "#85da7a";

      HideVirtualKeyboard = true;
      HideSystemButtons = false;
      HideLoginButton = false;
      UseRealName = false;
    } // lib.optionalAttrs hasCustomBg {
      Background = "Backgrounds/aurora.jpg";
    };
  };

  sddmTheme = if hasCustomBg then baseSddm.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      chmod u+w $out/share/sddm/themes/sddm-astronaut-theme/Backgrounds
      cp ${../assets/sddm-aurora.jpg} $out/share/sddm/themes/sddm-astronaut-theme/Backgrounds/aurora.jpg
    '';
  }) else baseSddm;
in
{
  # GRUB EFI Bootloader with Catppuccin Mocha theme + OS Prober (Windows dual-boot)
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
    theme = pkgs.catppuccin-grub.override { flavor = "mocha"; };
    gfxmodeEfi = "1920x1080";
    configurationLimit = 10;
  };

  # SDDM Display Manager with customized frosted-glass Astronaut theme (Qt6)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "sddm-astronaut-theme";
    extraPackages = [
      sddmTheme
      pkgs.kdePackages.qtsvg
      pkgs.kdePackages.qtmultimedia
      pkgs.kdePackages.qtvirtualkeyboard
    ];
  };

  environment.systemPackages = [
    sddmTheme
  ];
}
