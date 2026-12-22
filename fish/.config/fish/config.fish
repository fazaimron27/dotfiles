# ============================================================
# Fish basics
# ============================================================

set -g fish_greeting

# ============================================================
# Tool source priority summary (troubleshooting reference)
#
#   deno -> official installer (~/.deno)
#   node -> fnm
#   *    -> Fedora system (dnf) wins over Homebrew by default
#
# Homebrew bin dirs are appended (low priority, fallback only)
# near the end of this file, not prepended.
# ============================================================

# ============================================================
# PATH helpers
#
# These manipulate PATH for the current shell only.
# They also remove duplicates before adding a directory.
# ============================================================

function __path_prepend
    for dir in $argv
        if test -d "$dir"
            set -gx PATH (string match -v -- "$dir" $PATH)
            set -gx PATH "$dir" $PATH
        end
    end
end

function __path_append
    for dir in $argv
        if test -d "$dir"
            set -gx PATH (string match -v -- "$dir" $PATH)
            set -gx PATH $PATH "$dir"
        end
    end
end

# ============================================================
# Homebrew environment
#
# Load Homebrew variables first. Its bin directories will be
# moved behind Fedora's system paths later in this file.
# ============================================================

if test -x /home/linuxbrew/.linuxbrew/bin/brew
    /home/linuxbrew/.linuxbrew/bin/brew shellenv fish | source
end

# ============================================================
# Go (GOBIN)
#
# Fixed install location for `go install`. GOMODCACHE and
# other go env vars are set once via `go env -w` and persisted
# in ~/.config/go/env, not here.
# ============================================================

set -gx GOBIN "$HOME/.local/bin"

# ============================================================
# General user binaries
# ============================================================

__path_prepend "$HOME/bin"
__path_prepend "$HOME/.local/bin"
__path_prepend "$HOME/.config/composer/vendor/bin"

# ============================================================
# Zerobrew (zb)
#
# Experimental fast Homebrew-compatible installer. Binaries
# installed via `zb install` are symlinked here.
# ============================================================

# __path_prepend "$HOME/.local/share/zerobrew/prefix/bin"

# ============================================================
# pnpm
#
# The pnpm executable is directly inside PNPM_HOME,
# not inside PNPM_HOME/bin.
# ============================================================

set -gx PNPM_HOME "$HOME/.local/share/pnpm"
__path_prepend "$PNPM_HOME/bin"

# ============================================================
# Bun
# ============================================================

set -gx BUN_INSTALL "$HOME/.bun"
__path_prepend "$BUN_INSTALL/bin"

# ============================================================
# Opencode
# ============================================================

set -gx OPENCODE_INSTALL "$HOME/.opencode"
__path_prepend "$OPENCODE_INSTALL/bin"

# ============================================================
# Nix user profile
#
# __path_prepend already checks that the directory exists,
# so no separate `if test -d` guard is needed here.
# ============================================================

# __path_prepend "$HOME/.nix-profile/bin"

# ============================================================
# Init-hook cache
#
# Several tools below (devbox, zoxide, atuin, starship) generate
# a shell script on every single startup, which adds real latency
# when they stack up. Cache each generated script to disk and
# only regenerate it when the tool's reported version differs
# from the version stored in the cache file.
#
# Version string is used instead of binary mtime: some package
# managers (or a symlink swap) can leave a binary's mtime
# unchanged across an upgrade, which would silently serve a
# stale cached script forever. Comparing versions catches every
# real upgrade regardless of what happens to file timestamps.
# ============================================================

set -g __init_cache_dir "$HOME/.cache/fish/init-hooks"
mkdir -p "$__init_cache_dir"

function __cached_init --description "Cache and source a tool's init script, invalidated by version string"
    set -l tool $argv[1]
    set -l version_cmd $argv[2]
    set -l gen_cmd $argv[3..-1]
    set -l cache_file "$__init_cache_dir/$tool.fish"

    if not command -q $tool
        return
    end

    set -l version_lines (eval $version_cmd 2>/dev/null)
    set -l current_version $version_lines[1]
    set -l cached_version ""

    if test -f "$cache_file"
        set cached_version (head -n 1 "$cache_file" | string replace -r '^# version: ' '')
    end

    if test -z "$current_version"; or test "$current_version" != "$cached_version"
        echo "# version: $current_version" >"$cache_file"
        $gen_cmd >>"$cache_file"
    end

    source "$cache_file"
