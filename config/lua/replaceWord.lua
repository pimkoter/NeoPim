-- Replace word under cursor in current line
vim.keymap.set("n", "<leader>r", ":s/\\<<C-r><C-w>\\>//g<Left><Left>", { desc = "Replace word" })
