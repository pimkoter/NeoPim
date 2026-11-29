{ pkgs, ... }:

let
  templateDir = ./templates;
  templates = builtins.readDir templateDir;
  luaFiles = builtins.filter (
    name: templates.${name} == "regular" && builtins.match ".*\\.lua" name != null
  ) (builtins.attrNames templates);

  luaConfig = builtins.concatStringsSep "\n" (
    map (name: builtins.readFile (templateDir + "/${name}")) luaFiles
  );
in
{
  vim = {
    extraPlugins.overseer.package = pkgs.vimPlugins.overseer-nvim;
    luaConfigRC.overseer = (builtins.readFile ./overseer.lua) + luaConfig;

    keymaps = [
      {
        key = "<leader>or";
        mode = "n";
        action = "<cmd>OverseerRun<CR>";
        desc = "Run oveerseer test";
        silent = true;
      }
      {
        key = "<leader>ot";
        mode = "n";
        action = "<cmd>OverseerToggle<CR>";
        desc = "Toggle overseer menu";
        silent = true;
      }
    ];
  };
}
