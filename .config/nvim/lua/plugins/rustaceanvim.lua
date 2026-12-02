-- return {
--   {
--     'mrcjkb/rustaceanvim',
--     version = '^6', -- Recommended
--     lazy = false, -- This plugin is already lazy
--   },
-- }

return {
  {
    'mrcjkb/rustaceanvim',
    version = '^6', -- Recommended
    lazy = false, -- This plugin is already lazy
    init = function()
      vim.g.rustaceanvim = {
        server = {
          default_settings = {
            ['rust-analyzer'] = {
              check = { command = 'clippy' },
              inlayHints = { chainingHints = { enable = false } },
              completion = { callable = { snippets = 'fill_arguments' } },
              -- diagnostics = { enable = false }, -- only if you want clippy-only diagnostics
            },
          },
        },
      }
    end,
  },
}