end

# ============================================================
# Devbox global environment
# ============================================================

# if not set -q devbox_no_prompt
#     set -U devbox_no_prompt true
# end

# __cached_init devbox "devbox version" devbox global shellenv --init-hook

# ============================================================
# asdf
#
# Keep asdf available for runtimes managed through asdf.
# Deno official and fnm are initialized afterward so they win.
# ============================================================

# set -l asdf_data_dir "$HOME/.asdf"

# if set -q ASDF_DATA_DIR
#     set asdf_data_dir "$ASDF_DATA_DIR"
# end

# __path_prepend "$asdf_data_dir/shims"

# ============================================================
# Official Deno
#
# This takes priority over Homebrew Deno.
# ============================================================

set -gx DENO_INSTALL "$HOME/.deno"
__path_prepend "$DENO_INSTALL/bin"

# ============================================================
# fnm
#
# Remove stale fnm multishell entries before creating the
# current one. This prevents duplicates after `exec fish`
# or repeatedly sourcing config.fish. fnm's env output embeds
# a per-process socket path, so it is NOT cached like the
# other init hooks below.
# ============================================================

set -l path_without_old_fnm

for path_entry in $PATH
    if not string match -q -r /fnm_multishel/ -- "$path_entry"
        if not contains -- "$path_entry" $path_without_old_fnm
            set -a path_without_old_fnm "$path_entry"
        end
    end
end

set -gx PATH $path_without_old_fnm
set -e FNM_MULTISHELL_PATH

if command -q fnm
    fnm env --use-on-cd --shell fish | source
end

# ============================================================
# Homebrew priority
#
# Homebrew remains available, but its shared bin directories
# become fallbacks behind Fedora's system commands.
# ============================================================

if set -q HOMEBREW_PREFIX
    __path_append "$HOMEBREW_PREFIX/bin"
    __path_append "$HOMEBREW_PREFIX/sbin"

    # Explicitly prefer the Homebrew yt-dlp formula.
    # This does not promote curl, node, Python, etc.
    # __path_prepend "$HOMEBREW_PREFIX/opt/yt-dlp/bin"
end

# Remove temporary configuration helpers and variables.
# __cached_init is kept alive: it is reused below for zoxide,
# atuin, and starship, then erased at the very end of the file.
functions -e __path_prepend __path_append

# set -e asdf_data_dir
set -e path_without_old_fnm
set -e path_entry

# ============================================================
# Interactive shell configuration
# ============================================================

