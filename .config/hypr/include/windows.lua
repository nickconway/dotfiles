if hl.plugin.darkwindow ~= nil then
    if BackgroundRed then
        hl.window_rule({
            match = { fullscreen = "false" },
            ["darkwindow:shade"] =
                "multi-chroma count=2 similarity[0]=0.1 similarity[1]=0.02 amount[0]=1.4 amount[1]=1.4 targetOpacity[0]=0.83 targetOpacity[1]=0.83 bg[0]=["
                .. BackgroundRed
                .. " "
                .. BackgroundGreen
                .. " "
                .. BackgroundBlue
                .. "] bg[1]=[0 0 0]",
        })
    end

    hl.window_rule({ match = { title = "^([Pp]icture(-| )in(-| )[Pp]icture)$" }, ["darkwindow:shade"] = "none" })
    hl.window_rule({ match = { class = "^(feh)$" }, ["darkwindow:shade"] = "none" })

    hl.window_rule({
        match = { content = "video" },
        opacity = "1.0 override 1.0 override",
        ["darkwindow:shade"] = "none",
    })

    hl.window_rule({
        match = {
            title = ".*(YouTube|Twitch|Netflix|Prime Video).*",
        },
        opacity = "1.0 override 1.0 override",
        ["darkwindow:shade"] = "none",
    })
end

hl.window_rule({
    match = {
        float = true,
    },
    rounding = 10,
    border_size = 1,
})

hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize", idle_inhibit = "fullscreen" })

hl.window_rule({ match = { class = "^(xwaylandvideobridge)$" }, opacity = "0.0 override", no_anim = true, no_initial_focus = true, max_size = { 1, 1 }, no_blur = true })

hl.window_rule({ match = { class = "^(xdg-desktop-portal-gtk)$" }, float = true })
hl.window_rule({ match = { class = "^(pinentry-gtk)$" }, float = true })

hl.window_rule({ match = { class = "^(chromium)$" }, opacity = "1.0 override 0.9 override" })

hl.window_rule({
    match = { class = "^(chromium)$, match:title ^(.*YouTube.*)$" },
    opacity = "1.0 override 1.0 override",
})

hl.window_rule({ match = { class = "^(zen)$" }, opacity = "1.0 override 0.9 override" })

hl.window_rule({
    match = { class = "^(zen)$, match:title ^(.*YouTube.*)$" },
    opacity = "1.0 override 1.0 override",
})

hl.window_rule({ match = { class = "^(Brave-browser-beta)$" }, opacity = "1.0 override 0.9 override" })

hl.window_rule({
    match = { class = "^(Brave-browser-beta)$, match:title ^(.*YouTube.*)$" },
    opacity = "1.0 override 1.0 override",
})

hl.window_rule({
    match = { title = "^([Pp]icture(-| )in(-| )[Pp]icture)$" },
    float = true,
    pin = true,
    opacity = "1.0 override",
    move = { "(monitor_w - window_w - 30)", "(monitor_h - window_h-30)" },
    no_initial_focus = true,
    keep_aspect_ratio = true
})

hl.window_rule({ match = { title = "^(Discord Popout)$" }, float = true, pin = true, opacity = "1.0 override", move = { "(monitor_w - window_w-30)", "(monitor_h - window_h-30)" }, no_initial_focus = true })

hl.window_rule({ match = { title = "^(_crx_.*)$" }, float = true })

hl.window_rule({ match = { title = "^(Floating Window - Show Me The Key)$" }, float = true, pin = true, no_blur = true, size = { 600, 64 }, move = { "(monitor_w - window_w - 30)", "(monitor_h - window_h-30)" } })

hl.window_rule({ match = { class = "^(steam)$, match:title ^(notificationtoasts)" }, no_initial_focus = true, pin = true })

hl.window_rule({ match = { class = "^(mpv)$" }, center = true, float = true, keep_aspect_ratio = true })
hl.window_rule({ match = { class = "^(feh)$" }, center = true, float = true, keep_aspect_ratio = true })
hl.window_rule({ match = { class = "^(com.gabm.satty)$" }, center = true, float = true, keep_aspect_ratio = true })

