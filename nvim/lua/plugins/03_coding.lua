local keymaps = require("config.keymaps")
local util = require("config.util")

local snippet_path = util.config_path("lua/plugins/luasnip")

return {
	-- leap
	{
		"folke/flash.nvim",
		version = false,
		event = "VeryLazy",
		---@type Flash.Config
		opts = {

			modes = {
				char = {
					enabled = true,
					keys = { "f", "F", "t", "T" },
					char_actions = function(motion)
						return {
							[motion:lower()] = "next",
							[motion:upper()] = "prev",
						}
					end,
				},
			},
		},
		keys = keymaps.leap,
	},
	-- snippets
	{
		"L3MON4D3/LuaSnip",
		version = "v2.*",
		build = "make install_jsregexp",
			config = function()
				require("luasnip").config.set_config({
					enable_autosnippets = true,
					cut_selection_keys = "<A-s>",
					keep_roots = false,
					link_roots = false,
					link_children = false,
					exit_roots = true,
				-- Event on which to check for exiting a snippet's region
				region_check_events = "InsertEnter,CursorMoved",
				delete_check_events = "InsertLeave",
				update_events = "TextChanged,TextChangedI",
				ext_opts = {
					[require("luasnip.util.types").choiceNode] = {
						active = {
							virt_text = { { "●", "GruvboxOrange" } },
						},
					},
				},
			})
			require("luasnip.loaders.from_lua").lazy_load({
				paths = { snippet_path },
				fs_event_providers = { libuv = true },
			})
			local auto_expand = require("luasnip").expand_auto
			require("luasnip").expand_auto = function(...)
				vim.o.undolevels = vim.o.undolevels
				auto_expand(...)
			end
		end,
	},

	-- surround
	{
		"kylechui/nvim-surround",
		version = "*", -- Use for stability; omit to use `main` branch for the latest features
		event = "VeryLazy",
		config = function()
			require("nvim-surround").setup({
				-- Configuration here, or leave empty to use defaults
			})
		end,
	},

	-- auto pairs
	{
		"echasnovski/mini.pairs",
		event = "InsertEnter",
		opts = {},
	},

	--{
	--    "mg979/vim-visual-multi",
	--},
	--{
	--    "tpope/vim-repeat",
	--}
}
