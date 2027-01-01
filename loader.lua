--// hermanos-loader v1.0
--// Load in any executor:
--//   loadstring(game:HttpGet("https://raw.githubusercontent.com/Donan123ooo/hermanos-loader/main/loader.lua"))()
--// GUI: key input, mode presets, dump toggle, load button, log.

local CONFIG = {
    Dir     = "lrm_dump",
    Title   = "Hermanos Hub",
    Version = "v1.1",
    Repo    = "Donan123ooo/hermanos-loader",
    Presets = {
        { Name = "PVP",  Mode = "PVP",  Url = "https://api.luarmor.net/files/v4/loaders/c07baff8edfc24b30c9f2a74218199d1.lua" },
        { Name = "FARM", Mode = "FARM", Url = "https://api.luarmor.net/files/v4/loaders/0c4940bf7e2a0b5130d3a83446c00f14.lua" },
    },
}

local function getGenv()
    if type(getgenv) == "function" then
        local ok, g = pcall(getgenv)
        if ok and type(g) == "table" then return g end
    end
    return _G
end
local GENV = getGenv()

if GENV.__HERMANOS_LOADER_GUI then
    pcall(function() GENV.__HERMANOS_LOADER_GUI:Destroy() end)
    GENV.__HERMANOS_LOADER_GUI = nil
end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local function makeRoot()
    local sg = Instance.new("ScreenGui")
    sg.Name = "HermanosLoaderGui"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 2147483647
    pcall(function() sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
    pcall(function()
        local h = gethui and gethui() or nil
        if h then sg.Parent = h end
    end)
    if not sg.Parent then
        pcall(function() sg.Parent = game:GetService("CoreGui") end)
    end
    if not sg.Parent then
        pcall(function() sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end)
    end
    return sg
end

local function mk(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, c in ipairs(children or {}) do c.Parent = o end
    return o
end

-- ===== state =====
local state = {
    key        = "",
    url        = CONFIG.Presets[1].Url,
    mode       = CONFIG.Presets[1].Mode,
    dump       = true,
    hooksReady = false,
    busy       = false,
}

-- ===== file helpers =====
local function ensureDir()
    if type(isfolder) == "function" and not isfolder(CONFIG.Dir) then
        pcall(makefolder, CONFIG.Dir)
    end
end
ensureDir()

local function saveFile(path, content)
    if type(writefile) ~= "function" then return false end
    local ok = pcall(writefile, path, content)
    return ok
end

-- ===== GUI =====
local C = {
    bg      = Color3.fromRGB(30, 34, 46),
    panel   = Color3.fromRGB(44, 50, 68),
    border  = Color3.fromRGB(80, 90, 120),
    accent  = Color3.fromRGB(96, 118, 255),
    accent2 = Color3.fromRGB(46, 204, 143),
    text    = Color3.fromRGB(242, 245, 252),
    dim     = Color3.fromRGB(172, 180, 198),
    red     = Color3.fromRGB(240, 82, 82),
}

local main = mk("Frame", {
    Name            = "HermanosLoader",
    Size            = UDim2.new(0, 430, 0, 420),
    Position        = UDim2.new(0.5, -215, 0.5, -210),
    BackgroundColor3 = C.bg,
    BorderColor3    = C.border,
    BorderSizePixel = 1,
    Draggable       = false,
    Active          = true,
    ZIndex          = 50,
})
main:SetAttribute("__hermanos_loader", true)

local uiCorners = mk("UICorner", { CornerRadius = UDim.new(0, 10) }, {})
uiCorners.Parent = main

local titleBar = mk("Frame", {
    Size              = UDim2.new(1, 0, 0, 40),
    BackgroundColor3  = C.panel,
    BorderSizePixel   = 0,
}, {})
titleBar.Parent = main
mk("UICorner", { CornerRadius = UDim.new(0, 10) }, { Parent = titleBar })

local titleDot = mk("Frame", {
    Size = UDim2.new(0, 8, 0, 20), Position = UDim2.new(0, 12, 0, 10),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
}, {})
titleDot.Parent = titleBar
mk("UICorner", { CornerRadius = UDim.new(0, 4) }, { Parent = titleDot })

local titleLabel = mk("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0), Position = UDim2.new(0, 28, 0, 0),
    BackgroundTransparency = 1, Text = CONFIG.Title .. "  " .. CONFIG.Version,
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
}, {})
titleLabel.Parent = titleBar

local minBtn = mk("TextButton", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -66, 0, 6),
    BackgroundColor3 = C.border, Text = "-", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = true,
    BorderSizePixel = 0,
}, {})
minBtn.Parent = titleBar
mk("UICorner", { CornerRadius = UDim.new(0, 6) }, { Parent = minBtn })