hl.window_rule({ match = { modal = "true" }, float = true })

hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, border_size = 0, rounding = 0 })
hl.window_rule({ match = { float = false, workspace = "f[1]s[false]" }, border_size = 0, rounding = 0 })

local game_classes = "^(steam_app|gamescope|lutris|com.moonlight).*$"
local game_mode_classes = { "steam_app.*", "gamescope.*", "lutris.*" }

hl.window_rule({
    workspace = "name:game",
    monitor = 0,
    opacity = "1.0 override",
    content = "game",
    decorate = false,
    sync_fullscreen = true,
    match = {
        class = game_classes,
        title = "^(.+)$",
        initial_title = "negative:^(.*\\\\home\\\\.*)$",
    },
})

hl.on("window.active", function()
    for _, w in ipairs(hl.get_windows()) do
        for _, c in ipairs(game_mode_classes) do
            if w.class:match(c) then
                GameMode(true)
                return
            end
        end
    end

    GameMode(false)
end)

hl.on("window.active", function(window)
    local ws = hl.get_active_workspace()

    if ws == nil
        or ws.tiled_layout ~= "scrolling"
        or window == nil
        or window.floating
        or window.workspace == nil
        or window.layout == nil
        or window.layout.name ~= "scrolling"
        or window.layout.column == nil
    then
        return
    end

    local max_index = 0
    local column_index = window.layout.column.index

    for _, w in ipairs(hl.get_windows({ workspace = ws })) do
        if
            not w.floating
            and w.workspace ~= nil
            and w.workspace.id == w.workspace.id
            and w.layout ~= nil
            and w.layout.name == "scrolling"
            and w.layout.column ~= nil
        then
            if w.layout.column.index > max_index then
                max_index = w.layout.column.index
            end
        end
    end

    if column_index > 0 and column_index ~= max_index then
        hl.config({ scrolling = { focus_fit_method = 0 } })
    else
        hl.config({ scrolling = { focus_fit_method = 1 } })
    end

    -- Handles cursor warping shennanigans with centered floating windows
    local cursor = hl.get_cursor_pos()
    if cursor ~= nil then
        hl.dispatch(hl.dsp.layout("focus l"))
        hl.dispatch(hl.dsp.layout("focus r"))
        hl.dispatch(hl.dsp.cursor.move({
            x = cursor.x,
            y = cursor.y,
        }))
    end
end)

hl.window_rule({ match = { class = "steam", title = "Friends List" }, float = true })

hl.window_rule({
    match = {
        class = "hyprfm",
    },
    float = true
})

local float_titles = { "Extension:.*Browser" }

hl.on("window.title", function(w)
    for _, t in ipairs(float_titles) do
        if w.title:match(t) then
            hl.dispatch(hl.dsp.window.float({ action = "enable", window = w }))
        end
    end
end)

hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, border_size = 0 })

hl.on("window.open", function(w)
    if not w.floating and hl.get_active_special_workspace() then
        hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace(), window = w }))
        hl.dispatch(hl.dsp.focus({ window = w }))
    end
end)

hl.on("window.open", function(w)
    if w.class ~= "zen" then return end
    if w.initial_title ~= "Zen Browser" then return end

    local browser_windows = hl.get_windows({ class = "zen" })
    if #browser_windows <= 1 then return end

    hl.dispatch(hl.dsp.window.float({ action = "set", window = w }))

    local sub
    sub = hl.on("window.title", function(tw)
        if tw.address ~= w.address then return end
        if tw.title == ""
            or tw.title == "Zen Browser"
            or tw.title == "about:blank"
            or tw.title:match("^about:.*Zen Browser$") then
            return
        end

        sub:remove()

        if tw.title:match("^Extension:") then
            hl.dispatch(hl.dsp.focus({ window = tw }))
        else
            hl.dispatch(hl.dsp.window.float({ action = "unset", window = tw }))
        end
    end)
end)
