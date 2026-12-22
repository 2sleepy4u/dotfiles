{ self, inputs, ... }: {
	flake.nixosModules.zsh = { pkgs, lib, ... }: {
		# Login shells are set per user in each host's configuration.nix.
		programs.zsh.enable = true;
	};
	flake.homeModules.zsh = { pkgs, lib, ... }: {
		programs.zsh = {
			enable = true;
			autosuggestion.enable = true;
			syntaxHighlighting.enable = true;
			enableCompletion = true;
		};
		programs.fzf = {
			enable = true;
			enableZshIntegration = true;
		};
	};
}