local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -34, 0, 6),
    BackgroundColor3 = C.red, Text = "x", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = true,
    BorderSizePixel = 0,
}, {})
closeBtn.Parent = titleBar
mk("UICorner", { CornerRadius = UDim.new(0, 6) }, { Parent = closeBtn })

local body = mk("Frame", {
    Size = UDim2.new(1, -24, 1, -52), Position = UDim2.new(0, 12, 0, 46),
    BackgroundTransparency = 1,
}, {})
body.Parent = main

local function label(text, y, size)
    local l = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, y),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.dim,
        Font = Enum.Font.GothamMedium, TextSize = size or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, {})
    l.Parent = body
    return l
end

local function textBox(placeholder, y, text)
    local t = mk("TextBox", {
        Size = UDim2.new(1, 0, 0, 34), Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = C.panel, BorderColor3 = C.border, BorderSizePixel = 1,
        Text = text or "", PlaceholderText = placeholder, PlaceholderColor3 = C.dim,
        TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        ClipsDescendants = true,
    }, {})
    t.Parent = body
    mk("UICorner", { CornerRadius = UDim.new(0, 6) }, { Parent = t })
    local pad = mk("UIPadding", {
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
    }, {})
    pad.Parent = t
    return t
end

label("SCRIPT KEY (Luarmor)", 0)
local keyBox = textBox("dán script_key vào đây...", 18)
keyBox.Text = state.key

label("LOADER URL", 60)
local urlBox = textBox("https://...", 78)
urlBox.Text = state.url

local log -- forward declaration (used by preset buttons below)

-- presets
local presetRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 0, 118),
    BackgroundTransparency = 1,
}, {})
presetRow.Parent = body

local function presetBtn(p, idx)
    local b = mk("TextButton", {
        Size = UDim2.new(0, 64, 0, 30), Position = UDim2.new(0, (idx - 1) * 70, 0, 0),
        BackgroundColor3 = C.panel, Text = p.Name, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0,
        AutoButtonColor = true,
    }, {})
    b.Parent = presetRow
    mk("UICorner", { CornerRadius = UDim.new(0, 6) }, { Parent = b })
    b.MouseButton1Click:Connect(function()
        state.mode = p.Mode
        state.url = p.Url
        urlBox.Text = p.Url
        GENV.script_mode = p.Mode
        log("preset", p.Name)
    end)
    return b
end
for i, p in ipairs(CONFIG.Presets) do presetBtn(p, i) end

local dumpBtn = mk("TextButton", {
    Size = UDim2.new(0, 150, 0, 30), Position = UDim2.new(0, 150, 0, 0),
    BackgroundColor3 = C.accent2, Text = "DUMP: ON", TextColor3 = C.bg,
    Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0,
    AutoButtonColor = true,
}, {})
dumpBtn.Parent = presetRow
mk("UICorner", { CornerRadius = UDim.new(0, 6) }, { Parent = dumpBtn })

local loadBtn = mk("TextButton", {
    Size = UDim2.new(1, 0, 0, 40), Position = UDim2.new(0, 0, 0, 156),
    BackgroundColor3 = C.accent, Text = "LOAD", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 15, BorderSizePixel = 0,
    AutoButtonColor = true,
}, {})
loadBtn.Parent = body
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, { Parent = loadBtn })

local statusLbl = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 0, 204),
    BackgroundTransparency = 1, Text = "ready", TextColor3 = C.dim,
    Font = Enum.Font.GothamMedium, TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, {})
statusLbl.Parent = body

local logFrame = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -232), Position = UDim2.new(0, 0, 0, 232),
    BackgroundColor3 = Color3.fromRGB(16, 18, 26), BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, {})
logFrame.Parent = body
mk("UICorner", { CornerRadius = UDim.new(0, 6) }, { Parent = logFrame })

local logLayout = mk("UIListLayout", {
    Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder,
}, {})
logLayout.Parent = logFrame
mk("UIPadding", {
    PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
    PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
}, { Parent = logFrame })

