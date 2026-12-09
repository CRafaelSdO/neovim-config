-- Configuring the clipboard for synchronization with the system when using WSL
vim.g.clipboard = {
    name = "WSL-Clipboard",

    copy = {
        ["+"] = "win32yank.exe -i --crlf",
        ["*"] = "win32yank.exe -i --crlf",
    },

    paste = {
        ["+"] = "win32yank.exe -o --lf",
        ["*"] = "win32yank.exe -o --lf",
    },

    cache_enabled = 0,
}
