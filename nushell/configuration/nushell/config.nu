$env.config.show_banner = false

# Lets the terminal report keys such as shift+backspace and shift+enter.
$env.config.use_kitty_protocol = true

mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")

# Theme

# Loads the theme that the theme hook linked for the current mode.
def --env load-theme [] {
    let theme_path = ($nu.default-config-dir | path join "theme.nuon")

    if not ($theme_path | path exists) {
        return
    }

    let theme = open $theme_path

    $env.config.color_config = $theme.color_config
    $env.config.menus = $env.config.menus | each {|menu| $menu | upsert style $theme.menu }
    $env.config.explore = $theme.explore
    $env.LS_COLORS = $theme.ls_colours | str join ":"
}

load-theme

$env.config.hooks.pre_prompt ++= [{ load-theme }]

# Kitty

# Sets or removes a user variable of the kitty window.
def set-kitty-variable [name: string, value: oneof<string, nothing>] {
    if $env.TERM? != "xterm-kitty" {
        return
    }

    if $value == null {
        print -n $"\e]1337;SetUserVar=($name)\a"
    } else {
        print -n $"\e]1337;SetUserVar=($name)=($value | encode base64)\a"
    }
}

# Kitty's own clearing moves the prompt away from where the line editor redraws it.
# Copying is left to kitty, since this nushell build cannot reach the system clipboard.
$env.config.hooks.pre_prompt ++= [{ set-kitty-variable handles "clear" }]
$env.config.hooks.pre_execution ++= [{ set-kitty-variable handles null }]

# Key bindings

source key-bindings.nu
