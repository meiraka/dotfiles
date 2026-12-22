local markdown = { "markdown", "codecompanion" }
return {
    { 'mattn/vim-goimports', ft = "go", },
    {
        'MeanderingProgrammer/render-markdown.nvim',
        opts = {
            completions = { lsp = { enabled = true } },
            code = {
                language_border = ' ',
                language_left = '',
                language_right = '',
                width = 'block',
                min_width = 80,
                border = 'thick',
            },
            file_types = markdown,
        },
        ft = markdown,
    },
    {
        'nvim-java/nvim-java',
        opts = { spring_boot_tools = { enable = false } },
        ft = "java",
        config = function(_, opts)
            require('java').setup(opts)
            vim.lsp.enable('jdtls')
        end,
    },
}
