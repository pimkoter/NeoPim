{
  vim.languages = {
    nix = {
      enable = true;
      format.type = [ "nixfmt" ];
      lsp = {
        enable = true;
        servers = [ "nixd" ];
      };
    };
  };
}
