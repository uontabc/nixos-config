{ lib, ... }:
let
  raw = expr: { __raw = expr; };

  map = mode: key: action: desc: {
    inherit mode key action;
    options = {
      silent = true;
      inherit desc;
    };
  };
  nmap = map "n";
  exprMap = key: action: desc: {
    mode = [
      "n"
      "x"
    ];
    inherit key action;
    options = {
      silent = true;
      expr = true;
      inherit desc;
    };
  };
  toggleTerm = raw "function() Snacks.terminal.toggle() end";

  windowMoveMaps =
    lib.concatMap
      (dir: [
        (nmap "<C-${dir}>" "<C-w>${dir}" "切换到相邻窗口")
        (map "t" "<C-${dir}>" "<C-\\><C-n><C-w>${dir}" "切换到相邻窗口")
        (nmap "<leader>w${dir}" "<C-w>${dir}" "切换到相邻窗口")
      ])
      [
        "h"
        "j"
        "k"
        "l"
      ];
in
{
  programs.nixvim.keymaps = [
    (map [ "n" "i" "x" "s" ] "<C-s>" "<cmd>update<cr>" "保存文件")
    (nmap "<Esc>" "<cmd>nohlsearch<cr><Esc>" "取消搜索高亮")
    (map "t" "<Esc><Esc>" "<C-\\><C-n>" "退出终端模式")
    (exprMap "j" "v:count == 0 ? 'gj' : 'j'" "向下（兼容折行）")
    (exprMap "k" "v:count == 0 ? 'gk' : 'k'" "向上（兼容折行）")
    (map "x" "<" "<gv" "减少缩进并保持选区")
    (map "x" ">" ">gv" "增加缩进并保持选区")

    (map [ "n" "x" "o" ] "s" (raw "function() require('flash').jump() end") "Flash · 快速跳转")
    (map [ "n" "x" "o" ] "S" (raw "function() require('flash').treesitter() end") "Flash · 语法树选中")
    (map "o" "r" (raw "function() require('flash').remote() end") "Flash · 远程操作")
    (map [ "o" "x" ] "R" (raw "function() require('flash').treesitter_search() end") "Flash · 语法树搜索")
    (nmap "]]" (raw "function() Snacks.words.jump(vim.v.count1) end") "下一个同符号引用")
    (nmap "[[" (raw "function() Snacks.words.jump(-vim.v.count1) end") "上一个同符号引用")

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
    (nmap "<leader>fn" (raw "Snacks.picker.notifications") "Notifications · 通知历史")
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

    (nmap "<leader>ss" (raw "function() require('persistence').load() end") "Session · 恢复当前目录会话")
    (nmap "<leader>sl" (raw "function() require('persistence').load({ last = true }) end")
      "Last · 恢复最近会话"
    )
    (nmap "<leader>sS" (raw "function() require('persistence').select() end") "Select · 选择会话")
    (nmap "<leader>sd" (raw "function() require('persistence').stop() end") "Disable · 退出时不保存会话")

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
    (nmap "<leader>gG" (raw "function() Snacks.lazygit() end") "Lazygit · 浮动终端")
    (nmap "<leader>gl" (raw "Snacks.picker.git_log") "Git 提交历史")
    (nmap "<leader>gf" (raw "Snacks.picker.git_log_file") "当前文件提交历史")
    (nmap "<leader>gb" (raw "Snacks.picker.git_branches") "Git 分支（回车可切换）")
    (nmap "<leader>gD" "<cmd>DiffviewOpen<cr>" "Diffview · 打开对比视图")
    (nmap "<leader>gH" "<cmd>DiffviewFileHistory %<cr>" "Diffview · 当前文件历史")
    (nmap "<leader>gx" "<cmd>DiffviewClose<cr>" "Diffview · 关闭对比视图")

    (map [ "n" "t" ] "<C-/>" toggleTerm "打开 / 隐藏终端")
    (map [ "n" "t" ] "<C-_>" toggleTerm "打开 / 隐藏终端")
    (nmap "<leader>tt" toggleTerm "打开 / 隐藏终端")

    (nmap "<leader>uw"
      (raw ''function() vim.wo.wrap = not vim.wo.wrap; vim.notify("自动折行: " .. (vim.wo.wrap and "开启" or "关闭")) end'')
      "Wrap · 切换自动折行"
    )
    (nmap "<leader>un"
      (raw ''function() vim.wo.relativenumber = not vim.wo.relativenumber; vim.notify("相对行号: " .. (vim.wo.relativenumber and "开启" or "关闭")) end'')
      "Number · 切换相对行号"
    )
    (nmap "<leader>uf"
      (raw ''function() vim.b.autoformat = not vim.b.autoformat; vim.notify("当前文件保存时格式化: " .. (vim.b.autoformat and "开启" or "关闭")) end'')
      "Format · 切换当前文件自动格式化"
    )
    (nmap "<leader>ud"
      (raw ''function() local enabled = not vim.diagnostic.is_enabled(); vim.diagnostic.enable(enabled); vim.notify("诊断显示: " .. (enabled and "开启" or "关闭")) end'')
      "Diagnostics · 切换诊断显示"
    )
    (nmap "<leader>uh"
      (raw ''function() local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }); vim.lsp.inlay_hint.enable(enabled, { bufnr = 0 }); vim.notify("类型提示: " .. (enabled and "开启" or "关闭")) end'')
      "Hints · 切换类型提示"
    )
    (nmap "<leader>um" "<cmd>RenderMarkdown toggle<cr>" "Markdown · 切换渲染预览")
  ]
  ++ windowMoveMaps;
}
