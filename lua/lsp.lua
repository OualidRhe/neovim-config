-- LSP server configurations using Neovim 0.11+ native API

local capabilities = vim.lsp.protocol.make_client_capabilities()

-- Try to enhance capabilities with cmp-nvim-lsp if available
pcall(function()
    local cmp_caps = require("cmp_nvim_lsp").default_capabilities()
    capabilities = vim.tbl_deep_extend("force", capabilities, cmp_caps)
end)

-- Clangd for C/C++
vim.lsp.config("clangd", {
    cmd = { "clangd", "--background-index", "--clang-tidy" },
    filetypes = { "c", "cpp", "objc", "objcpp" },
    root_markers = { ".clangd", "compile_commands.json", ".git" },
    capabilities = capabilities,
})

-- TypeScript/JavaScript
vim.lsp.config("ts_ls", {
    cmd = { "typescript-language-server", "--stdio" },
    filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
    root_markers = { "package.json", "tsconfig.json", ".git" },
    capabilities = capabilities,
})

-- Lua
vim.lsp.config("lua_ls", {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
    capabilities = capabilities,
    settings = {
        Lua = {
            diagnostics = {
                globals = { "vim" },
            },
            workspace = {
                checkThirdParty = false,
            },
        },
    },
})

-- Bash
vim.lsp.config("bashls", {
    cmd = { "bash-language-server", "start" },
    filetypes = { "sh", "bash" },
    root_markers = { ".git" },
    capabilities = capabilities,
})

-- Python: basedpyright (pyright fork that adds "import X" quick fixes on undefined names)
vim.lsp.config("basedpyright", {
    cmd = { "basedpyright-langserver", "--stdio" },
    cmd_env = { LC_ALL = "en_US.UTF-8" }, -- English messages, like ruff (otherwise follows system locale)
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
    capabilities = capabilities,
    -- Use the project's .venv even when it isn't activated (uv workflow)
    before_init = function(_, config)
        local python = config.root_dir and (config.root_dir .. "/.venv/bin/python")
        if python and vim.uv.fs_stat(python) then
            config.settings.python.pythonPath = python
        end
    end,
    settings = {
        basedpyright = {
            -- ruff handles import sorting
            disableOrganizeImports = true,
            analysis = {
                -- same checks as plain pyright; basedpyright's default ("recommended") is much stricter
                typeCheckingMode = "standard",
            },
        },
        python = {},
    },
})

-- Ruff (Python linting; formatting runs through conform)
vim.lsp.config("ruff", {
    cmd = { "ruff", "server" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
    capabilities = capabilities,
})

-- Prisma
-- NOTE: settings.prisma must be a non-nil table. The server pulls config for
-- section "prisma" via workspace/configuration; without this it receives null
-- and crashes in validateTextDocument (reading 'enableDiagnostics' of null).
vim.lsp.config("prismals", {
    cmd = { "prisma-language-server", "--stdio" },
    filetypes = { "prisma" },
    root_markers = { "schema.prisma", "prisma.config.ts", ".git" },
    capabilities = capabilities,
    settings = {
        prisma = {
            enableDiagnostics = true,
        },
    },
    handlers = {
        -- For some schema syntax errors Prisma sends window/showMessageRequest,
        -- which Neovim renders as a *blocking* prompt that reappears on every
        -- edit and locks you out of the buffer. Route it to a non-blocking
        -- notification and answer null so the server isn't left waiting.
        -- (Genuine errors still surface as inline diagnostics.)
        ["window/showMessageRequest"] = function(_, result)
            vim.notify("[prismals] " .. (result.message or ""), vim.log.levels.WARN)
            return vim.NIL
        end,
    },
})

-- Enable LSP servers (jdtls is handled separately in ftplugin/java.lua)
vim.lsp.enable({ "clangd", "ts_ls", "lua_ls", "bashls", "basedpyright", "ruff", "prismals" })

-- LSP Keymaps
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "ruff" then
            -- Leave hover to pyright
            client.server_capabilities.hoverProvider = false
        end

        local opts = { buffer = args.buf }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Go to definition" }))
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, vim.tbl_extend("force", opts, { desc = "Go to declaration" }))
        vim.keymap.set("n", "gr", vim.lsp.buf.references, vim.tbl_extend("force", opts, { desc = "Show references" }))
        vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Hover documentation" }))
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Rename symbol" }))
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "Code action" }))
        vim.keymap.set("n", "<leader>cf", function()
            require("conform").format({ async = true, lsp_format = "fallback" })
        end, vim.tbl_extend("force", opts, { desc = "Format code" }))
    end,
})
