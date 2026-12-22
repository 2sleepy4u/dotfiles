{ self, inputs, ... }: {
  # Not `im2sleepy`: sleeper already defines that one, and same-named
  # homeModules get merged into a single module.
  flake.homeModules.dreamerIm2sleepy = { pkgs, ... }: {
    home.username = "im2sleepy";
    home.homeDirectory = "/home/im2sleepy";
    # From the machines config this laptop was installed with; never bump.
    home.stateVersion = "25.05";
    home.sessionVariables.NIXOS_OZONE_WL = "1";
    home.sessionVariables.EDITOR = "nvim";
    home.packages = with pkgs; [
	  spotify
	  imv
	  wl-clipboard
	  thunar
	  gnome-calculator
	  direnv
	  git
	  ripgrep
	  easyeffects
	  freecad
	  bambu-studio
	  nettools
	  newsflash
	  typst
	  prismlauncher
	  gnome-network-displays
	  pavucontrol
	  playerctl
	  (discord.override {
		   commandLineArgs = [
		   "--enable-features=UseOzonePlatform,WaylandWindowDecorations"
		   "--ozone-platform=wayland"
		   "--enable-wayland-ime"
		   ];
	   })

	  # music
	  reaper
	  vital
	  surge
	  surge-XT
	  yabridge
	  yabridgectl
	  wine
	  winetricks
    ];
	home.file.".vst3/Vital.vst3".source = "${pkgs.vital}/lib/vst3/Vital.vst3";
	home.file.".vst3/Surge.vst3".source = "${pkgs.surge}/lib/vst3/Surge.vst3";
	# Colors come from noctalia (modules/features/noctalia.nix). catppuccin/nix
	# only covers what has no noctalia template that works with HM-managed configs.
	catppuccin.enable = false;
	catppuccin.starship.enable = true;
	catppuccin.mpv.enable = true;

    imports = [
	  inputs.catppuccin.homeModules.catppuccin
      self.homeModules.brave
      self.homeModules.neovim
	  self.homeModules.alacritty
	  self.homeModules.tmux
	  self.homeModules.starship
	  self.homeModules.zsh
	  self.homeModules.fuzzel
	  self.homeModules.mpv      # add this
	  self.homeModules.noctalia
    ];
  };
}
