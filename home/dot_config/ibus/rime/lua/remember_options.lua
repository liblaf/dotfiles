-- AI-generated.
--
-- Save options listed in switcher/save_options whenever they change.
-- In librime, ascii_composer and key_binder toggle session options without
-- persisting them to user.yaml (https://github.com/rime/librime/issues/1013).
-- Switcher::RestoreSavedOptions restores them natively on startup.
-- API: https://github.com/hchunhui/librime-lua/blob/master/src/types.cc
-- luacheck: read globals Switcher rime_api

local processor = {}
local kNoop = 2

function processor.init(env)
	-- The callback keeps the switcher alive while it uses the borrowed user_config.
	local switcher = Switcher(env.engine)
	local user_config = switcher.user_config
	local user_path = rime_api.get_user_data_dir() .. "/user.yaml"

	local function save_option(context, name)
		if not switcher:is_auto_save(name) then
			return
		end

		local path = "var/option/" .. name
		local value = context:get_option(name)
		if user_config:get_bool(path) == value then
			return
		end

		assert(user_config:set_bool(path, value), "Failed to set Rime option " .. name)
		assert(user_config:save_to_file(user_path), "Failed to save " .. user_path)
	end

	env.connection = env.engine.context.option_update_notifier:connect(save_option)
end

function processor.fini(env)
	env.connection:disconnect()
	env.connection = nil
end

function processor.func()
	return kNoop
end

return processor
