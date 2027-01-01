if os.getenv("NVIM") then
	require("toggle-pane"):entry("min-preview")
end

require("git"):setup()
require("full-border"):setup({ set = ui.Border.ROUNDED })

require("bookmarks"):setup({
	persist = "all",
	last_directory = { enable = true, persist = false, mode = "dir" },
})

Status:children_remove(2, Status.LEFT)
Status:children_add(function(self)
	local h = self._current and self._current.hovered
	local size = h and h:size()
	return ui.Span(string.format(" %8s ", size and ya.readable_size(size) or "-")):fg("blue"):dim()
end, 2000, Status.LEFT)
