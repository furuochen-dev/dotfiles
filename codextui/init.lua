-- Personal settings aligned with Kitty, lualine, Telescope, and nvim-cmp.
local character_motion = {
  f = "find_character",
  F = "find_character_backward",
  t = "till_character",
  T = "till_character_backward",
  [";"] = "repeat_character_find",
  [","] = "reverse_character_find",
}
local black_hole_delete = { action = "delete", register = "_" }

local function with_character_motion(keys)
  for key, action in pairs(character_motion) do
    keys[key] = action
  end
  return keys
end

return {
  remote = os.getenv("CODEXTUI_TRANSPORT") == "stdio" and {} or { url = "unix://" },
  leader = " ",
  timeoutlen = 500,
  key_hint_delay_ms = 120,
  key_hint_groups = {
    ["<leader>e"] = "Sessions",
    ["<leader>f"] = "Files",
    ["<leader>n"] = "Search",
    ["<leader>s"] = "Windows",
    ["<leader>W"] = "Workspace",
    ["<C-w>"] = "Windows",
  },
  cursor_trail_ms = 110,
  cursor_trail_colors = { background = "#1E1E2E", accent = "#F5E0DC" },
  chinese_word_motion = true,
  rime = {
    address = "127.0.0.1:9258",
    shared_data_dir = "~/.local/state/codextui/rime/share/rime-data",
    user_data_dir = "~/.local/state/codextui/rime-user",
  },
  registers = { change = "+", yank = "+", delete = "+", paste = "+" },
  mode_colors = {
    foreground = "#112638",
    normal = "#65D1FF",
    insert = "#3EFFDC",
    visual = "#FF61EF",
  },
  history_colors = {
    body = "#E1E6FA", user = "#A9CBFF", assistant = "#A4F0DF", command = "#FFE6A3",
    changes = "#BDF6C7", plan = "#DCC3FF", notice = "#BAC2DE",
    user_header_background = "#313244", code_background = "#181825",
  },
  keymaps = {
    global_normal = {
      ["<leader>ff"] = "find_files",
      ["<leader>fd"] = "find_directories",
      ["<leader>fr"] = "find_recent_files",
      ["<leader>fs"] = "grep_workspace",
      ["<leader>nh"] = "clear_search_highlights",
      ["<leader>Wr"] = "restore_workspace",
      ["<leader>Ws"] = "save_workspace",
    },
    composer = {
      insert = { [";f"] = "toggle_rime", [";;"] = "toggle_rime" },
      normal = with_character_motion({
        ["<leader>fc"] = "grep_word_at_cursor",
        ["<leader>d"] = black_hole_delete,
      }),
      visual = with_character_motion({ ["<leader>d"] = black_hole_delete }),
    },
    transcript = {
      normal = with_character_motion({ ["<leader>fc"] = "grep_word_at_cursor" }),
      visual = character_motion,
    },
    window = {
      ["<leader>se"] = "equalize_windows",
      ["<leader>sx"] = "close_window",
      ["<leader>sm"] = "toggle_window_zoom",
    },
    preview = {
      ["]h"] = "next_diff_hunk",
      ["[h"] = "previous_diff_hunk",
    },
    palette = {
      [";f"] = "toggle_rime",
      [";;"] = "toggle_rime",
      ["<C-n>"] = "down",
      ["<C-p>"] = "up",
    },
    completion = { ["<C-e>"] = "cancel" },
    file_palette = {
      ["<Tab>"] = "mark_result_next",
      ["<S-Tab>"] = "mark_result_previous",
      ["<C-q>"] = "send_to_quickfix",
    },
  },
}
