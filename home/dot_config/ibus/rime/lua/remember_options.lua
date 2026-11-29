-- AI-generated.
--
-- Save options listed in switcher/save_options whenever they change.
-- In librime, ascii_composer and key_binder toggle session options without
-- persisting them to user.yaml (https://github.com/rime/librime/issues/1013).
-- Switcher::RestoreSavedOptions restores them natively on startup.
-- API: https://github.com/hchunhui/librime-lua/blob/master/src/types.cc
local M = {}

local kNoop = 2

function M.init(env)
    -- Keep the switcher alive while using its user_config pointer.
    local switcher = Switcher(env.engine)
    local user_config = switcher.user_config
    local user_path = rime_api.get_user_data_dir() .. "/user.yaml"

    env.switcher = switcher
    env.connection = env.engine.context.option_update_notifier:connect(function(ctx, name)
        if not switcher:is_auto_save(name) then
            return
        end
        local path = "var/option/" .. name
        local value = ctx:get_option(name)
        if user_config:get_bool(path) ~= value then
            assert(user_config:set_bool(path, value))
            assert(user_config:save_to_file(user_path))
        end
    end)
end

function M.fini(env)
    env.connection:disconnect()
    env.connection = nil
    env.switcher = nil
end

function M.func()
    return kNoop
end

return M
