-- pad icon left to avoid indicator cap overlap
function Entity:icon()
	local icon = th.icon:match(self._file, { hovered = self._file.is_hovered })
	if not icon then
		return ""
	elseif self._file.is_hovered then
		return " " .. icon.text .. " "
	else
		return ui.Line(" " .. icon.text .. " "):style(icon.style)
	end
end
