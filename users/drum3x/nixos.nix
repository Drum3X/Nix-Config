{
  inputs,
  self,
  ...
}:
{
  users.users.drum3x = {
    isNormalUser = true;
    description = "Drum3X";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # Coding agents run switch, sbctl and the like without a password prompt
  # (the owner's choice, for speed): anything running as this user can become
  # root.
  security.sudo.wheelNeedsPassword = false;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs self; };
    users.drum3x = ./home.nix;
  };
}