if status is-interactive

    # --------------------------------------------------------
    # Aliases
    # --------------------------------------------------------

    alias pn=pnpm

    alias sn=bye
    alias adios=bye

    alias rn=vrm
    alias reiniciar=vrm

    alias cat=bat
    alias please=sudo
    alias upostman="~/bin/update-postman.sh"

    # alias astronvim="NVIM_APPNAME=astronvim nvim"
    # alias nvchad="NVIM_APPNAME=nvchad nvim"

    # alias speedy="$HOME/.cli/speedtest"

    # --------------------------------------------------------
    # Abbreviations
    # --------------------------------------------------------

    abbr -a dotf "$HOME/.dotfiles"
    abbr -a docs "$HOME/Documents"
    abbr -a pics "$HOME/Pictures"
    abbr -a vids "$HOME/Videos"
    abbr -a down "$HOME/Downloads"

    abbr -a gst "git status"
    abbr -a gf "git fetch"
    abbr -a gpl "git pull"
    abbr -a gcm "git commit"
    abbr -a gco "git checkout"
    abbr -a gbr "git branch"
    abbr -a gcl "git clone"

    # abbr -a web-start "sudo ~/.script/start_web_stack.sh"
    # abbr -a web-stop "sudo ~/.script/stop_web_stack.sh"
    # abbr -a web-restart "sudo ~/.script/restart_web_stack.sh"

    # --------------------------------------------------------
    # zoxide
    #
    # Officially replaces cd without aliasing cd=z.
    # It also provides cdi for interactive selection.
    # --------------------------------------------------------

    __cached_init zoxide "zoxide --version" zoxide init fish --cmd cd

    # --------------------------------------------------------
    # Atuin
    # --------------------------------------------------------

    if command -q atuin
        set -gx ATUIN_NOBIND true

        __cached_init atuin "atuin --version" atuin init fish

        # Ctrl-F in default and insert modes
        bind \cf _atuin_search
        bind -M insert \cf _atuin_search
    end

    # --------------------------------------------------------
    # Utility functions
    # --------------------------------------------------------

    # function peek --description "Fuzzy-find a file and preview it with bat"
    #     fzf --preview \
    #         "bat --color=always --style=numbers --line-range=:500 {}"
    # end

    # function bgrep --description "ripgrep piped through bat for nicer output"
    #     rg --color=always --line-number $argv |
    #         bat --color=always --style=grid
    # end

    # function ffind --description "Fuzzy-find any file (incl. hidden, excl. .git)"
    #     fd --hidden --follow --exclude .git |
    #         fzf --preview \
    #             "bat --color=always --style=numbers --line-range=:500 {}"
    # end

    # function y --description "Open yazi and cd into the last visited directory on exit"
    #     set -l tmp (mktemp -t "yazi-cwd.XXXXXX")

    #     yazi $argv --cwd-file="$tmp"

    #     if set -l cwd (command cat -- "$tmp")
    #         if test -n "$cwd"; and test "$cwd" != "$PWD"
    #             builtin cd -- "$cwd"
    #         end
    #     end

    #     rm -f -- "$tmp"
    # end

    # --------------------------------------------------------
    # Project runners (bmark / playmark / fluentui)
    #
    # These three follow an identical pattern: cd into a fixed
    # project directory, run `mix <name> $argv`, then return to
    # the original directory while preserving mix's exit code.
    # Defined via a factory instead of copy-pasting the body
    # three times.
    # --------------------------------------------------------

    function __make_project_runner --description "Generate a `mix <name>` runner function bound to a fixed directory"
        set -l fn_name $argv[1]
        set -l project_dir $argv[2]
        set -l mix_task $argv[3]

        function $fn_name --inherit-variable project_dir --inherit-variable mix_task --description "Run $mix_task from anywhere"
            if not test -d "$project_dir"
                echo "Directory not found: $project_dir"
                return 1
            end

            pushd "$project_dir" >/dev/null
            or return 1

            if test "$mix_task" = bmark; and test (count $argv) -eq 0
                command mix bmark help
            else
                command mix $mix_task $argv
            end

            set -l exit_status $status
            popd >/dev/null
            return $exit_status
        end
    end

    __make_project_runner bmark "$HOME/Documents/Sites/Dojo/bmark" bmark
    __make_project_runner playmark "$HOME/Documents/Sites/Dojo/playmark" playmark
    __make_project_runner fluentui "$HOME/Documents/Sites/Dojo/FluenTUI" fluentui

    functions -e __make_project_runner

    # --------------------------------------------------------
    # Prompt
    # --------------------------------------------------------

    __cached_init starship "starship --version" starship init fish

    # --------------------------------------------------------
    # Zellij
    #
    # Auto-launch on interactive shells only. This must stay
    # inside the `status is-interactive` guard: outside of it,
    # this would also fire for non-interactive fish invocations
    # (editor tooling, git hooks, scripts using fish -c, etc.),
    # which have no TTY for Zellij to attach to.
    # --------------------------------------------------------

    # if not set -q ZELLIJ
    #     zellij
    # end

end

# Now that zoxide/atuin/starship have had a chance to use it,
# __cached_init and its supporting variable can be cleaned up.
functions -e __cached_init
set -e __init_cache_dir

# ============================================================
# Optional configuration
# ============================================================

# set -gx GPG_TTY (tty)

# set -gx NIX_CONFIG \
#     "experimental-features = nix-command flakes ca-derivations"
