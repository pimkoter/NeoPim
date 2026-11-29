local overseer = require("overseer")

-- Shared output components
local output_components = {
  {
    "open_output",
    direction = "vertical",
    on_start = "always",
    focus = true,
  },
  {
    "on_output_quickfix",
    open = false,
  },
  "default",
}

-- Runner configurations
local runners = {
  nix = { cmd = "nix", args = { "eval", "--file" } },
  lua = { cmd = "lua" },
  python = { cmd = "python3" },
  java = { cmd = "java" },
  javascript = { cmd = "node" },
  typescript = { cmd = "npx", args = { "tsx" } },
  sh = { cmd = "bash" },
  bash = { cmd = "bash" },
  rust = { cmd = "cargo", args = { "run" }, use_file = false },
  go = { cmd = "go", args = { "run" } },

  c = {
    cmd = "gcc",
    args = { "-Wall", "-Wextra", "-std=c17" },
    compile_and_run = true,
  },

  cpp = {
    cmd = "g++",
    args = { "-Wall", "-Wextra", "-std=c++20" },
    compile_and_run = true,
  },
}

-- Compile to $1, run it, clean up and keep the exit status
local compile_and_run_script = [[
out=$1; shift
"$@" -o "$out" && "$out"
status=$?
rm -f "$out"
exit "$status"
]]

-- Friendly error task
local function error_task(message)
  return {
    cmd = "sh",
    args = { "-c", 'printf "%s\\n" "$1" >&2; exit 1', "sh", message },
    components = vim.deepcopy(output_components),
  }
end

-- Shared task builder
local function make_task(cmd, args, cwd)
  return {
    cmd = cmd,
    args = args,
    cwd = cwd,
    components = vim.deepcopy(output_components),
  }
end

-- Build task
local function build_task(runner, file)
  local cwd = vim.fn.fnamemodify(file, ":h")

  -- Compile and execute C/C++
  if runner.compile_and_run then
    local args = {
      "-c",
      compile_and_run_script,
      "sh", -- $0
      vim.fn.tempname(), -- $1: output binary
      runner.cmd,
    }

    vim.list_extend(args, runner.args or {})
    args[#args + 1] = file

    return make_task("sh", args, cwd)
  end

  -- Normal execution
  local args = vim.deepcopy(runner.args or {})

  if runner.use_file ~= false then
    args[#args + 1] = file
  end

  return make_task(runner.cmd, args, cwd)
end

-- Register template
overseer.register_template({
  name = "Run: Current file",
  desc = "Run current file with output on the right",

  condition = {
    filetype = vim.tbl_keys(runners),
  },

  builder = function()
    local file = vim.fn.expand("%:p")
    local ft = vim.bo.filetype
    local runner = runners[ft]

    -- Validate filename
    if file == "" then
      return error_task("No valid file to run")
    end

    -- Save unsaved changes
    local saved, err = pcall(vim.cmd, "silent update")
    if not saved then
      return error_task("Could not save file: " .. tostring(err))
    end

    -- Validate file
    if vim.fn.filereadable(file) ~= 1 then
      return error_task("No valid file to run")
    end

    -- Validate runner
    if not runner then
      return error_task("No runner configured for filetype: " .. ft)
    end

    -- Validate executable
    if vim.fn.executable(runner.cmd) ~= 1 then
      return error_task("Missing executable: " .. runner.cmd)
    end

    return build_task(runner, file)
  end,
})
