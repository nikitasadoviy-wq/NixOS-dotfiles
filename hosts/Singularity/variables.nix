{
  username = "nikituch";

  # Desktop Environment
  desktop = "hyprland"; # hyprland, i3, gnome, plasma6

  # Theme & Appearance
  theme = "catppuccin"; # gruvbox, catppuccin
  bar = "noctalia"; # waybar, noctalia, wayle
  waybarTheme = "minimal"; # stylish, minimal
  sddmTheme = "jake_the_dog"; # astronaut, black_hole, purple_leaves, jake_the_dog, hyprland_kath
  defaultWallpaper = "evening-sky.webp"; # Change with SUPER + SHIFT + W (Hyprland)
  hyprlockWallpaper = "kurzgesagt-galaxies.webp";

  # Default Applications
  terminal = "ghostty"; # ghostty, kitty, alacritty, wezterm
  editor = "nixvim"; # nixvim, zed, vscode, helix, doom-emacs, nvchad, neovim
  browser = "zen-beta"; # librewolf, zen-beta, firefox, floorp
  fileManager = "nemo"; # Graphical: nemo, thunar
  terminalFileManager = "superfile"; # Terminal: superfile, yazi, lf
  shell = "zsh"; # bash, zsh
  games = true; # Enable/Disable gaming module

  # Hardware
  hostname = "Singularity";
  videoDriver = "nvidia"; # nvidia, amdgpu, intel
  nvidiaChannel = "legacy_580"; # stable, latest, beta, legacy_xxx
  bluetoothSupport = false; # Whether your motherboard supports bluetooth
  batterySupport = false; # Whether device has a battery (laptop)

  # Localization
  timezone = "Europe/Prague";
  locale = "en_US.UTF-8";
  clock24h = true;
  kbdLayout = "gb";
  kbdVariant = "extd";
  consoleKeymap = "uk";
  capslockAsESC = false;
}
