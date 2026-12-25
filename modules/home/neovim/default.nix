{
  inputs,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  raw = expr: { __raw = expr; };
in
{
  imports = [
    inputs.nixvim.homeModules.nixvim
    ./lsp.nix
    ./ui.nix
    ./keymaps.nix
  ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withPython3 = false;
    withRuby = false;
    nixpkgs.source = inputs.nixpkgs;

    colorscheme = "gruvbox";
    colorschemes.gruvbox = {
      enable = true;
      settings = {
        contrast = "";
        terminal_colors = true;
      };
    };

    globals = {
      mapleader = " ";
      maplocalleader = "\\";
    };

    opts = {
      shell = "${pkgs.bash}/bin/sh";
      background = theme.style;
      number = true;
      relativenumber = true;
      cursorline = true;
      signcolumn = "yes";
      termguicolors = true;
      laststatus = 3;
      showmode = false;
      mouse = "a";
      wrap = false;
      breakindent = true;
      scrolloff = 6;
      sidescrolloff = 8;
      splitbelow = true;
      splitright = true;
      splitkeep = "screen";
      winborder = "rounded";

      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      softtabstop = 2;
      ignorecase = true;
      smartcase = true;
      incsearch = true;
      hlsearch = true;
      inccommand = "split";
      completeopt = [
        "menu"
        "menuone"
        "noselect"
      ];

      clipboard = "unnamedplus";
      undofile = true;
      swapfile = true;
      backup = false;
      hidden = true;
      confirm = true;
      updatetime = 250;
      timeoutlen = 500;
      ttimeoutlen = 10;
      shortmess = "ltToOCFc";
      jumpoptions = "view";
      list = true;
      listchars = {
        tab = "» ";
        trail = "·";
        nbsp = "␣";
      };
      fillchars.eob = " ";
      foldmethod = "manual";
      foldexpr = "v:lua.vim.treesitter.foldexpr()";
      foldlevel = 99;
      foldlevelstart = 99;
      foldtext = "";
    };

    diagnostic.settings = {
      severity_sort = true;
      virtual_text = false;
      virtual_lines.current_line = true;
      underline = true;
      update_in_insert = false;
      float = {
        border = "rounded";
        source = "if_many";
      };
      signs.text = raw ''
        {
          [vim.diagnostic.severity.ERROR] = "●",
          [vim.diagnostic.severity.WARN] = "▲",
          [vim.diagnostic.severity.INFO] = "■",
          [vim.diagnostic.severity.HINT] = "◆",
        }
      '';
    };

    # Remove Neovim 0.11 default `gr*` LSP mappings shadowed by `gr` (Snacks.picker.lsp_references),
    # and map `jsonc` buffers to the `json` Treesitter parser (nvim-treesitter main drops `jsonc`).
    extraConfigLua = ''
      for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt" }) do
        pcall(vim.keymap.del, "n", lhs)
      end
      pcall(vim.keymap.del, "x", "gra")
      pcall(vim.treesitter.language.register, "json", "jsonc")
    '';

    autoGroups.user_editor.clear = true;

    autoCmd = [
      {
        group = "user_editor";
        event = "TextYankPost";
        callback = raw "function() vim.hl.on_yank({ timeout = 150 }) end";
      }
      {
        group = "user_editor";
        event = "BufReadPost";
        callback = raw ''
          function(event)
            vim.api.nvim_buf_call(event.buf, function()
              if vim.bo.filetype == "gitcommit" or vim.bo.filetype == "gitrebase" then
                return
              end
              local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
              if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(event.buf) then
                pcall(vim.api.nvim_win_set_cursor, 0, mark)
              end
            end)
          end
        '';
      }
      {
        group = "user_editor";
        event = "FileType";
        callback = raw ''
          function(event)
            if vim.bo[event.buf].buftype ~= "" then
              return
            end
            local size = vim.fn.getfsize(vim.api.nvim_buf_get_name(event.buf))
            if size > 1024 * 1024 or vim.api.nvim_buf_line_count(event.buf) > 20000 then
              vim.opt_local.foldmethod = "manual"
              return
            end
            if pcall(vim.treesitter.start, event.buf) then
              vim.opt_local.foldmethod = "expr"
              local ok, ts = pcall(require, "nvim-treesitter")
              if ok and type(ts.indentexpr) == "function" then
                vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
              end
            end
          end
        '';
      }
      {
        group = "user_editor";
        event = "VimResized";
        command = "wincmd =";
      }
      {
        group = "user_editor";
        event = [
          "FocusGained"
          "TermClose"
          "TermLeave"
        ];
        callback = raw ''
          function()
            if vim.fn.getcmdwintype() == "" then
              vim.cmd("checktime")
            end
          end
        '';
      }
    ];
  };
}
