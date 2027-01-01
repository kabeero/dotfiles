if os.getenv("NVIM") then
	require("toggle-pane"):entry("min-preview")
end

require("git"):setup()
require("full-border"):setup({ set = ui.Border.ROUNDED })

require("bookmarks"):setup({
	persist = "all",
	last_directory = { enable = true, persist = false, mode = "dir" },
})
