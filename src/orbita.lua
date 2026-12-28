local git_available = __GIT_AVAILABLE__
local function counts()
    if not git_available then return "" end
    local pipe = io.popen('"__GIT_EXE__" --no-optional-locks status --porcelain=v1 --untracked-files=all 2>nul', 'r')
    if not pipe then return "" end
    local pending, staged, conflict = 0, 0, 0
    for line in pipe:lines() do
        local xy = line:sub(1,2)
        if xy:find("U") or xy=="AA" or xy=="DD" then
            conflict = conflict+1
        else
            if xy:sub(2,2) ~= " " then pending = pending+1 end
            if xy ~= "??" and xy:sub(1,1) ~= " " then staged = staged+1 end
        end
    end
    if not pipe:close() then return "" end
    local text = ""
    if conflict>0 then text = "\27[31m  ! "..conflict..(conflict==1 and " conflicto" or " conflictos") end
    if pending>0 then text = text.."\27[93m  ● "..pending..(pending==1 and " pendiente" or " pendientes") end
    if staged>0 then text = text.."\27[96m  ● "..staged..(staged==1 and " listo para commit" or " listos para commit") end
    return text=="" and "\27[96m  ✓ sin cambios" or text
end

local orbita = clink.promptfilter(10)
function orbita:filter(original)
    local suffix = ""
    local repo = git.getgitdir()
    if repo then
        local branch, detached = git.getbranch(repo, true)
        if branch == ".invalid" then branch, detached = git.getbranch(repo, false) end
        if branch and branch ~= "" then
            suffix = "\27[91m  " .. (detached and "@ " or "⑂ ") .. branch:gsub("%c","") .. counts()
        end
    end
    return "\27[90m╭─ \27[95m" .. os.getcwd() .. suffix .. "\27[0m\r\n\27[90m╰─ \27[96m❯ \27[0m", false
end

local pastel = clink.classifier(1)
function pastel:classify(commands)
    for _,command in ipairs(commands) do
        local s = command.line_state
        local first = s:getcommandwordindex()
        for i=first,s:getwordcount() do
            local info = s:getwordinfo(i)
            local word = s:getword(i)
            local color
            if i==first then color="93"
            elseif info.quoted then color="92"
            elseif word:match("^%-") or word:match("^/[%a?]") then color="96" end
            if color then command.classifications:applycolor(info.offset,info.length,color,true) end
        end
    end
end
