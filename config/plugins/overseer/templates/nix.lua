local overseer = require("overseer")
overseer.register_template({
  name = "Nix: Flake check",
  desc = "Check the current file's flake",

  condition = {
    filetype = { "nix" },
  },

  builder = function()
    local flake = vim.fs.find("flake.nix", {
      upward = true,
      path = vim.fn.expand("%:p:h"),
    })[1]

    assert(flake, "No flake.nix found")

    return {
      cmd = { "nix" },
      args = { "flake", "check" },
      cwd = vim.fs.dirname(flake),
      components = { { "on_output_quickfix", open = true }, "default" },
    }
  end,
})