local logCount = 0
log = function(...)
    local parts = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        local s = tostring(v)
        if #s > 300 then s = s:sub(1, 300) .. "...<" .. #s .. ">" end
        parts[#parts + 1] = s
    end
    local line = table.concat(parts, " ")
    print("[lrm]", line)
    logCount = logCount + 1
    local lb = mk("TextLabel", {
        Size = UDim2.new(1, -8, 0, 16), BackgroundTransparency = 1,
        Text = "[" .. logCount .. "] " .. line, TextColor3 = C.dim,
        Font = Enum.Font.Code, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = logCount,
    }, {})
    lb.Parent = logFrame
    -- keep last 60 lines
    if logCount > 60 then
        for _, ch in ipairs(logFrame:GetChildren()) do
            if ch:IsA("TextLabel") and ch.LayoutOrder <= logCount - 60 then
                ch:Destroy()
            end
        end
    end
    logFrame.CanvasPosition = Vector2.new(0, 1e6)
end

local function status(text, color)
    statusLbl.Text = "status: " .. text
    statusLbl.TextColor3 = color or C.dim
end

-- ===== drag / buttons =====
local dragging, dragStart, startPos
titleBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inp.Position
        startPos = main.Position
        inp.Changed:Connect(function()
            if inp.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local minimized = false
local fullH = 420
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    minBtn.Text = minimized and "+" or "-"
    body.Visible = not minimized
    main.Size = UDim2.new(0, 430, 0, minimized and 42 or fullH)
end)
closeBtn.MouseButton1Click:Connect(function()
    pcall(function() main:Destroy() end)
    GENV.__HERMANOS_LOADER_GUI = nil
end)

keyBox:GetPropertyChangedSignal("Text"):Connect(function()
    state.key = keyBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
end)
urlBox:GetPropertyChangedSignal("Text"):Connect(function()
    state.url = urlBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
end)

-- ===== hooks / dumper =====
local seq = 0
local trace = {}

local function traceFlush()
    saveFile(CONFIG.Dir .. "/http_trace.log", table.concat(trace, "\n"))
end

local function dumpSource(src, via)
    if not state.dump then return end
    if type(src) ~= "string" or #src < 2000 then return end
    seq = seq + 1
    local path = string.format("%s/chunk_%03d_%s.lua", CONFIG.Dir, seq, via)
    local ok = saveFile(path, src)
    log("DUMP", via, #src, ok and path or "WRITE_FAIL")
end

local function traceAdd(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
    trace[#trace + 1] = table.concat(parts, " ")
end

local function hookWrong(container, key, label)
    local orig = container[key]
    if type(orig) ~= "function" then return end
    local function wrapper(...)
        local src = ...
        if type(src) == "string" and #src > 2000 then dumpSource(src, label) end
        return orig(...)
    end
    local ok, old = pcall(hookfunction, orig, wrapper)
    if ok and old then
        log("HOOK", label)
    else
        local ok2 = pcall(function() container[key] = wrapper end)
        log(ok2 and "WRAP" or "FAIL_HOOK", label)
    end
end

local function hookWrongHttp(container, key, label)
    local orig = container[key]
    if type(orig) ~= "function" then return end
    local function wrapper(a, b, ...)
        local url, method
        if type(a) == "table" then
            url = a.Url or a.url
            method = a.Method or a.method
        else
            url = a
            method = type(b) == "table" and (b.Method or b.method) or nil
        end
        local urlS = tostring(url)
        if state.dump then
            log("HTTP", label, tostring(method or "GET"), urlS)
            traceAdd("HTTP", label, tostring(method or "GET"), urlS)
        end
        local ok, res = pcall(orig, a, b, ...)
        if not ok then
            if state.dump then
                log("HTTP-ERR", label, tostring(res))
                traceAdd("HTTP-ERR", label, tostring(res))
                traceFlush()
            end
            return res
        end
        local body = type(res) == "table" and (res.Body or res.body) or res
        if state.dump and type(body) == "string" then
            local path = string.format("%s/http_%03d_body.txt", CONFIG.Dir, seq + 1)
            saveFile(path, body)
            log("HTTP-RESP", label, #body, path)
            traceAdd("HTTP-RESP", label, #body, path)
            traceFlush()
        end
        return res
    end
    local ok, old = pcall(hookfunction, orig, wrapper)
    if ok and old then log("HOOK", label) else
        local ok2 = pcall(function() container[key] = wrapper end)
        log(ok2 and "WRAP" or "FAIL_HOOK", label)
    end
end

local function installHooks()
    if state.hooksReady then return end
    state.hooksReady = true

    if type(isfolder) == "function" then pcall(function()
        if not isfolder(CONFIG.Dir) then makefolder(CONFIG.Dir) end
    end) end

    local env = getfenv and getfenv() or _G
    if type(env) == "table" then
        hookWrong(env, "loadstring", "loadstring")
        hookWrong(env, "load", "load")
    end
    pcall(function() hookWrongHttp(game, "HttpGet", "game.HttpGet") end)
    pcall(function() hookWrongHttp(game, "HttpGetAsync", "game.HttpGetAsync") end)
    local okHs, HS = pcall(function() return game:GetService("HttpService") end)
    if okHs and HS then
        pcall(function() hookWrongHttp(HS, "GetAsync", "HttpService.GetAsync") end)
        pcall(function() hookWrongHttp(HS, "RequestAsync", "HttpService.RequestAsync") end)
    end
    for _, name in ipairs({ "request", "http_request" }) do
        local envNow = (type(getfenv) == "function" and getfenv()) or _G
        local fn = type(envNow) == "table" and envNow[name] or GENV[name]
        if type(fn) == "function" then
            local wrapper = function(opts)
                local url = tostring(opts and (opts.Url or opts.url) or "?")
                local method = tostring(opts and (opts.Method or opts.method) or "GET")
                if state.dump then
                    log("HTTP", name, method, url)
                    traceAdd("HTTP", name, method, url)
                end
                local res = fn(opts)
                local body = type(res) == "table" and (res.Body or res.body) or res
                if state.dump and type(body) == "string" then
                    local p = string.format("%s/http_%03d_body.txt", CONFIG.Dir, seq + 1)
                    saveFile(p, body)
                    log("HTTP-RESP", name, #body, p)
                    traceAdd("HTTP-RESP", name, #body, p)
                    traceFlush()
                end
                return res
            end
            pcall(function() envNow[name] = wrapper end)
            if GENV ~= envNow then pcall(function() GENV[name] = wrapper end) end
            log("WRAP", name)
        end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local orig = syn.request
        local function synWrapper(opts)
            local url = tostring(opts and (opts.Url or opts.url) or "?")
            if state.dump then
                log("HTTP", "syn.request", tostring(opts and opts.Method or "GET"), url)
                traceAdd("HTTP", "syn.request", tostring(opts and opts.Method or "GET"), url)
            end
            local res = orig(opts)
            local body = type(res) == "table" and res.Body or res
            if state.dump and type(body) == "string" then
                local p = string.format("%s/http_%03d_body.txt", CONFIG.Dir, seq + 1)
                saveFile(p, body)
                log("HTTP-RESP", "syn.request", #body, p)
                traceAdd("HTTP-RESP", "syn.request", #body, p)
                traceFlush()
            end
            return res
        end
        pcall(function() syn.request = synWrapper end)
        log("WRAP", "syn.request")
    end
    log("hooks installed", CONFIG.Dir)
end

-- ===== load =====
local function loadHub()
    if state.busy then return end
    state.busy = true
    status("loading...", C.accent)
    local url = state.url
    if url == "" then
        state.busy = false
        status("url trống", C.red)
        return
    end
    if state.key ~= "" then
        GENV.script_key = state.key
        pcall(function() getgenv().script_key = state.key end)
    end
    GENV.script_mode = state.mode
    installHooks()

    task.spawn(function()
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if not ok then
            state.busy = false
            status("HttpGet fail: " .. tostring(body), C.red)
            log("HttpGet error", tostring(body))
            return
        end
        if type(body) ~= "string" or #body < 10 then
            state.busy = false
            status("body rỗng/không hợp lệ", C.red)
            return
        end
        log("fetched", #body, "bytes")
        local fn, cerr = loadstring(body, "hub")
        if not fn then
            state.busy = false
            status("loadstring fail: " .. tostring(cerr), C.red)
            return
        end
        local ok2, err = pcall(fn)
        state.busy = false
        if ok2 then
            status("loaded ok (mode " .. state.mode .. ")", C.accent2)
            log("hub returned")
        else
            status("error: " .. tostring(err), C.red)
            log("hub error", tostring(err))
        end
    end)
end

loadBtn.MouseButton1Click:Connect(loadHub)

dumpBtn.MouseButton1Click:Connect(function()
    state.dump = not state.dump
    dumpBtn.Text = state.dump and "DUMP: ON" or "DUMP: OFF"
    dumpBtn.BackgroundColor3 = state.dump and C.accent2 or C.panel
    dumpBtn.TextColor3 = state.dump and C.bg or C.text
    log("dump", state.dump and "ON" or "OFF")
end)

local root = makeRoot()
if not root.Parent then
    warn("[hermanos-loader] cannot parent GUI (no gethui/CoreGui/PlayerGui)")
end
GENV.__HERMANOS_LOADER_GUI = root
main.Parent = root

log("ready", CONFIG.Repo)
status("ready — nhập key rồi bấm LOAD")
installHooks()
