if vim.fn.getcwd() == vim.fn.expand("~") then
    vim.cmd("let $GIT_DIR = '" .. vim.trim(vim.fn.system("yadm user-config -d")) .. "'")
    vim.cmd("let $GIT_WORK_TREE = '" .. vim.trim(vim.fn.system("yadm enter 'git config get core.worktree'")) .. "'")
end

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local is_installed = (vim.uv or vim.loop).fs_stat(lazypath)

if not is_installed then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out,                            "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = ","

require("lazy").setup({
    spec = {
        { import = "plugins" },
    },
    ui = {
        border = "rounded",
    },
    install = {
        colorscheme = { "habamax" },
        missing = not is_installed,
    },
    checker = { enabled = true },
})

require("options")
require("mappings")
require("autocommands")
