-- Opens the current document with sops using :sops
vim.api.nvim_create_user_command("sops", function()
  local file = vim.api.nvim_buf_get_name(0)

  if file == "" then
    vim.notify("No file associated with current buffer", vim.log.levels.ERROR)
    return
  end

  vim.command("edit " .. vim.fn.fnnameescape(file))

  vim.fn.jobstart({ "sops", file }, {
    on_exit = function(_, exit_code)
      if exit_code ~= 0 then
        vim.notify("Sops failed to open file", vim.log.levels.ERROR)
      end
    end,
  })
end, {
  desc = "Open current file with sops",
})
