{ inputs }: {
  default = final: prev: {
    # AI coding agents from llm-agents.nix: pkgs.llm-agents.<name>.
    llm-agents = inputs.llm-agents.packages.${final.stdenv.hostPlatform.system};
  };
}
