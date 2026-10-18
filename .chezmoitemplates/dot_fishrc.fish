fish_add_path --global $HOME/.local/bin $HOME/bin

if test -d $HOME/.cargo/bin
    fish_add_path --global $HOME/.cargo/bin
end

if set -q SSH_CONNECTION
    set -gx EDITOR vim
else if type -q nvim
    set -gx EDITOR nvim
else
    set -gx EDITOR vim
end

if status is-interactive
    if type -q eza
        alias ls='eza --icons'
    else if type -q exa
        alias ls='exa --icons'
    end

    function la --description 'List all files with icons when available'
        if type -q eza
            command eza --icons -la $argv
        else if type -q exa
            command exa --icons -la $argv
        else
            command ls -la $argv
        end
    end

    function v --description 'Open the preferred editor'
        command $EDITOR $argv
    end

    function t --wraps task --description 'Run Task'
        command task $argv
    end

    # Zoxide provides `z` and `zi` while autojump can keep owning `j`.
    if type -q zoxide; and not set -q _CHEZMOI_ZOXIDE_INITIALIZED
        # Migrate the XDG/Nix autojump database when zoxide is still empty.
        set -l zoxide_entries (zoxide query --list 2>/dev/null)
        if test (count $zoxide_entries) -eq 0; and type -q autojump
            zoxide import --merge autojump >/dev/null 2>&1
        end

        zoxide init fish | source
        set -g _CHEZMOI_ZOXIDE_INITIALIZED 1
    end

    # Atuin owns interactive history search (Ctrl-R and Up Arrow).
    if type -q atuin; and not set -q _CHEZMOI_ATUIN_INITIALIZED
        atuin init fish | source
        set -g _CHEZMOI_ATUIN_INITIALIZED 1
    end

    # Use the prompt configuration managed by chezmoi.
    if type -q oh-my-posh; and test -r "$HOME/ohmyposh.config.toml"; and not set -q _CHEZMOI_OH_MY_POSH_INITIALIZED
        oh-my-posh init fish --config "$HOME/ohmyposh.config.toml" | source
        set -g _CHEZMOI_OH_MY_POSH_INITIALIZED 1
    end
end
