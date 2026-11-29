# I need to source library code by path because this is a bootstrapping problem. On new installs, nothing will be
# installed into "$nu.default-config-dir/scripts" yet.
use scripts/zdu.nu [err nu-config-backup nu-config-install nu-config-upstream]

const DIR = path self | path dirname

# This script is designed to bootstrap a fresh installation of Nushell with my personal configuration. Similarly, it
# helps to re-install the configuration and backup the current configuration.

const config_registry = {
    config: {
        filename: "config.nu"
        backup_success_msg: "Main 'config.nu' configuration file backed up."
        install_success_msg: "Main 'config.nu' configuration file installed."
        upstream_success_msg: "Main 'config.nu' configuration file upstreamed."
    }
    atuin: {
        filename: "vendor/autoload/atuin.nu"
        backup_success_msg: "Atuin configuration file backed up."
        install_success_msg: "Atuin configuration file installed."
        upstream_success_msg: "Atuin configuration file upstreamed."
    }
    bash_completer: {
        filename: "scripts/bash-completer.nu"
        backup_success_msg: "Bash completer library file backed up."
        install_success_msg: "Bash completer library file installed."
        upstream_success_msg: "Bash completer library file upstreamed."
    }
    dictation: {
        filename: "scripts/dictation.nu"
        backup_success_msg: "'dictation' library file backed up."
        install_success_msg: "'dictation' library file installed."
        upstream_success_msg: "'dictation' library file upstreamed."
    }
    file_set: {
        filename: "scripts/file-set.nu"
        backup_success_msg: "'file-set' library file backed up."
        install_success_msg: "'file-set' library file installed."
        upstream_success_msg: "'file-set' library file upstreamed."
    }
    lib: {
        filename: "scripts/lib.nu"
        backup_success_msg: "Library file backed up."
        install_success_msg: "Library file installed."
        upstream_success_msg: "Library file upstreamed."
    }
    mac_os: {
        filename: "scripts/mac-os.nu"
        backup_success_msg: "macOS library file backed up."
        install_success_msg: "macOS library file installed."
        upstream_success_msg: "macOS library file upstreamed."
    }
    my_git_lib: {
        filename: "scripts/my-git-lib.nu"
        backup_success_msg: "'my-git' library file backed up."
        install_success_msg: "'my-git' library file installed."
        upstream_success_msg: "'my-git' library file upstreamed."
    }
    my_git_module: {
        filename: "scripts/my-git-module.nu"
        backup_success_msg: "'my-git' module file backed up."
        install_success_msg: "'my-git' module file installed."
        upstream_success_msg: "'my-git' module file upstreamed."
    }
    my-dir: {
        filename: "scripts/my-dir.nu"
        backup_success_msg: "'my-dir' library file backed up."
        install_success_msg: "'my-dir' library file installed."
        upstream_success_msg: "'my-dir' library file upstreamed."
    }
    node: {
        filename: "scripts/node.nu"
        backup_success_msg: "Node.js library file backed up."
        install_success_msg: "Node.js library file installed."
        upstream_success_msg: "Node.js library file upstreamed."
    }
    open_jdk: {
        filename: "scripts/open-jdk.nu"
        backup_success_msg: "OpenJDK library file backed up."
        install_success_msg: "OpenJDK library file installed."
        upstream_success_msg: "OpenJDK library file upstreamed."
    }
    gpt-usage-module: {
        filename: "scripts/gpt-usage-module.nu"
        backup_success_msg: "GPT usage module backed up."
        install_success_msg: "GPT usage module installed."
        upstream_success_msg: "GPT usage module upstreamed."
    }
    postgres: {
        filename: "scripts/postgres.nu"
        backup_success_msg: "Postgres lib file backed up."
        install_success_msg: "Postgres lib file installed."
        upstream_success_msg: "Postgres lib file upstreamed."
    }
    starship: {
        filename: "vendor/autoload/starship.nu",
        backup_success_msg: "Starship configuration file backed up."
        install_success_msg: "Starship configuration file installed."
        upstream_success_msg: "Starship configuration file upstreamed."
    }
    subject: {
        filename: "scripts/subject.nu"
        backup_success_msg: "'subject' library file backed up."
        install_success_msg: "'subject' library file installed."
        upstream_success_msg: "'subject' library file upstreamed."
    }
    nu_scripts_sourcer: {
        filename: "vendor/autoload/nu-scripts-sourcer.nu"
        backup_success_msg: "'nushell/nu_scripts' sourcer file backed up."
        upstream_success_msg: "'nushell/nu_scripts' sourcer file upstreamed."
    }
    work-trees: {
        filename: "scripts/work-trees.nu",
        backup_success_msg: "Git work trees lib file backed up."
        install_success_msg: "Git work trees lib file installed."
        upstream_success_msg: "Git work trees lib file backed upstreamed."
    }
    zo: {
        filename: "scripts/zo-module.nu"
        backup_success_msg: "'zo' module file backed up."
        install_success_msg: "'zo' module file installed."
        upstream_success_msg: "'zo' module file upstreamed."
    }
    zoxide: {
        filename: "vendor/autoload/zoxide.nu"
        backup_success_msg: "zoxide configuration file backed up."
        install_success_msg: "zoxide configuration file installed."
        upstream_success_msg: "zoxide configuration file upstreamed."
    }
    zdu: {
        filename: "scripts/zdu.nu"
        backup_success_msg: "Zero-deps-utility lib file backed up."
        install_success_msg: "Zero-deps-utility lib file installed."
        upstream_success_msg: "Zero-deps-utility lib file upstreamed."
    }
}

