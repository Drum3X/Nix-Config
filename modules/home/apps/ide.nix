{ pkgs, ... }: {
  # For courses: compilers and language servers (clangd for C, jdtls for
  # Java). JDK 25 is the one jdtls runs on; the default jdk (21) would be a
  # second, 420 MB download.
  home.packages = with pkgs; [
    gcc
    jdk25
    clang-tools
    jdt-language-server
  ];
}
