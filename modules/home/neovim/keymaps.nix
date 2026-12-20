{ lib, ... }:
let
  raw = expr: { __raw = expr; };

  windowMoveMaps =
    lib.concatMap
      (dir: [
        {
          mode = "n";
          key = "<C-${dir}>";
          action = "<C-w>${dir}";
          options = {
            silent = true;
            desc = "切换到相邻窗口";
          };
        }
        {
          mode = "n";
          key = "<leader>w${dir}";
          action = "<C-w>${dir}";
          options = {
            silent = true;
            desc = "切换到相邻窗口";
          };
        }
      ])
      [
        "h"
        "j"
        "k"
        "l"
      ];

  map = mode: key: action: desc: {
    inherit mode key action;
    options = {
      silent = true;
      inherit desc;
    };
  };
  nmap = map "n";
in
{
  programs.nixvim.keymaps = [
    (map [ "n" "i" "x" "s" ] "<C-s>" "<cmd>update<cr>" "保存文件")
    (nmap "<Esc>" "<cmd>nohlsearch<cr><Esc>" "取消搜索高亮")
    {
      mode = [
        "n"
        "x"
      ];
      key = "j";
      action = "v:count == 0 ? 'gj' : 'j'";
      options = {
        silent = true;
        expr = true;
        desc = "向下（兼容折行）";
      };
    }
    {
      mode = [
        "n"
        "x"
      ];
      key = "k";
      action = "v:count == 0 ? 'gk' : 'k'";
      options = {
        silent = true;
        expr = true;
        desc = "向上（兼容折行）";
      };
    }
    (map "x" "<" "<gv" "减少缩进并保持选区")
    (map "x" ">" ">gv" "增加缩进并保持选区")

    (nmap "<leader><space>" (raw "Snacks.picker.files") "查找文件")
    (nmap "<C-p>" (raw "Snacks.picker.files") "查找文件")
    (nmap "<leader>/" (raw "Snacks.picker.grep") "搜索项目文本")
    (nmap "<leader>," (raw "Snacks.picker.buffers") "切换缓冲区")
    (nmap "<leader>e" (raw "function() Snacks.explorer() end") "打开 / 关闭文件侧栏")
    (nmap "<leader>?" (raw "Snacks.picker.keymaps") "搜索快捷键")
    (nmap "<leader>h" (raw "function() Snacks.dashboard() end") "Home · 启动首页")
    (nmap "<leader>ff" (raw "Snacks.picker.files") "Files · 查找文件")
    (nmap "<leader>fg" (raw "Snacks.picker.grep") "Grep · 搜索项目文本")
    (map [ "n" "x" ] "<leader>fw" (raw "Snacks.picker.grep_word") "Word · 搜索光标词 / 选中文本")
    (nmap "<leader>fr" (raw "Snacks.picker.recent") "Recent · 最近文件")
    (nmap "<leader>fb" (raw "Snacks.picker.buffers") "Buffers · 缓冲区")
    (nmap "<leader>fh" (raw "Snacks.picker.help") "Help · 帮助文档")
    (nmap "<leader>fk" (raw "Snacks.picker.keymaps") "Keys · 快捷键")
    (nmap "<leader>fs" "<cmd>update<cr>" "Save · 保存文件")

    (nmap "]b" "<cmd>bnext<cr>" "下一个缓冲区")
    (nmap "[b" "<cmd>bprevious<cr>" "上一个缓冲区")
    (nmap "<leader>bb" (raw "Snacks.picker.buffers") "选择缓冲区")
    (nmap "<leader>bd" (raw "function() Snacks.bufdelete() end") "关闭缓冲区（保留窗口）")
    (nmap "<leader>bo" (raw "function() Snacks.bufdelete.other() end") "关闭其他缓冲区（未保存时询问）")

    (nmap "<leader>wv" "<cmd>vsplit<cr>" "Vertical · 左右分屏")
    (nmap "<leader>ws" "<cmd>split<cr>" "Split · 上下分屏")
    (nmap "<leader>wc" "<cmd>confirm close<cr>" "Close · 关闭窗口")
    (nmap "<leader>wo" "<cmd>confirm only<cr>" "Only · 只保留当前窗口")
    (nmap "<leader>we" "<C-w>=" "Equal · 均分窗口")
    (nmap "<leader>qq" "<cmd>confirm qall<cr>" "退出 Neovim（未保存时询问）")

    (map [ "n" "x" ] "<leader>cf"
      (raw "function() require('conform').format({ async = true, lsp_format = 'fallback' }) end")
      "Format · 格式化文件 / 选区"
    )
    (nmap "<leader>cd" (raw "vim.diagnostic.open_float") "查看当前行诊断")
    (nmap "<leader>cl" "<cmd>checkhealth vim.lsp<cr>" "检查语言服务器状态")
    (nmap "<leader>xx" (raw "Snacks.picker.diagnostics") "工作区诊断")
    (nmap "<leader>xd" (raw "Snacks.picker.diagnostics_buffer") "当前文件诊断")
    (nmap "<leader>xq" (raw "Snacks.picker.qflist") "Quickfix 列表")
    (nmap "]d" (raw "function() vim.diagnostic.jump({ count = 1, float = true }) end") "下一个诊断")
    (nmap "[d" (raw "function() vim.diagnostic.jump({ count = -1, float = true }) end") "上一个诊断")

    (nmap "<leader>gg" (raw "Snacks.picker.git_status") "Git 工作区状态")
    (nmap "<leader>gl" (raw "Snacks.picker.git_log") "Git 提交历史")
    (nmap "<leader>gf" (raw "Snacks.picker.git_log_file") "当前文件提交历史")
    (nmap "<leader>gb" (raw "Snacks.picker.git_branches") "Git 分支（回车可切换）")

    (map [ "n" "t" ] "<C-/>" (raw "function() Snacks.terminal.toggle() end") "打开 / 隐藏终端")
    (map [ "n" "t" ] "<C-_>" (raw "function() Snacks.terminal.toggle() end") "打开 / 隐藏终端")
    (nmap "<leader>tt" (raw "function() Snacks.terminal.toggle() end") "打开 / 隐藏终端")

    (nmap "<leader>uw"
      (raw ''function() vim.wo.wrap = not vim.wo.wrap; vim.notify("自动折行: " .. (vim.wo.wrap and "开启" or "关闭")) end'')
      "Wrap · 切换自动折行"
    )
    (nmap "<leader>un" (raw "function() vim.wo.relativenumber = not vim.wo.relativenumber end")
      "Number · 切换相对行号"
    )
    (nmap "<leader>uf"
      (raw ''function() vim.b.autoformat = not vim.b.autoformat; vim.notify("当前文件保存时格式化: " .. (vim.b.autoformat and "开启" or "关闭")) end'')
      "Format · 切换当前文件自动格式化"
    )
    (nmap "<leader>ud" (raw "function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end")
      "Diagnostics · 切换诊断显示"
    )
    (nmap "<leader>uh"
      (raw "function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 }) end")
      "Hints · 切换类型提示"
    )
  ]
  ++ windowMoveMaps;
}
