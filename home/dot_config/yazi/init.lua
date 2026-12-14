-- luacheck: read globals Status ui ya

-- ref: <https://yazi-rs.github.io/docs/tips#symlink-in-status>
local function symlink_target(self)
	local hovered = self._current.hovered
	local target = hovered and hovered.link_to
	if not target then
		return ""
	end
	return " -> " .. tostring(target)
end

-- ref: <https://yazi-rs.github.io/docs/tips#user-group-in-status>
local function owner_and_group(self)
	local hovered = self._current.hovered
	if not hovered or ya.target_family() ~= "unix" then
		return ""
	end

	local attributes = hovered.cha
	local owner = ya.user_name(attributes.uid) or tostring(attributes.uid)
	local group = ya.group_name(attributes.gid) or tostring(attributes.gid)
	return ui.Line({
		ui.Span(owner):fg("magenta"),
		":",
		ui.Span(group):fg("magenta"),
		" ",
	})
end

Status:children_add(symlink_target, 3300, Status.LEFT)
Status:children_add(owner_and_group, 500, Status.RIGHT)

-- ref: <https://github.com/yazi-rs/plugins/tree/main/full-border.yazi>
require("full-border"):setup()

-- ref: <https://github.com/yazi-rs/plugins/tree/main/git.yazi>
require("git"):setup({
	-- Order of status signs showing in the linemode
	order = 1500,
})
