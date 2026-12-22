{ self, inputs, ... }: {
	imports = [
		inputs.home-manager.flakeModules.home-manager
	];
	flake.nixosConfigurations.dreamer = inputs.nixpkgs.lib.nixosSystem {
		modules = [
			self.nixosModules.dreamerConfiguration
				inputs.home-manager.nixosModules.home-manager
				{
					home-manager.useGlobalPkgs = true;
					home-manager.useUserPackages = true;
					# Rename files that are in the way (to *.hm-backup) instead of failing activation.
					home-manager.backupFileExtension = "hm-backup";
					home-manager.users.im2sleepy = self.homeModules.dreamerIm2sleepy;
				}
		];
	};
}
