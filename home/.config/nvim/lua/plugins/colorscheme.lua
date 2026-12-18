return {
  {
    -- carbonfox, from the nightfox family: the same scheme wezterm runs, so the
    -- editor has no seam against the terminal
    'EdenEast/nightfox.nvim',
    lazy = false,
    priority = 1000,
    config = function()
      require('nightfox').setup({
        palettes = {
          carbonfox = {
            -- The stock comment (#6e6f70) is 3.6:1 against the #161616 background, under
            -- the 4.5:1 readability floor. This is the dimmest grey in carbonfox's own
            -- fg3 family that clears it, at 4.8:1.
            comment = '#828385',
          },
        },
        groups = {
          carbonfox = {
            -- Held to the same 4.5:1 floor as the comment above.
            LineNr = { fg = 'palette.comment' },           -- stock fg3 #7b7c7e is 4.3:1
            SnacksPickerDir = { fg = 'palette.comment' },  -- snacks defaults this to NonText, 2.4:1
            -- NormalFloat is already darker than the buffer (bg0 #0c0c0c), but the border
            -- and title sit on Normal's bg, so the frame reads as a lighter ring around the
            -- body. Give them the body's bg so the whole float reads as one surface.
            FloatBorder = { fg = 'palette.fg3', bg = 'palette.bg0' },
            FloatTitle = { fg = 'palette.blue.bright', bg = 'palette.bg0' },
          },
        },
      })

      vim.cmd('colorscheme carbonfox')
    end,
  },
}
