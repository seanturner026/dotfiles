-- Lines up the columns of multi-line `mat(...)` calls in Typst. Only the spaces after a row's
-- commas change, so the rendered maths can't. A matrix without one row per line is left alone.
local M = {}

local OPEN = { ["("] = true, ["["] = true, ["{"] = true, ["⟨"] = true, ["⌈"] = true, ["⌊"] = true, ["⟦"] = true }
local CLOSE = { [")"] = true, ["]"] = true, ["}"] = true, ["⟩"] = true, ["⌉"] = true, ["⌋"] = true, ["⟧"] = true }

-- The end of the block comment opening at i; they nest.
local function block_comment_end(s, i)
    local depth, at = 1, i + 2
    while depth > 0 do
        local p = s:find("[/*][/*]", at)
        if not p then
            return #s
        end
        local token = s:sub(p, p + 1)
        if token == "/*" then
            depth, at = depth + 1, p + 2
        elseif token == "*/" then
            depth, at = depth - 1, p + 2
        else
            at = p + 1
        end
    end
    return at - 1
end

-- The last byte of the escape, comment or raw text starting at i, or nil if none does.
local function opaque_end(s, i)
    local two = s:sub(i, i + 1)
    if two:sub(1, 1) == "\\" then
        return i + 1
    elseif two == "//" then
        return (s:find("\n", i, true) or #s + 1) - 1
    elseif two == "/*" then
        return block_comment_end(s, i)
    end
    local ticks = s:match("^`+", i)
    if ticks and #ticks ~= 2 then
        local _, close = s:find(ticks, i + #ticks, true)
        return close
    end
end

local function string_end(s, i)
    local at = i + 1
    while at <= #s do
        local c = s:sub(at, at)
        if c == '"' then
            return at
        end
        at = at + (c == "\\" and 2 or 1)
    end
    return #s
end

-- Reads a mat's arguments from just after its "(". Returns one entry per line, or nil if
-- something spans lines or the call never closes.
local function read_lines(s, from)
    local line = { from = from, commas = {}, semis = {} }
    local lines, depth, i = { line }, 0, from
    while i <= #s do
        local char = s:match("^[%z\1-\127\194-\244][\128-\191]*", i) or s:sub(i, i)
        local stop = char == '"' and string_end(s, i) or opaque_end(s, i)
        if stop then
            if s:sub(i, stop):find("\n", 1, true) then
                return nil
            end
            if s:find("^/[/*]", i) then
                line.comment = line.comment or i
            end
            i = stop + 1
        else
            if OPEN[char] then
                depth = depth + 1
            elseif CLOSE[char] then
                if depth == 0 then
                    line.to = i - 1
                    return char == ")" and lines or nil
                end
                depth = depth - 1
            elseif char == "\n" then
                if depth > 0 then
                    return nil
                end
                line.to = i - 1
                line = { from = i + 1, commas = {}, semis = {} }
                table.insert(lines, line)
            elseif depth == 0 and char == "," then
                table.insert(line.commas, i)
            elseif depth == 0 and char == ";" then
                table.insert(line.semis, i)
            elseif depth == 0 and char == ":" then
                line.named = true -- `delim: "["`, not a row
            end
            i = i + #char
        end
    end
end

-- The lines that are rows, or nil unless every row has a line of its own.
local function rows_of(s, lines)
    if #lines < 2 or s:sub(lines[1].from, lines[1].to):find("%S") then
        return nil
    end
    local rows, ended = {}, true
    for _, line in ipairs(lines) do
        local code_to = line.comment and line.comment - 1 or line.to
        local code = s:sub(line.from, code_to)
        if code:find("%S") and not line.named then
            local semi = line.semis[1]
            local mid_comment = line.comment and s:sub(line.comment, line.to):find("^/%*")
            if not ended or #line.semis > 1 or mid_comment or (semi and s:sub(semi + 1, code_to):find("%S")) then
                return nil
            end
            ended = semi ~= nil
            table.insert(rows, line)
        elseif line.named and not ended then
            return nil
        end
    end
    return rows
end

-- Adds to edits the spaces each comma of rows needs after it.
local function align_rows(s, rows, edits)
    local widths = {}
    for _, row in ipairs(rows) do
        row.cells = {}
        local start = s:find("%S", row.from)
        for col, comma in ipairs(row.commas) do
            row.cells[col] = vim.api.nvim_strwidth(s:sub(start, comma - 1))
            widths[col] = math.max(widths[col] or 0, row.cells[col])
            start = s:find("%S", comma + 1)
        end
    end
    for _, row in ipairs(rows) do
        for col, comma in ipairs(row.commas) do
            local _, space_end = s:find("^[ \t]*", comma + 1)
            if space_end < row.to and s:sub(space_end + 1, space_end + 1) ~= ";" then
                table.insert(edits, { from = comma + 1, to = space_end, count = widths[col] - row.cells[col] + 1 })
            end
        end
    end
end

---@param lines string[]
---@return string[]
function M.align(lines)
    local s = table.concat(lines, "\n")
    local edits, i = {}, 1
    while i <= #s do
        local stop = opaque_end(s, i)
        if stop then
            i = stop + 1
        elseif s:find("^mat%(", i) and not s:sub(math.max(i - 1, 1), i - 1):find("[%w_.-]") then
            i = i + 4 -- not past the call: a cell can hold another mat
            local body = read_lines(s, i)
            local rows = body and rows_of(s, body)
            if rows then
                align_rows(s, rows, edits)
            end
        else
            i = i + 1
        end
    end
    table.sort(edits, function(a, b)
        return a.from > b.from
    end)
    for _, e in ipairs(edits) do
        s = s:sub(1, e.from - 1) .. (" "):rep(e.count) .. s:sub(e.to + 1)
    end
    return vim.split(s, "\n", { plain = true })
end

return M
