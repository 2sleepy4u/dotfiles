{ self, inputs, ... }: {
	flake.nixosModules.dreamerConfiguration = { pkgs, lib, ... }: {
		imports =
			[ 
			self.nixosModules.dreamerHardware
			self.nixosModules.niri
			self.nixosModules.zsh
			self.nixosModules.kmonad
			self.nixosModules.postgres
			self.nixosModules.sddm
			];

		boot.loader.systemd-boot.enable = true;
		boot.loader.systemd-boot.configurationLimit = 5;
		boot.loader.efi.canTouchEfiVariables = true;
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
		hardware.firmware = [ pkgs.sof-firmware ];
		hardware.graphics.enable32Bit = true;
		hardware.graphics.extraPackages = with pkgs; [ vpl-gpu-rt ];
		services.xserver.videoDrivers = [ "modesetting" ];
		services.fprintd.enable = true;

		services.usbmuxd = {
			enable = true;
			package = pkgs.usbmuxd2;
		};
		services.udev.packages = [ pkgs.probe-rs-tools ];
		# hidraw for HID devices; the 0483 ones are ST-Link V2/V2-1/V3 probes.
		services.udev.extraRules = ''
		SUBSYSTEM=="hidraw", MODE="0666"
		SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="3748", MODE="0666", GROUP="plugdev"
		SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="374b", MODE="0666", GROUP="plugdev"
		SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="3752", MODE="0666", GROUP="plugdev"
		'';
		programs.kdeconnect.enable = true;

		time.timeZone = "Europe/Rome";
		i18n.defaultLocale = "en_US.UTF-8";
		services.xserver.xkb.layout = "it";
		console = {
			font = "Lat2-Terminus16";
			useXkbConfig = true;
		};

		services.pulseaudio.enable = false;
		programs.xwayland.enable = true;
		services.upower.enable = true;
		# JACK through PipeWire for Reaper/yabridge; don't install jack2, its
		# libjack would shadow PipeWire's.
		services.pipewire = {
			enable = true;
			alsa.enable = true;
			pulse.enable = true;
			jack.enable = true;
			extraConfig.jack."92-low-latency" = {
				"context.properties" = {
					"default.clock.rate" = 48000;
					"default.clock.quantum" = 32;
					"default.clock.min-quantum" = 32;
					"default.clock.max-quantum" = 32;
				};
			};
		};
		services.printing.enable = true;
		services.avahi = {
			enable = true;
			nssmdns4 = true;
			openFirewall = true;
		};
		services.gvfs.enable = true;
		services.tumbler.enable = true;
		services.postgresql = {
			ensureDatabases = [ "im2sleepy" ];
			ensureUsers = [
			{
				name = "im2sleepy";
				ensureDBOwnership = true;
			}
			];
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
				57621 # spotify
				4840
				4855
				5900
				5432  # postgres
			];
			allowedUDPPorts = [
				5353  # spotify
				4840
				4855
				5900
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
					libusbmuxd
					libimobiledevice
					ifuse
			];
		};

		environment.systemPackages = with pkgs; [
			jdk
			ffmpeg
			libheif
			glow
			wget
			parted
			efibootmgr
			psmisc
			lsof
			fzf
			vulkan-tools
			libusb1
		];

		fonts.packages = with pkgs; [
			google-fonts
			fira-code
			fira-code-symbols
			nerd-fonts.fira-code
			nerd-fonts.droid-sans-mono
			nerd-fonts.jetbrains-mono
			comic-mono
			font-awesome
		];

		environment.pathsToLink = [ "share/thumbnailers" ];


		# This laptop was installed with the machines config at 24.05; never bump.
		# 25.11 would switch PostgreSQL 15 → 17 and a new, empty data dir.
		system.stateVersion = "24.05";

	};
}
