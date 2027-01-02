return {
    "NeogitOrg/neogit",
    keys = {
        {
            "<leader>gg",
            function()
                require("neogit").open()
            end,
            desc = "NeoGit",
        },
    },
    dependencies = {
        "nvim-lua/plenary.nvim",  -- required
        "sindrets/diffview.nvim", -- optional - Diff integration

        -- Only one of these is needed, not both.
        "nvim-telescope/telescope.nvim", -- optional
        -- "ibhagwan/fzf-lua",              -- optional
    },
    config = function()
        require("neogit").setup({
            kind = "floating", -- opens neogit in a split
            signs = {
                -- { CLOSED, OPENED }
                section = { "", "" },
                item = { "", "" },
                hunk = { "", "" },
            },
            integrations = { diffview = true },
        })
    end,
}
