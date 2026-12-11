{ ... }: {
  imports = [
    ./desktop/agentwm
    ./desktop/mime.nix

    ./theme/cursor.nix

    ./apps/browsers.nix
    ./apps/passwords.nix
    ./apps/media.nix
    ./apps/agents.nix
    ./apps/mail.nix
    ./apps/chat.nix
    ./apps/notes.nix
    ./apps/ide.nix
    ./apps/kioku.nix

    ./terminal/cli.nix
    ./terminal/git.nix
  ];

  programs.home-manager.enable = true;
}
