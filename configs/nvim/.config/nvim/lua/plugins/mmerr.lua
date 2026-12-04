return {
  "mmugi/mmerr.nvim",
  lazy = false,
  priority = 1000,
  init = function()
    vim.g.mmerr_autoreload = true
  end,
  ---@type mmerr.Config
  opts = {
    transparent_bg = true,
    edit_highlights = function(groups, palette)
      groups.ErrTrailingWhitespace = { fg = palette.white, bg = palette.red }
      groups.VisualMatch = { link = "LspReferenceText" }

      groups.CursorInfoInsert = { fg = palette.folly, italic = true }
      groups.CursorInfoVisual = { fg = palette.green, italic = true }
      groups.CursorInfoReplace = { link = "CursorInfoInsert" }

      groups.ColumnGuide = { fg = palette.koamaru }

      groups.InclineModified = { fg = palette.pink }
      groups.InclineConflict = { fg = palette.red, bold = true }

      groups.ScrollbarTrack = { link = "Normal" }
      groups.ScrollbarThumb = { bg = palette.graphite }
      groups.ScrollbarSearch = { fg = palette.lime }

      groups.NvimTreeCursorLine = { bg = palette.graphite }

      groups.NvimTreeRootFolder = { fg = palette.candy, bold = true }
      groups.NvimTreeFolderName = { fg = palette.cloud, bold = true }
      groups.NvimTreeOpenedFolderName = { link = "NvimTreeFolderName" }
      groups.NvimTreeEmptyFolderName = { link = "NvimTreeFolderName" }
      groups.NvimTreeSymlink = { fg = palette.purple, bold = true }
      groups.NvimTreeSymlinkFolderName = { link = "NvimTreeSymlink" }
      groups.NvimTreeExecFile = { fg = palette.white }
      groups.NvimTreeImageFile = { fg = palette.white }
      groups.NvimTreeSpecialFile = { fg = palette.white }

      groups.NvimTreeGitNewIcon = { fg = palette.coral }
      groups.NvimTreeGitStagedIcon = { fg = palette.green }
      groups.NvimTreeGitRenamedIcon = { link = "NvimTreeGitStagedIcon" }
      groups.NvimTreeGitDirtyIcon = { fg = palette.lemon }
      groups.NvimTreeGitDeletedIcon = { fg = palette.red }
      groups.NvimTreeGitFolderDirtyHL = { fg = palette.mint }
      groups.NvimTreeGitMergeIcon = { fg = palette.yellow }
      groups.NvimTreeGitIgnoredIcon = { fg = palette.gray }

      groups.NvimTreeFolderIcon = { fg = palette.dusk }
      groups.NvimTreeFolderArrowOpen = { link = "NvimTreeFolderIcon" }
      groups.NvimTreeFolderArrowClosed = { link = "NvimTreeFolderIcon" }
      groups.NvimTreeIndentMarker = { fg = palette.koamaru }
      groups.NvimTreeWindowPicker = { fg = palette.black, bg = palette.moon, bold = true }
      groups.NvimTreeLiveFilterPrefix = { fg = palette.moon }
      groups.NvimTreeLiveFilterValue = { link = "NvimTreeLiveFilterPrefix" }
      groups.NvimTreeBookmarkIcon = { fg = palette.folly, bold = true }
      groups.NvimTreeBookmarkHL = { link = "NvimTreeBookmarkIcon" }
      groups.NvimTreeCopiedHL = { fg = palette.white, bg = palette.purple }
      groups.NvimTreeCutHL = { fg = palette.white, bg = palette.red }
      groups.NvimTreeModifiedIcon = { link = "NvimTreeGitDirtyIcon" }
      groups.NvimTreeModifiedFileHL = { italic = true }
      groups.NvimTreeOpenedHL = { bg = palette.twilight }
    end,
  },
}
