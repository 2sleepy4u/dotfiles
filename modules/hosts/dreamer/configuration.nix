{ self, inputs, ... }: {
	flake.nixosModules.dreamerConfiguration = { pkgs, lib, ... }: {
		imports =
			[ 
			inputs.catppuccin.nixosModules.catppuccin
			self.nixosModules.dreamerHardware
			self.nixosModules.niri
			self.nixosModules.zsh
			self.nixosModules.kmonad
			self.nixosModules.postgres
			];

		boot.loader.systemd-boot.enable = true;
		boot.loader.systemd-boot.configurationLimit = 5;
		boot.kernelModules = [ "i915"  "snd_hda_intel" "snd_soc_skl" "hid_multitouch" "i2c_hid_acpi"];
		boot.supportedFilesystems = [ "ntfs" "hfs+" "hfsplus"];
		boot.kernelParams = [ "i915.force_probe=7d55" "i2c_hid_acpi.probe_defer=1" ]; 
		boot.kernelPackages = pkgs.linuxPackages_6_18;

		nix.settings.experimental-features = ["nix-command" "flakes"];
		nixpkgs.config.allowUnfree = true;

		hardware.bluetooth.enable = true;
		hardware.bluetooth.powerOnBoot = true;
		hardware.enableAllFirmware = true;
		hardware.enableRedistributableFirmware = true; 
		hardware.ipu6.enable = true;
		hardware.ipu6.platform = "ipu6epmtl";

		services.usbmuxd = {
			enable = true;
			package = pkgs.usbmuxd2;
		};
		services.udev.packages = [ pkgs.probe-rs-tools ];
		services.udev.extraRules = ''SUBSYSTEM=="hidraw", MODE="0666"'';
		programs.kdeconnect.enable = true;

		time.timeZone = "Europe/Rome";
		
		services.pulseaudio.enable = false;
		programs.xwayland.enable = true;
		catppuccin.enable = true;
		services.xserver.enable = true;
		services.displayManager.sddm = {
			enable = true;
			theme = "catppuccin-mocha-mauve";
			package = pkgs.kdePackages.sddm;
		};
		catppuccin.sddm.background = ../../../wallpapers/wallpaper.jpg;
		services.upower.enable = true;
		services.pipewire = {
			enable = true;
			alsa.enable = true;
			pulse.enable = true;
		};
		xdg.portal = {
			enable = true;
			wlr.enable = false;
			extraPortals = with pkgs; [ 
				xdg-desktop-portal-gtk 
				xdg-desktop-portal-gnome 
				xdg-desktop-portal-wlr 
				xdg-desktop-portal-hyprland
			];
			config.common = {};
		};

		programs.nix-ld.enable = true;
		programs.direnv = {
			enable = true;
			nix-direnv.enable = true;
		};


		systemd.services.reload-touchscreen = {
			description = "Reload touchscreen modules for Huawei MateBook 14";
			wantedBy = [ "multi-user.target" ];
			after = [ "systemd-modules-load.service" ];
			serviceConfig = {
				Type = "oneshot";
				ExecStart = "${pkgs.bash}/bin/bash -c \"${pkgs.kmod}/bin/modprobe -r hid_multitouch; ${pkgs.kmod}/bin/modprobe -r i2c_hid_acpi; sleep 2; ${pkgs.kmod}/bin/modprobe i2c_hid_acpi; ${pkgs.kmod}/bin/modprobe hid_multitouch\"";
				RemainAfterExit = true;
			};
		};


		networking.hostName = "dreamer"; # Define your hostname.
		networking.networkmanager = {
			enable = true;  
		};
		networking.firewall = {
			enable = true;
			allowedTCPPorts = [ 
				3333
				57621
				4840
				4855
				5900
				5050
				8000
				4222  # NATS client port
				8222  # NATS monitoring port (optional)
			];
			allowedUDPPorts = [
				5353
					4840
					4855
					5900
					5050
			];
		};


		
		services.openssh.enable = true;


		virtualisation.docker.enable = true;

		users.users.im2sleepy = {
			isNormalUser = true;
			shell = pkgs.zsh;
			initialPassword = "123";
			extraGroups = [ "wheel" "libvirtd" "audio" "networkmanager" "dialout" "usb" "docker" "plugdev" "adbusers"];
			packages = with pkgs; [
				xclip
					slint-lsp
					sof-firmware
					lldb
					gh
					gcc
					pciutils
					tree
					ripgrep
					usbutils
					docker
					git
			];
		};

		environment.pathsToLink = [ "share/thumbnailers" ];


		# This laptop was installed with the machines config at 24.05; never bump.
		# 25.11 would switch PostgreSQL 15 → 17 and a new, empty data dir.
		system.stateVersion = "24.05";

	};
}
