let user_paths = [
    ($env.HOME | path join ".local" "bin")
    ($env.HOME | path join "bin")
]

$env.PATH = ($user_paths | append $env.PATH | uniq)

let cargo_bin = ($env.HOME | path join ".cargo" "bin")
if ($cargo_bin | path exists) {
    $env.PATH = ([$cargo_bin] | append $env.PATH | uniq)
}

$env.EDITOR = if ('SSH_CONNECTION' in $env) {
    "vim"
} else if (which nvim | is-not-empty) {
    "nvim"
} else {
    "vim"
}

# Keep Nushell's structured `ls`; provide the cross-shell convenience helpers.
def --wrapped la [...args: string] {
    if (which eza | is-not-empty) {
        ^eza --icons -la ...$args
    } else if (which exa | is-not-empty) {
        ^exa --icons -la ...$args
    } else {
        ^ls -la ...$args
    }
}

def --wrapped v [...args: string] {
    run-external $env.EDITOR ...$args
}

def --wrapped t [...args: string] {
    ^task ...$args
}

# Nix/XDG installations keep autojump's database under the platform data dir.
# Seed an empty zoxide database from it before loading the generated commands.
if ((which zoxide | is-not-empty) and (which autojump | is-not-empty)) {
    let zoxide_entries = (^zoxide query --list | lines)
    if ($zoxide_entries | is-empty) {
        ^zoxide import --merge autojump | complete | ignore
    }
}

# The generated integrations provide zoxide's `z`/`zi` commands and Atuin's
# history hooks/keybindings. Chezmoi refreshes them whenever this is rendered.
{{ if lookPath "zoxide" -}}
{{ output "zoxide" "init" "nushell" }}
{{ end -}}
{{ if lookPath "atuin" -}}
{{ output "atuin" "init" "nu" }}
{{ end -}}
let omp_config = ($env.HOME | path join "ohmyposh.config.toml")
if ((which oh-my-posh | is-not-empty) and ($omp_config | path exists)) {
    oh-my-posh init nu --config $omp_config
}
