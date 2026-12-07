local overseer = require("overseer")

overseer.setup({
  template_dirs = {
    "./templates",
  },
  output = {
    use_terminal = true,
    preserve_output = true,
  },

  task_list = {
    direction = "bottom",

    min_height = 8,
    max_height = 12,

    render = function(task)
      return require("overseer.render").format_compact(task)
    end,

    separator = "─",
  },

  task_win = {
    padding = 1,
    border = "rounded",
  },

  form = {
    border = "rounded",
  },
})
