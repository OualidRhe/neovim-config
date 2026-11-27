# Neovim Configuration

Neovim 0.12.5+ config with LSP support, migrated from vim (refactoring.nvim needs 0.12.5).

## Structure

```
~/.config/nvim/
├── init.lua              # Entry point
├── ftplugin/
│   └── java.lua          # Java LSP (jdtls) config
└── lua/
    ├── sets.lua          # Editor settings
    ├── remaps.lua        # Keymaps
    ├── lsp.lua           # LSP server configs (native 0.11 API)
    ├── lazy_engine.lua   # Lazy.nvim bootstrap
    └── plugins/
        ├── init.lua          # Colorscheme
        ├── lsp_config.lua    # Mason + tools
        ├── completions.lua   # nvim-cmp setup
        ├── treesitter.lua    # Syntax highlighting
        ├── debugging.lua     # nvim-dap
        ├── refactoring.lua   # refactoring.nvim (extract/inline)
        └── nvim-jdtls.lua    # Java plugin spec
```

## LSP Servers

Configured via `vim.lsp.config()` (Neovim 0.11 native API):
- **clangd** - C/C++
- **ts_ls** - TypeScript/JavaScript
- **lua_ls** - Lua
- **bashls** - Bash
- **basedpyright** - Python types/completion (pyright fork, `standard` mode); `<leader>ca` on an undefined name offers the import; uses `<root>/.venv/bin/python` when present, no activation needed
- **ruff** - Python linting (hover disabled; formatting + import sorting run through conform on save)
- **prismals** - Prisma
- **jdtls** - Java (via nvim-jdtls in ftplugin)

Treesitter parsers are listed in `plugins/treesitter.lua` and auto-installed; this needs `tree-sitter-cli`, which Mason installs.

## Keymaps

Leader: `<Space>`

### LSP
- `gd` - Go to definition
- `gD` - Go to declaration
- `gr` - Show references
- `K` - Hover documentation
- `<leader>rn` - Rename symbol
- `<leader>ca` - Code action
- `<leader>cf` - Format code

### Refactoring (refactoring.nvim; Python, TS, Lua, Go, ...)
Operators: use on a visual selection, or in normal mode followed by a motion (`<leader>reip`).
- `<leader>re` - Extract function (`<leader>ree` = current line)
- `<leader>rv` - Extract variable (`<leader>rvv` = current line)
- `<leader>ri` - Inline variable
- `<leader>rI` - Inline function

### Diagnostics
- `[d` / `]d` - Previous/next diagnostic
- `<leader>e` - Show diagnostic float

### Java-specific
- `<leader>jo` - Organize imports
- `<leader>jv` - Extract variable
- `<leader>jc` - Extract constant
- `<leader>jm` - Extract method
- `<leader>jt` - Test nearest method
- `<leader>jT` - Test class

### Debugging
Java via java-debug-adapter, Python via nvim-dap-python + Mason's debugpy (runs the program with `VIRTUAL_ENV`, else a `.venv` in the cwd or the LSP project root).
- `<leader>dt` - Toggle breakpoint
- `<leader>dc` - Continue/start
- `<leader>di` - Step into
- `<leader>do` - Step over
- `<leader>dO` - Step out
- `<leader>du` - Toggle DAP UI

### Telescope
- `Ctrl+p` or `<leader>ff` - Find files
- `<leader>fg` - Live grep (search text)
- `<leader>fb` - Buffers
- `<leader>fr` - Recent files
- `<leader>fh` - Help tags
- `<leader>fd` - Diagnostics
- `<leader>fc` - Git commits
- `<leader>fs` - Git status

### Git (Fugitive)
- `<leader>gs` - Git status
- `<leader>gd` - Git diff
- `<leader>gb` - Git blame
- `<leader>gl` - Git log

### Harpoon
- `<leader>a` - Add file to harpoon
- `Ctrl+e` - Toggle harpoon menu
- `<leader>1-9` - Jump to harpoon file 1-9
- `Ctrl+Shift+P/N` - Previous/next harpoon file

### General
- `<leader>w` - Save
- `<leader>q` - Save and quit
- `<leader>qq` - Quit without saving
- `<leader>/` - Clear search highlight
- `<leader>b` / `<leader>f` - Previous/next buffer
- `Ctrl+h/j/k/l` - Window navigation
- Visual `Tab` / `Shift+Tab` (also `>` / `<`) - Indent/unindent selection, selection kept

## Diagnostics

- Shows diagnostic message in command line when cursor is on error line
- Signs: `E>`, `W>`, `I>`, `H>`
- updatetime: 100ms
