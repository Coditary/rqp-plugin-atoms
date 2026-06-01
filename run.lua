plugin = {}
plugin.fileExtensions = { ".zip", ".bin.zip", ".tar.gz", ".tgz" }

local PLUGIN_ID = "atoms"
local PLUGIN_NAME = "atoms"
local PLUGIN_VERSION = "0.1.0"
local RESULT_PREFIX = "REQPACK|"

local function trim(value)
    return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function lower(value)
    return trim(value):lower()
end

local function split_lines(value)
    local text = tostring(value or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    local lines = {}
    if text == "" then
        return lines
    end
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line ~= "" then
            lines[#lines + 1] = line
        end
    end
    return lines
end

local function join_path(...)
    local parts = {}
    for index = 1, select("#", ...) do
        local part = trim(select(index, ...) or "")
        if part ~= "" then
            if #parts == 0 then
                parts[#parts + 1] = part:gsub("[/\\]+$", "")
            else
                parts[#parts + 1] = part:gsub("^[/\\]+", ""):gsub("[/\\]+$", "")
            end
        end
    end
    if #parts == 0 then
        return "."
    end
    return table.concat(parts, "/")
end

local function dirname(path)
    local cleaned = trim(path or "")
    if cleaned == "" then
        return "."
    end
    local parent = cleaned:match("^(.*)/[^/]+$")
    if parent == nil or parent == "" then
        return "."
    end
    return parent
end

local function shell_quote(value)
    return "'" .. tostring(value or ""):gsub("'", "'\\''") .. "'"
end

local function scilab_quote(value)
    local text = tostring(value or "")
    text = text:gsub('"', '""')
    text = text:gsub("\r", " ")
    text = text:gsub("\n", " ")
    return '"' .. text .. '"'
end

local function read_field(value, key)
    if value == nil then
        return nil
    end
    local ok, result = pcall(function()
        return value[key]
    end)
    if ok then
        return result
    end
    return nil
end

local function sequence_values(value)
    if type(value) ~= "table" and type(value) ~= "userdata" then
        return {}
    end
    local items = {}
    local ok = pcall(function()
        for _, item in ipairs(value) do
            items[#items + 1] = item
        end
    end)
    if not ok then
        return {}
    end
    return items
end

local function first_nonempty(...)
    for index = 1, select("#", ...) do
        local value = select(index, ...)
        if value ~= nil then
            if type(value) == "string" then
                local cleaned = trim(value)
                if cleaned ~= "" then
                    return cleaned
                end
            else
                return value
            end
        end
    end
    return nil
end

local function object_flags(value)
    local raw = read_field(value, "flags")
    if type(raw) ~= "table" and type(raw) ~= "userdata" then
        return {}
    end
    local flags = {}
    local ok = pcall(function()
        for _, item in ipairs(raw) do
            local cleaned = trim(item)
            if cleaned ~= "" then
                flags[#flags + 1] = cleaned
            end
        end
    end)
    if not ok then
        return {}
    end
    return flags
end

local function collect_flags(context, packages)
    local result = {}
    local seen = {}

    local function add_from(object)
        for _, flag in ipairs(object_flags(object)) do
            if not seen[flag] then
                seen[flag] = true
                result[#result + 1] = flag
            end
        end
    end

    add_from(context)
    add_from(read_field(context, "request"))
    for _, pkg in ipairs(packages or {}) do
        add_from(pkg)
    end
    return result
end

local function flag_value(flags, key)
    local prefix = lower(trim(key)) .. "="
    for _, flag in ipairs(flags or {}) do
        local cleaned = trim(flag)
        if lower(cleaned):sub(1, #prefix) == prefix then
            return trim(cleaned:sub(#prefix + 1))
        end
    end
    return nil
end

local function has_flag(flags, key)
    local wanted = lower(trim(key))
    for _, flag in ipairs(flags or {}) do
        if lower(trim(flag)) == wanted then
            return true
        end
    end
    return false
end

local function flag_truthy(flags, key)
    local value = flag_value(flags, key)
    if value == nil then
        return has_flag(flags, key)
    end
    local normalized = lower(value)
    return normalized == "1" or normalized == "true" or normalized == "yes" or normalized == "on"
end

local function emit_event(context, name, payload)
    if context == nil or context.events == nil then
        return
    end
    local fn = context.events[name]
    if type(fn) == "function" then
        fn(payload)
    end
end

local function begin_step(context, label)
    if context == nil or context.tx == nil then
        return
    end
    local fn = context.tx.begin_step
    if type(fn) == "function" then
        fn(label)
    end
end

local function tx_success(context)
    if context == nil or context.tx == nil then
        return
    end
    local fn = context.tx.success
    if type(fn) == "function" then
        fn()
    end
end

local function tx_failed(context, message)
    if context == nil or context.tx == nil then
        return
    end
    local fn = context.tx.failed
    if type(fn) == "function" then
        fn(message)
    end
end

local function log_warn(context, message)
    if context == nil or context.log == nil then
        return
    end
    local fn = context.log.warn
    if type(fn) == "function" then
        fn(message)
    end
end

local function normalize_run_result(first, second, third, fourth, fifth)
    if type(first) == "table" then
        if first.stdout == nil then
            first.stdout = first.stdoutText or ""
        end
        if first.stderr == nil then
            first.stderr = first.stderrText or ""
        end
        if first.exitCode == nil then
            first.exitCode = first.exit_code or first.code or first.status
        end
        if first.success == nil and first.ok ~= nil then
            first.success = first.ok
        end
        if first.success == nil and first.exitCode ~= nil then
            first.success = first.exitCode == 0
        end
        return first
    end

    local result = {}
    local function apply(value)
        local value_type = type(value)
        if value_type == "table" then
            for key, item in pairs(value or {}) do
                if result[key] == nil then
                    result[key] = item
                end
            end
        elseif value_type == "userdata" then
            for _, key in ipairs({ "success", "ok", "stdout", "stderr", "exitCode", "exit_code", "code", "status", "stdoutText", "stderrText" }) do
                local ok, item = pcall(function()
                    return value[key]
                end)
                if ok and item ~= nil and result[key] == nil then
                    result[key] = item
                end
            end
        elseif value_type == "boolean" then
            if result.success == nil then
                result.success = value
            end
        elseif value_type == "number" then
            if result.exitCode == nil then
                result.exitCode = value
            end
        elseif value_type == "string" then
            if result.stdout == nil then
                result.stdout = value
            elseif result.stderr == nil then
                result.stderr = value
            end
        end
    end
    apply(first)
    apply(second)
    apply(third)
    apply(fourth)
    apply(fifth)
    if result.stdout == nil then
        result.stdout = result.stdoutText or ""
    end
    if result.stderr == nil then
        result.stderr = result.stderrText or ""
    end
    if result.exitCode == nil then
        result.exitCode = result.exit_code or result.code or result.status
    end
    if result.success == nil and result.ok ~= nil then
        result.success = result.ok
    end
    if result.success == nil and result.exitCode ~= nil then
        result.success = result.exitCode == 0
    end
    return result
end

local function exec_run(context, command)
    local first, second, third, fourth, fifth
    if context ~= nil and context.exec ~= nil and type(context.exec.run) == "function" then
        first, second, third, fourth, fifth = context.exec.run(command)
    elseif reqpack ~= nil and reqpack.exec ~= nil and type(reqpack.exec.run) == "function" then
        first, second, third, fourth, fifth = reqpack.exec.run(command)
    else
        first = {
            success = false,
            stdout = "",
            stderr = "missing ReqPack exec runner",
            exitCode = 127,
        }
    end
    return normalize_run_result(first, second, third, fourth, fifth)
end

local function get_reqpack_path(name)
    local paths = type(reqpack) == "table" and read_field(reqpack, "paths") or nil
    if type(paths) ~= "table" then
        return nil
    end
    return first_nonempty(read_field(paths, name))
end

local function get_plugin_dir()
    local dir = trim(_G.REQPACK_PLUGIN_DIR or "")
    if dir ~= "" then
        return dir
    end
    return join_path("a", "atoms")
end

local function runtime_paths(context, packages)
    local flags = collect_flags(context, packages or {})
    local base_data = first_nonempty(flag_value(flags, "data-root"), get_reqpack_path("dataRoot"), join_path(get_plugin_dir(), ".reqpack-data"))
    local base_cache = first_nonempty(flag_value(flags, "cache-root"), get_reqpack_path("cacheRoot"), join_path(get_plugin_dir(), ".reqpack-cache"))
    local data_root = join_path(base_data, PLUGIN_ID)
    local cache_root = join_path(base_cache, PLUGIN_ID)
    return {
        dataRoot = data_root,
        cacheRoot = cache_root,
        scihome = join_path(data_root, "scihome"),
        tmpRoot = join_path(cache_root, "tmp"),
        scriptRoot = join_path(cache_root, "scripts"),
    }
end

local function ensure_runtime_dirs(context, paths)
    local command = "mkdir -p "
        .. shell_quote(paths.dataRoot) .. " "
        .. shell_quote(paths.scihome) .. " "
        .. shell_quote(paths.cacheRoot) .. " "
        .. shell_quote(paths.tmpRoot) .. " "
        .. shell_quote(paths.scriptRoot)
    local result = exec_run(context, command)
    return result ~= nil and result.success == true, result
end

local function write_text_file(context, path, content)
    local handle, err = io.open(path, "wb")
    if handle == nil then
        if context ~= nil and context.exec ~= nil and type(context.exec.run) == "function" then
            return true, nil
        end
        return false, err
    end
    handle:write(content or "")
    handle:close()
    return true, nil
end

local function safe_label(value)
    local text = trim(value or "")
    if text == "" then
        return nil
    end
    text = text:gsub("[^A-Za-z0-9_.-]", "-")
    text = text:gsub("%-+", "-")
    text = text:gsub("^%-+", "")
    text = text:gsub("%-+$", "")
    if text == "" then
        return nil
    end
    return text
end

local function command_exists(context, command)
    local cleaned = trim(command or "")
    if cleaned == "" then
        return false
    end
    local probe = nil
    if cleaned:find("/", 1, true) then
        probe = "test -x " .. shell_quote(cleaned)
    else
        probe = "command -v " .. shell_quote(cleaned) .. " >/dev/null 2>&1"
    end
    local result = exec_run(context, probe)
    return result ~= nil and result.success == true
end

local function resolve_binary(context, packages)
    local flags = collect_flags(context, packages or {})
    local explicit = flag_value(flags, "scilab-bin")
    if explicit ~= nil then
        if command_exists(context, explicit) then
            return {
                path = explicit,
                needsTerminalFlag = not explicit:match("scilab%-cli$")
            }, nil
        end
        return nil, "Scilab binary not executable: " .. explicit
    end
    if command_exists(context, "scilab-cli") then
        return { path = "scilab-cli", needsTerminalFlag = false }, nil
    end
    if command_exists(context, "scilab") then
        return { path = "scilab", needsTerminalFlag = true }, nil
    end
    return nil, "Scilab binary not found; expected scilab-cli or scilab"
end

local function package_name(pkg)
    return first_nonempty(read_field(pkg, "name"), read_field(pkg, "packageId"), read_field(pkg, "packageName"))
end

local function package_version(pkg)
    return first_nonempty(read_field(pkg, "version"), read_field(pkg, "latestVersion"))
end

local function effective_section(context, pkg, default)
    local package_flags = collect_flags(context, pkg and { pkg } or {})
    return first_nonempty(flag_value(package_flags, "section"), default)
end

local function should_system_update(context, pkg)
    local flags = collect_flags(context, pkg and { pkg } or {})
    return not has_flag(flags, "offline") and not has_flag(flags, "no-system-update")
end

local function is_offline(context, pkg)
    local flags = collect_flags(context, pkg and { pkg } or {})
    return has_flag(flags, "offline") or flag_truthy(flags, "offline")
end

local function split_version(value)
    local text = trim(value or "")
    if text == "" then
        return {}
    end
    local parts = {}
    for token in text:gmatch("([^.%-_+]+)") do
        local start_index = 1
        while start_index <= #token do
            local number_start, number_end = token:find("%d+", start_index)
            if number_start == nil then
                local tail = token:sub(start_index)
                if tail ~= "" then
                    parts[#parts + 1] = tail
                end
                break
            end
            if number_start > start_index then
                parts[#parts + 1] = token:sub(start_index, number_start - 1)
            end
            parts[#parts + 1] = token:sub(number_start, number_end)
            start_index = number_end + 1
        end
    end
    return parts
end

local function compare_versions(left, right)
    local left_parts = split_version(left)
    local right_parts = split_version(right)
    local length = math.max(#left_parts, #right_parts)
    for index = 1, length do
        local a = left_parts[index]
        local b = right_parts[index]
        if a == nil then
            return -1
        end
        if b == nil then
            return 1
        end
        local a_num = tonumber(a)
        local b_num = tonumber(b)
        if a_num ~= nil and b_num ~= nil then
            if a_num < b_num then
                return -1
            end
            if a_num > b_num then
                return 1
            end
        else
            local a_text = tostring(a)
            local b_text = tostring(b)
            if a_text < b_text then
                return -1
            end
            if a_text > b_text then
                return 1
            end
        end
    end
    return 0
end

local function script_path(paths, action, suffix)
    local label = safe_label(suffix or "")
    local base = "atoms-" .. trim(action or "action")
    if label ~= nil then
        base = base .. "-" .. label
    end
    return join_path(paths.scriptRoot, base .. ".sce")
end

local function scilab_command(paths, binary, script)
    local command = "LC_ALL='C' LANG='C' LANGUAGE='C' NO_COLOR='1' TMPDIR=" .. shell_quote(paths.tmpRoot) .. " " .. shell_quote(binary.path)
    if binary.needsTerminalFlag then
        command = command .. " '-nwni'"
    end
    command = command
        .. " '-nb'"
        .. " '-nouserstartup'"
        .. " '-noatomsautoload'"
        .. " '-scihome' " .. shell_quote(paths.scihome)
        .. " '-f' " .. shell_quote(script)
        .. " '-quit'"
    return command
end

local function protocol_escape_comment(text)
    return tostring(text or "")
end

local function build_script(action, options)
    local lines = {
        "mode(-1);",
        "funcprot(0);",
        "function txt = reqpack_escape(value)",
        "  txt = string(value);",
        "  txt = strsubst(txt, " .. scilab_quote("\\") .. ", " .. scilab_quote("\\\\") .. ");",
        "  txt = strsubst(txt, " .. scilab_quote("|") .. ", " .. scilab_quote("\\|") .. ");",
        "  txt = strsubst(txt, ascii(10), " .. scilab_quote("\\n") .. ");",
        "  txt = strsubst(txt, ascii(13), " .. scilab_quote("\\r") .. ");",
        "endfunction",
        "function reqpack_emit(parts)",
        "  line = parts(1);",
        "  for i = 2:size(parts, '*')",
        "    line = line + '|' + reqpack_escape(parts(i));",
        "  end",
        "  mprintf('%s\\n', line);",
        "endfunction",
        "function reqpack_emit_matrix(kind, data)",
        "  if size(data, '*') == 0 then",
        "    return;",
        "  end",
        "  for i = 1:size(data, 1)",
        "    if size(data, 2) == 5 then",
        "      reqpack_emit(['REQPACK'; 'ROW'; kind; data(i,1); data(i,2); data(i,3); data(i,4); data(i,5)]);",
        "    elseif size(data, 2) == 2 then",
        "      reqpack_emit(['REQPACK'; 'ROW'; kind; data(i,1); data(i,2)]);",
        "    elseif size(data, 2) == 1 then",
        "      reqpack_emit(['REQPACK'; 'ROW'; kind; data(i,1)]);",
        "    end",
        "  end",
        "endfunction",
        "atomsSetConfig('Verbose', 'False');",
    }

    if options.offline then
        lines[#lines + 1] = "atomsSetConfig('offline', 'True');"
    else
        lines[#lines + 1] = "atomsSetConfig('offline', 'False');"
    end

    lines[#lines + 1] = "try"
    if options.systemUpdate then
        lines[#lines + 1] = "  atomsSystemUpdate();"
    end

    if action == "install" then
        local name = scilab_quote(options.name)
        local version = options.version ~= nil and scilab_quote(options.version) or nil
        local section = scilab_quote(options.section or "user")
        if version ~= nil then
            lines[#lines + 1] = "  reqpack_result = atomsInstall([" .. name .. " " .. version .. "], " .. section .. ");"
        else
            lines[#lines + 1] = "  reqpack_result = atomsInstall([" .. name .. "], " .. section .. ");"
        end
        lines[#lines + 1] = "  reqpack_emit_matrix('installed', reqpack_result);"
    elseif action == "installLocal" then
        lines[#lines + 1] = "  reqpack_result = atomsInstall(" .. scilab_quote(options.path) .. ");"
        lines[#lines + 1] = "  reqpack_emit_matrix('installed', reqpack_result);"
    elseif action == "remove" then
        local name = scilab_quote(options.name)
        local version = options.version ~= nil and scilab_quote(options.version) or nil
        local section = scilab_quote(options.section or "user")
        local delete_archive = options.deleteArchive and "%T" or "%F"
        if version ~= nil then
            lines[#lines + 1] = "  reqpack_result = atomsRemove([" .. name .. " " .. version .. "], " .. section .. ", " .. delete_archive .. ");"
        else
            lines[#lines + 1] = "  reqpack_result = atomsRemove([" .. name .. "], " .. section .. ", " .. delete_archive .. ");"
        end
        lines[#lines + 1] = "  reqpack_emit_matrix('removed', reqpack_result);"
    elseif action == "updateOne" then
        lines[#lines + 1] = "  reqpack_result = atomsUpdate([" .. scilab_quote(options.name) .. "], " .. scilab_quote(options.section or "user") .. ");"
        lines[#lines + 1] = "  reqpack_emit_matrix('updated', reqpack_result);"
    elseif action == "updateAll" then
        lines[#lines + 1] = "  reqpack_result = atomsUpdate();"
        lines[#lines + 1] = "  reqpack_emit_matrix('updated', reqpack_result);"
    elseif action == "list" then
        lines[#lines + 1] = "  reqpack_result = atomsGetInstalled(" .. scilab_quote(options.section or "all") .. ");"
        lines[#lines + 1] = "  reqpack_emit_matrix('installed', reqpack_result);"
    elseif action == "search" then
        lines[#lines + 1] = "  reqpack_result = atomsSearch(" .. scilab_quote(options.prompt) .. ");"
        lines[#lines + 1] = "  reqpack_emit_matrix('search', reqpack_result);"
    elseif action == "show" then
        local module_expr = options.version ~= nil and ("[" .. scilab_quote(options.name) .. " " .. scilab_quote(options.version) .. "]") or scilab_quote(options.name)
        lines[#lines + 1] = "  reqpack_show_file = tempname();"
        lines[#lines + 1] = "  diary(reqpack_show_file);"
        lines[#lines + 1] = "  atomsShow(" .. module_expr .. ");"
        lines[#lines + 1] = "  diary(0);"
        lines[#lines + 1] = "  reqpack_lines = mgetl(reqpack_show_file);"
        lines[#lines + 1] = "  if size(reqpack_lines, '*') > 0 then"
        lines[#lines + 1] = "    for i = 1:size(reqpack_lines, '*')"
        lines[#lines + 1] = "      reqpack_emit(['REQPACK'; 'TEXT'; reqpack_lines(i)]);"
        lines[#lines + 1] = "    end"
        lines[#lines + 1] = "  end"
    end

    lines[#lines + 1] = "catch"
    lines[#lines + 1] = "  reqpack_emit(['REQPACK'; 'ERROR'; lasterror(%t)]);"
    lines[#lines + 1] = "  exit(1);"
    lines[#lines + 1] = "end"
    lines[#lines + 1] = "exit(0);"
    return table.concat(lines, "\n") .. "\n"
end

local function unescape_protocol_field(value)
    local text = tostring(value or "")
    text = text:gsub("\\n", "\n")
    text = text:gsub("\\r", "\r")
    text = text:gsub("\\|", "|")
    text = text:gsub("\\\\", "\\")
    return text
end

local function split_protocol_fields(line)
    local fields = {}
    local current = {}
    local escaped = false
    for index = 1, #line do
        local ch = line:sub(index, index)
        if escaped then
            current[#current + 1] = "\\" .. ch
            escaped = false
        elseif ch == "\\" then
            escaped = true
        elseif ch == "|" then
            fields[#fields + 1] = unescape_protocol_field(table.concat(current))
            current = {}
        else
            current[#current + 1] = ch
        end
    end
    fields[#fields + 1] = unescape_protocol_field(table.concat(current))
    return fields
end

local function parse_protocol(output)
    local parsed = {
        rows = {},
        texts = {},
        errors = {},
        raw = output or "",
    }
    for _, raw_line in ipairs(split_lines(output or "")) do
        local line = trim(raw_line)
        if line:sub(1, #RESULT_PREFIX) == RESULT_PREFIX then
            local fields = split_protocol_fields(line)
            if fields[2] == "ROW" then
                parsed.rows[#parsed.rows + 1] = fields
            elseif fields[2] == "TEXT" then
                parsed.texts[#parsed.texts + 1] = fields[3] or ""
            elseif fields[2] == "ERROR" then
                parsed.errors[#parsed.errors + 1] = fields[3] or "ATOMS action failed"
            end
        else
            parsed.texts[#parsed.texts + 1] = raw_line
        end
    end
    return parsed
end

local function build_item(name, version, installed, status, latest, extra)
    local item = {
        name = trim(name or ""),
        packageId = trim(name or ""),
        packageType = "scilab-toolbox",
        manager = PLUGIN_ID,
        system = PLUGIN_ID,
        version = trim(version or ""),
        latestVersion = latest,
        installed = installed == true,
        status = status,
    }
    if type(extra) == "table" and next(extra) ~= nil then
        item.extraFields = extra
        if extra.summary ~= nil and trim(extra.summary) ~= "" then
            item.summary = extra.summary
        end
        if extra.description ~= nil and trim(extra.description) ~= "" then
            item.description = extra.description
        end
        if extra.homepage ~= nil and trim(extra.homepage) ~= "" then
            item.homepage = extra.homepage
        end
        if extra.license ~= nil and trim(extra.license) ~= "" then
            item.license = extra.license
        end
    end
    return item
end

local function item_from_installed_row(fields)
    local name = fields[4] or ""
    local version = fields[5] or ""
    local section = fields[6] or ""
    local install_path = fields[7] or ""
    local marker = fields[8] or ""
    local status = trim(marker) == "A" and "automatic" or "installed"
    return build_item(name, version, true, status, version, {
        section = section,
        installPath = install_path,
        installReason = marker,
    })
end

local function items_from_installed_rows(rows)
    local items = {}
    for _, row in ipairs(rows or {}) do
        if row[3] == "installed" or row[3] == "updated" or row[3] == "removed" then
            items[#items + 1] = item_from_installed_row(row)
        end
    end
    return items
end

local function items_from_search_rows(rows)
    local items = {}
    for _, row in ipairs(rows or {}) do
        if row[3] == "search" then
            local name = trim(row[4] or "")
            local summary = trim(row[5] or "")
            if name ~= "" then
                items[#items + 1] = build_item(name, "", false, "available", nil, {
                    summary = summary,
                    description = summary,
                })
            end
        end
    end
    return items
end

local function parse_show_text(lines, requested_name)
    local info = {
        name = requested_name,
    }
    local versions = {}
    for _, raw_line in ipairs(lines or {}) do
        local line = trim(raw_line)
        if line ~= "" then
            local key, value = line:match("^([^:]+):%s*(.+)$")
            if key ~= nil then
                local normalized = lower(key)
                if normalized == "summary" or normalized == "title" then
                    info.summary = trim(value)
                elseif normalized == "description" then
                    info.description = trim(value)
                elseif normalized == "version" or normalized == "installed version" or normalized == "latest version" then
                    local cleaned = trim(value)
                    versions[#versions + 1] = cleaned
                    if normalized == "version" or normalized == "latest version" then
                        info.latestVersion = cleaned
                    end
                elseif normalized == "author" or normalized == "authors" then
                    info.author = trim(value)
                elseif normalized == "license" then
                    info.license = trim(value)
                elseif normalized == "category" or normalized == "categories" then
                    info.categories = trim(value)
                elseif normalized == "website" or normalized == "web site" or normalized == "url" then
                    info.homepage = trim(value)
                elseif normalized == "name" or normalized == "toolbox" or normalized == "module" then
                    info.name = trim(value)
                end
            end
            for version in line:gmatch("(%d[%w%._%-+]*)") do
                versions[#versions + 1] = version
            end
        end
    end
    local latest = trim(info.latestVersion or "")
    for _, version in ipairs(versions) do
        local cleaned = trim(version)
        if cleaned ~= "" and (latest == "" or compare_versions(cleaned, latest) > 0) then
            latest = cleaned
        end
    end
    info.latestVersion = latest ~= "" and latest or nil
    if info.summary == nil and info.description ~= nil then
        info.summary = info.description
    end
    return info
end

local function run_script(context, paths, binary, action, options, suffix)
    local script = script_path(paths, action, suffix)
    local ok, err = write_text_file(context, script, build_script(action, options or {}))
    if not ok then
        return nil, err, nil
    end
    local command = scilab_command(paths, binary, script)
    local result = exec_run(context, command)
    if result == nil or not result.success then
        return nil, first_nonempty(result and result.stderr, result and result.stdout, "Scilab command failed"), command
    end
    local parsed = parse_protocol(result.stdout or "")
    if #parsed.errors > 0 then
        return nil, parsed.errors[1], command
    end
    return parsed, nil, command
end

local function get_requested_packages(context, explicit)
    if explicit ~= nil then
        return explicit
    end
    local direct = read_field(context, "packages")
    if type(direct) == "table" or type(direct) == "userdata" then
        local items = sequence_values(direct)
        if #items > 0 then
            return items
        end
    end
    local nested = read_field(read_field(context, "request"), "packages")
    if type(nested) == "table" or type(nested) == "userdata" then
        return sequence_values(nested)
    end
    return {}
end

local function query_list(context, section)
    local packages = {}
    local binary, binary_err = resolve_binary(context, packages)
    if binary == nil then
        return nil, binary_err
    end
    local paths = runtime_paths(context, packages)
    local ensured, ensure_result = ensure_runtime_dirs(context, paths)
    if not ensured then
        return nil, first_nonempty(ensure_result and ensure_result.stderr, "failed to prepare ATOMS directories")
    end
    local parsed, err = run_script(context, paths, binary, "list", {
        section = section or "all",
    }, section or "all")
    if parsed == nil then
        return nil, err
    end
    return items_from_installed_rows(parsed.rows), nil
end

local function query_show(context, name, version)
    local binary, binary_err = resolve_binary(context, {})
    if binary == nil then
        return nil, binary_err
    end
    local paths = runtime_paths(context, {})
    local ensured, ensure_result = ensure_runtime_dirs(context, paths)
    if not ensured then
        return nil, first_nonempty(ensure_result and ensure_result.stderr, "failed to prepare ATOMS directories")
    end
    local parsed, err = run_script(context, paths, binary, "show", {
        name = name,
        version = version,
    }, name)
    if parsed == nil then
        return nil, err
    end
    return parse_show_text(parsed.texts, name), nil
end

function plugin.getName()
    return PLUGIN_NAME
end

function plugin.getVersion()
    return PLUGIN_VERSION
end

function plugin.getRequirements()
    return {}
end

function plugin.getCategories()
    return { "scientific", "math", "scilab" }
end

function plugin.getMissingPackages(context)
    local binary = resolve_binary(context, {})
    if binary ~= nil then
        return {}
    end
    return { "scilab" }
end

function plugin.install(context, packages)
    local requested = get_requested_packages(context, packages)
    if #requested == 0 then
        tx_failed(context, "missing ATOMS packages")
        return false
    end
    local binary, binary_err = resolve_binary(context, requested)
    if binary == nil then
        tx_failed(context, binary_err)
        return false
    end
    local paths = runtime_paths(context, requested)
    local ensured, ensure_result = ensure_runtime_dirs(context, paths)
    if not ensured then
        tx_failed(context, first_nonempty(ensure_result and ensure_result.stderr, "failed to prepare ATOMS directories"))
        return false
    end

    for _, pkg in ipairs(requested) do
        local name = package_name(pkg)
        if name == nil then
            tx_failed(context, "missing ATOMS package name")
            return false
        end
        begin_step(context, "install ATOMS package " .. name)
        local parsed, err = run_script(context, paths, binary, "install", {
            name = name,
            version = package_version(pkg),
            section = effective_section(context, pkg, "user"),
            offline = is_offline(context, pkg),
            systemUpdate = should_system_update(context, pkg),
        }, name)
        if parsed == nil then
            tx_failed(context, err or ("failed to install " .. name))
            return false
        end
        local items = items_from_installed_rows(parsed.rows)
        if #items == 0 then
            items = {
                build_item(name, package_version(pkg) or "", true, "installed", package_version(pkg), {
                    section = effective_section(context, pkg, "user"),
                })
            }
        end
        for _, item in ipairs(items) do
            emit_event(context, "installed", item)
        end
    end
    tx_success(context)
    return true
end

function plugin.installLocal(context, path)
    local source_path = first_nonempty(path, read_field(context, "localPath"), read_field(read_field(context, "request"), "localPath"), read_field(read_field(context, "request"), "path"))
    if source_path == nil then
        tx_failed(context, "missing ATOMS local archive path")
        return false
    end
    local binary, binary_err = resolve_binary(context, {})
    if binary == nil then
        tx_failed(context, binary_err)
        return false
    end
    local paths = runtime_paths(context, {})
    local ensured, ensure_result = ensure_runtime_dirs(context, paths)
    if not ensured then
        tx_failed(context, first_nonempty(ensure_result and ensure_result.stderr, "failed to prepare ATOMS directories"))
        return false
    end
    begin_step(context, "install local ATOMS archive " .. source_path)
    local parsed, err = run_script(context, paths, binary, "installLocal", {
        path = source_path,
        offline = true,
        systemUpdate = false,
    }, safe_label(source_path) or "local")
    if parsed == nil then
        tx_failed(context, err or "failed to install local ATOMS archive")
        return false
    end
    local items = items_from_installed_rows(parsed.rows)
    if #items == 0 then
        items = {
            build_item(source_path:match("([^/]+)$") or source_path, "", true, "installed", nil, {
                sourcePath = source_path,
                section = "user",
            })
        }
    end
    for _, item in ipairs(items) do
        emit_event(context, "installed", item)
    end
    tx_success(context)
    return true
end

function plugin.remove(context, packages)
    local requested = get_requested_packages(context, packages)
    if #requested == 0 then
        tx_failed(context, "missing ATOMS packages")
        return false
    end
    local binary, binary_err = resolve_binary(context, requested)
    if binary == nil then
        tx_failed(context, binary_err)
        return false
    end
    local paths = runtime_paths(context, requested)
    local ensured, ensure_result = ensure_runtime_dirs(context, paths)
    if not ensured then
        tx_failed(context, first_nonempty(ensure_result and ensure_result.stderr, "failed to prepare ATOMS directories"))
        return false
    end
    for _, pkg in ipairs(requested) do
        local name = package_name(pkg)
        if name == nil then
            tx_failed(context, "missing ATOMS package name")
            return false
        end
        begin_step(context, "remove ATOMS package " .. name)
        local parsed, err = run_script(context, paths, binary, "remove", {
            name = name,
            version = package_version(pkg),
            section = effective_section(context, pkg, "user"),
            deleteArchive = has_flag(collect_flags(context, { pkg }), "delete-archive"),
            systemUpdate = false,
            offline = is_offline(context, pkg),
        }, name)
        if parsed == nil then
            tx_failed(context, err or ("failed to remove " .. name))
            return false
        end
        local items = items_from_installed_rows(parsed.rows)
        if #items == 0 then
            items = {
                build_item(name, package_version(pkg) or "", false, "removed", nil, {
                    section = effective_section(context, pkg, "user"),
                })
            }
        end
        for _, item in ipairs(items) do
            item.installed = false
            item.status = "removed"
            emit_event(context, "deleted", item)
        end
    end
    tx_success(context)
    return true
end

function plugin.update(context, packages)
    local requested = get_requested_packages(context, packages)
    local binary, binary_err = resolve_binary(context, requested)
    if binary == nil then
        tx_failed(context, binary_err)
        return false
    end
    local paths = runtime_paths(context, requested)
    local ensured, ensure_result = ensure_runtime_dirs(context, paths)
    if not ensured then
        tx_failed(context, first_nonempty(ensure_result and ensure_result.stderr, "failed to prepare ATOMS directories"))
        return false
    end

    if #requested == 0 then
        begin_step(context, "update all ATOMS packages")
        local parsed, err = run_script(context, paths, binary, "updateAll", {
            systemUpdate = should_system_update(context, nil),
        }, "all")
        if parsed == nil then
            tx_failed(context, err or "failed to update ATOMS packages")
            return false
        end
        for _, item in ipairs(items_from_installed_rows(parsed.rows)) do
            item.status = "updated"
            emit_event(context, "updated", item)
        end
        tx_success(context)
        return true
    end

    for _, pkg in ipairs(requested) do
        local name = package_name(pkg)
        if name == nil then
            tx_failed(context, "missing ATOMS package name")
            return false
        end
        begin_step(context, "update ATOMS package " .. name)
        local parsed, err = run_script(context, paths, binary, "updateOne", {
            name = name,
            section = effective_section(context, pkg, "user"),
            systemUpdate = should_system_update(context, pkg),
            offline = is_offline(context, pkg),
        }, name)
        if parsed == nil then
            tx_failed(context, err or ("failed to update " .. name))
            return false
        end
        local items = items_from_installed_rows(parsed.rows)
        if #items == 0 then
            items = {
                build_item(name, package_version(pkg) or "", true, "updated", nil, {
                    section = effective_section(context, pkg, "user"),
                })
            }
        end
        for _, item in ipairs(items) do
            item.status = "updated"
            emit_event(context, "updated", item)
        end
    end
    tx_success(context)
    return true
end

function plugin.list(context)
    local items, err = query_list(context, first_nonempty(flag_value(collect_flags(context, {}), "section"), "all"))
    if items == nil then
        log_warn(context, err or "ATOMS list failed")
        emit_event(context, "listed", {})
        return {}
    end
    emit_event(context, "listed", items)
    return items
end

function plugin.outdated(context)
    local installed, err = query_list(context, first_nonempty(flag_value(collect_flags(context, {}), "section"), "all"))
    if installed == nil then
        log_warn(context, err or "ATOMS outdated failed")
        emit_event(context, "outdated", {})
        return {}
    end
    local outdated = {}
    for _, item in ipairs(installed) do
        local info, info_err = query_show(context, item.name, item.version)
        if info == nil then
            log_warn(context, info_err or ("failed to inspect " .. item.name))
        else
            local latest = trim(info.latestVersion or "")
            if latest ~= "" and trim(item.version or "") ~= "" and compare_versions(item.version, latest) < 0 then
                item.latestVersion = latest
                item.status = "outdated"
                if info.summary ~= nil then
                    item.summary = info.summary
                end
                if info.description ~= nil then
                    item.description = info.description
                end
                outdated[#outdated + 1] = item
            end
        end
    end
    emit_event(context, "outdated", outdated)
    return outdated
end

function plugin.search(context, prompt)
    local query = trim(prompt or read_field(read_field(context, "request"), "prompt") or "")
    if query == "" then
        emit_event(context, "searched", {})
        return {}
    end
    local binary, binary_err = resolve_binary(context, {})
    if binary == nil then
        log_warn(context, binary_err)
        emit_event(context, "searched", {})
        return {}
    end
    local paths = runtime_paths(context, {})
    local ensured, ensure_result = ensure_runtime_dirs(context, paths)
    if not ensured then
        log_warn(context, first_nonempty(ensure_result and ensure_result.stderr, "failed to prepare ATOMS directories"))
        emit_event(context, "searched", {})
        return {}
    end
    local parsed, err = run_script(context, paths, binary, "search", {
        prompt = query,
        systemUpdate = should_system_update(context, nil),
    }, query)
    if parsed == nil then
        log_warn(context, err or "ATOMS search failed")
        emit_event(context, "searched", {})
        return {}
    end
    local items = items_from_search_rows(parsed.rows)
    emit_event(context, "searched", items)
    return items
end

function plugin.info(context, name)
    local target = trim(name or read_field(read_field(context, "request"), "prompt") or "")
    if target == "" then
        local empty = {}
        emit_event(context, "informed", empty)
        return empty
    end
    local installed = plugin.list(context)
    local local_item = nil
    for _, item in ipairs(installed) do
        if trim(item.name) == target then
            local_item = item
            break
        end
    end
    local info, err = query_show(context, target, local_item and local_item.version or nil)
    if info == nil and local_item == nil then
        log_warn(context, err or "ATOMS info failed")
        local empty = {}
        emit_event(context, "informed", empty)
        return empty
    end
    local item = build_item(
        first_nonempty(info and info.name, local_item and local_item.name, target),
        first_nonempty(local_item and local_item.version, info and info.latestVersion, ""),
        local_item ~= nil,
        local_item ~= nil and (local_item.status or "installed") or "available",
        info and info.latestVersion or (local_item and local_item.version) or nil,
        {
            summary = info and info.summary or (local_item and local_item.summary) or nil,
            description = info and info.description or (local_item and local_item.description) or nil,
            homepage = info and info.homepage or nil,
            license = info and info.license or nil,
            author = info and info.author or nil,
            categories = info and info.categories or nil,
            section = local_item and read_field(local_item.extraFields or {}, "section") or nil,
            installPath = local_item and read_field(local_item.extraFields or {}, "installPath") or nil,
        }
    )
    emit_event(context, "informed", item)
    return item
end

function plugin.resolvePackage(context, package)
    local name = package_name(package)
    if name == nil then
        return nil
    end
    local item = plugin.info(context, name)
    if type(item) == "table" and next(item) ~= nil then
        return item
    end
    return build_item(name, package_version(package) or "", false, "available", nil, {})
end

function plugin.getSecurityMetadata()
    return {
        role = "package-manager",
        capabilities = { "exec", "network" },
        ecosystemScopes = { "scilab", "atoms" },
        writeScopes = {
            { kind = "plugin-subpath", path = ".reqpack-data" },
            { kind = "plugin-subpath", path = ".reqpack-cache" },
        },
        networkScopes = { "https://atoms.scilab.org" },
        privilegeLevel = "none",
        purlType = "generic",
    }
end

function plugin.init()
    return true
end

function plugin.shutdown()
    return true
end

return plugin
