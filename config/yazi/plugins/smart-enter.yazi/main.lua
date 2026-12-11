--- @since 25.5.31
--- @sync entry
-- l / right arrow, as in lf: enter a directory, open a file (only the hovered one).
-- Same behavior as yazi-rs/plugins:smart-enter, kept local instead of installed.

return {
	entry = function()
		local h = cx.active.current.hovered
		ya.emit(h and h.cha.is_dir and "enter" or "open", { hovered = true })
	end,
}
