{
  description = "Drum3X's NixOS config (KDE Plasma desktop).";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secure Boot: systemd-boot with signed unified kernel images. Pinned to a
    # release tag; it has no binary cache, so lzbt builds locally either way.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # F-Dpi (github.com/Drum3X/F-DPI): sing-box proxy and zapret DPI bypass.
    f-dpi = {
      url = "github:Drum3X/F-DPI";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # AI coding agents, updated daily (github.com/numtide/llm-agents.nix). Not
    # following nixpkgs: its binary cache only matches its own nixpkgs.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # agentwm (github.com/Drum3X/agentwm): the owner's tiling compositor that agents can
    # use; the "agentwm" login session.
    agentwm = {
      url = "github:Drum3X/agentwm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Kioku (github.com/Drum3X/kioku): second brain for Claude Code.
    kioku = {
      url = "github:Drum3X/kioku";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Weekly prebuilt nix-index database: `, foo` runs foo without installing
    # it, and command-not-found names the package that has it.
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Plasma settings (shortcuts, virtual desktops) from Home Manager.
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      myLib = import ./lib { inherit inputs self; };
    in
    {
      overlays = import ./overlays { inherit inputs; };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      nixosConfigurations = {
        nitro = myLib.mkHost {
          hostName = "nitro";
          inherit system;
        };
      };
    };
}
