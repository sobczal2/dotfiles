# Login environment for every shell and for the graphical session
# (greetd sources ~/.profile before starting uwsm). Keep it POSIX sh.
export GOPATH="$HOME/go"

prepend_path() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) [ -d "$1" ] && PATH="$1:$PATH" ;;
    esac
}
prepend_path "$HOME/.local/share/JetBrains/Toolbox/scripts"
prepend_path "$GOPATH/bin"
prepend_path "$HOME/.cargo/bin"
prepend_path "$HOME/.opencode/bin"
prepend_path "$HOME/.local/bin"
unset -f prepend_path
export PATH
