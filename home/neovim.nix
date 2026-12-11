{ pkgs, ... }:
let
  # Nix supplies native Treesitter parsers and queries; vim.pack manages Lua plugins.
  treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (
    p: with p; [
      bash
      c
      cpp
      diff
      json
      lua
      luadoc
      luap
      markdown
      markdown_inline
      nix
      printf
      python
      query
      regex
      rust
      toml
      vim
      vimdoc
      yaml
    ]
  );
  treesitterRuntime = pkgs.symlinkJoin {
    name = "neovim-project-parsers";
    paths = treesitter.dependencies;
  };
in
{
  # Individual links keep ~/.config/nvim (and vim.pack's lockfile) writable.
  xdg.configFile = {
    "nvim/init.lua".source = pkgs.replaceVars ./files/neovim/init.lua {
      inherit treesitter;
      treesitter_runtime = treesitterRuntime;
      pack_lock = ./files/neovim/nvim-pack-lock.snapshot.json;
    };
    "nvim/lua/options.lua".source = ./files/neovim/lua/options.lua;
    "nvim/lua/mappings.lua".source = ./files/neovim/lua/mappings.lua;
    "nvim/lua/autocmds.lua".source = ./files/neovim/lua/autocmds.lua;
    "nvim/lua/configs/lspconfig.lua".source = ./files/neovim/lua/configs/lspconfig.lua;
    "nvim/lua/plugins/init.lua".source = ./files/neovim/lua/plugins/init.lua;
    "nvim/colors/bluney.vim".source = ../assets/themes/bluney/colors/bluney.vim;
    "nvim/colors/bluney-light.vim".source = ../assets/themes/bluney/colors/bluney-light.vim;
  };
}
