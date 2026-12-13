{ pkgs, ... }: {
  # The fonts Plasma used to install and pick: Noto for text, Hack for code.
  # Without them programs fell back to DejaVu Sans and, for monospace, a CJK
  # font. CJK and emoji cover what Noto Sans does not.
  fonts = {
    packages = with pkgs; [
      noto-fonts
      hack-font
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      # The family Liquid Glass UI (and so agentwm's shell) sets its text in.
      geist-font
    ];

    fontconfig.defaultFonts = {
      sansSerif = [ "Noto Sans" ];
      serif = [ "Noto Serif" ];
      monospace = [ "Hack" ];
      emoji = [ "Noto Color Emoji" ];
    };

    # causes more issues than it solves
    enableDefaultPackages = false;
  };
}