def config_names [] {
    $config_registry | transpose key | get key
}

export def backup [name: string@config_names] {
    cd $DIR

    let config = $config_registry | get $name
    nu-config-backup $config.filename $config.backup_success_msg
}

export def install [name: string@config_names, nu_scripts_dir?: string] {
    cd $DIR

    let config = $config_registry | get $name

    if ($name == "nu_scripts_sourcer") {
        let installed_file_path = [$nu.default-config-dir $config.filename] | path join
        if ($installed_file_path | path exists) {
            err $"A configuration file is already installed at '($installed_file_path)'. You must back it up first."
        }
        install-nu-scripts-sourcer $installed_file_path $nu_scripts_dir
        return
    }

    nu-config-install $config.filename $config.install_success_msg
}

export def upstream [name: string@config_names] {
    cd $DIR

    let config = $config_registry | get $name
    nu-config-upstream $config.filename $config.upstream_success_msg
}

# There are many custom completion scripts and other neat scripts in the official "nu_scripts" repository: https://github.com/nushell/nu_scripts/tree/4eab7ea772f0a288c99a79947dd332efc1884315
# We need to generate a script that hardcodes the file paths to a local clone of that repository. This script will source
# the scripts from the local clone. The script is named "nu-scripts-sourcer.nu".
def install-nu-scripts-sourcer [installed_file_path nu_scripts_dir?] {
    cd $DIR

    if ($nu_scripts_dir == null) {
        # There's nothing to source. In this case, you may have a fresh install of Nu and you haven't cloned the
        # 'nu_scripts' repository yet.
        "" | save --raw $installed_file_path
        print "Blank 'nu-scripts-sourcer.nu' file created."
        return
    }

    if (not ($nu_scripts_dir | path exists)) {
        err $"The directory '($nu_scripts_dir)' does not exist."
    }

    let completion_short_paths = [
        # The completions for 'git checkout ' don't yield values of tags. I think I've run into some other missing cases
        # too. I'm happy to just use Bash completion for 'git'.
        # "git/git-completions.nu",

        "gh/gh-completions.nu"
        "cargo/cargo-completions.nu"
        "less/less-completions.nu"
        "make/make-completions.nu"
        "npm/npm-completions.nu"
        "poetry/poetry-completions.nu"
        "rg/rg-completions.nu"
        "rustup/rustup-completions.nu"
        "tar/tar-completions.nu"
    ]

    let source_lines = $completion_short_paths | each { |it|
        let path = [$nu_scripts_dir custom-completions $it ] | path join
        if (not ($path | path exists)) {
            err $"The completion script '($path)' does not exist."
        }
        let abs_path = $path | path expand
        $'source "($abs_path)"'
    }

    let source_block = $source_lines | str join (char newline) | $in + (char newline)
    $source_block | save --raw $installed_file_path
    print $"'nu_scripts' sourcer file generated and using ($completion_short_paths | length) completion scripts."
}

# Install the one-shot Bash completion script. I'm not bothering supporting the "backup" flow for this script because
# I don't have a reason to edit it. If I need to add features or implement bug fixes I would do that in the version
# controlled file.
export def install-one-shot-bash-completion [] {
    cd $DIR

    let script_name = "one-shot-bash-completion.bash"
    let vcs_file_path = [(pwd) $script_name] | path join
    let installed_file_path = [$nu.default-config-dir $script_name] | path join
    cp $vcs_file_path $installed_file_path
}
