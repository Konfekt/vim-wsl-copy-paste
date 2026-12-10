# Vim-WSL-Copy-Paste

This Vim plug-in adds mappings in `WSL` (Windows Subsystem for Linux) to write and read on the Microsoft Windows clipboard (`c`):

- to copy (yank) to the Windows clipboard by

    - `cy` (followed by a motion or text object), `cY` (yank from cursor to end of line) and `cyy` (yank the whole line) in normal mode
    - `Y` in visual mode

- to paste from the Windows clipboard by

    - `cp` and `cP` (paste after or before the cursor, optionally with a count) in normal mode
    - `P` in visual mode

Relies on the optional [vim-repeat](https://github.com/tpope/vim-repeat) for repeatability of `cp` and `cP` by the `.` command.

The plug-in is only active in `WSL`, that is, if `$WSLENV` is set, and needs `clip.exe` to copy and `pwsh.exe` or `powershell.exe` to paste. It uses the register `9` as a scratch register.

# Related

The repository [win-bash-xclip-xsel](https://github.com/Konfekt/win-bash-xclip-xsel) contributes a small Shell script to make `xclip` and `xsel` in `WSL` (or Git Bash) read and write on the Microsoft Windows clipboard instead of the Linux clipboard.

