{
  imports = [
    ../shared/mcp.nix
    ../shared/packages.nix
  ];

  programs.claude-code = {
    enable = true;
    enableMcpIntegration = true;
    mutableSettings = true;
    context = ../shared/context.md;
  };
}
