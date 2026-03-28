# The 'vm' module defines commands for working with virtual machines.

# This is partly a thin wrapper over the excellent Tart toolset and CLI (https://github.com/cirruslabs/tart). It also
# defines my own conventions for setting up SSH/directory connectivity between the host and guest.
#
# Cirrus (the maker of Tart) has really useful pre-made VM images. I'm still early in my understanding of them. I'm
# grateful for the "just works" nature of them, and how they have a "guest agent" Go binary baked in that provides a
# vsock interface (barely know what that is) that makes "tart exec" work. I'm trying to build a good intuition about
# connectivity into and out of the VM. It's an ongoing learning journey.
#
# Right now, I think ssh-ing with a ProxyCommand into "tart exec" is best because the .ssh/config entries (or VS Code
# remote dev config) can be stable on the VM name instead of hardcoding to an IP address which is a moving target.

use zdu.nu err
use std/log

# Get VM names but filter out the OCI ones because those are like "ghcr.io/cirruslabs/debian" and stuff. I just want to
# see my images like "dev-box".
def vm-local-records [] {
    tart list --format json | from json | where Source == "local"
}

def vm-local-names [] {
    vm-local-records | each { $in.Name }
}

def vm-running-local-names [] {
    vm-local-records | where State == "running" | each { $in.Name }
}

def vm-startable-local-names [] {
    vm-local-records | where State != "running" | each { $in.Name }
}

def vm-list-sources [] {
    [
        { value: "local", description: "Only local VMs" }
        { value: "oci", description: "Only OCI-backed VMs" }
    ]
}

def vm-rosetta-tags [] {
    ["rosetta"]
}

def vm-net-bridged-values [] {
    [
        { value: "list", description: "List available bridged interfaces" }
    ]
}

def vm-root-disk-opts [] {
    [
        "ro"
        "sync=none"
        "sync=fsync"
        "sync=full"
        "caching=automatic"
        "caching=cached"
        "caching=uncached"
    ]
}

# List VMs. Use --quiet for just names.
export def "vm list" [
    --source: string@vm-list-sources
] {
    mut args = [list --format json]
    if $source != null {
        $args = ($args | append ["--source" $source])
    }

    ^tart ...$args | from json
}

# Run a local VM. This is a thin wrapper over "tart run" that exposes all of
# Tart's options with tab completion.
#
# Note: consider making an agent skill to update/audit this command in relation to the `tart run` command. For example,
# when new options appear in `tart run`, we want to model them here.
export def "vm run" [
    name: string@vm-startable-local-names
    --no-graphics
    --serial
    --serial-path: string
    --no-audio
    --no-clipboard
    --recovery
    --vnc
    --vnc-experimental
    --disk: string
    --rosetta: string@vm-rosetta-tags
    --dir: string
    --nested
    --net-bridged: string@vm-net-bridged-values
    --net-softnet
    --net-softnet-allow: string
    --net-softnet-block: string
    --net-softnet-expose: string
    --net-host
    --root-disk-opts: string@vm-root-disk-opts
    --suspendable
    --capture-system-keys
    --no-trackpad
    --no-pointer
    --no-keyboard
] {
    if $vnc and $vnc_experimental {
        err "--vnc and --vnc-experimental are mutually exclusive."
    }

    mut use_softnet = $net_softnet
    if $net_softnet_allow != null or $net_softnet_block != null or $net_softnet_expose != null {
        $use_softnet = true
    }

    let network_mode_count = ([
        ($net_bridged != null)
        $use_softnet
        $net_host
    ] | where { |it| $it } | length)
    if $network_mode_count > 1 {
        err "--net-bridged, --net-softnet and --net-host are mutually exclusive."
    }

    mut args = [run $name]
    if $no_graphics {
        $args = ($args | append "--no-graphics")
    }
    if $serial {
        $args = ($args | append "--serial")
    }
    if $serial_path != null {
        $args = ($args | append ["--serial-path" $serial_path])
    }
    if $no_audio {
        $args = ($args | append "--no-audio")
    }
    if $no_clipboard {
        $args = ($args | append "--no-clipboard")
    }
    if $recovery {
        $args = ($args | append "--recovery")
    }
    if $vnc {
        $args = ($args | append "--vnc")
    }
    if $vnc_experimental {
        $args = ($args | append "--vnc-experimental")
    }
    if $disk != null {
        $args = ($args | append ["--disk" $disk])
    }
    if $rosetta != null {
        $args = ($args | append ["--rosetta" $rosetta])
    }
    if $dir != null {
        $args = ($args | append ["--dir" $dir])
    }
    if $nested {
        $args = ($args | append "--nested")
    }
    if $net_bridged != null {
        $args = ($args | append ["--net-bridged" $net_bridged])
    }
    if $use_softnet {
        $args = ($args | append "--net-softnet")
    }
    if $net_softnet_allow != null {
        $args = ($args | append ["--net-softnet-allow" $net_softnet_allow])
    }
    if $net_softnet_block != null {
        $args = ($args | append ["--net-softnet-block" $net_softnet_block])
    }
    if $net_softnet_expose != null {
        $args = ($args | append ["--net-softnet-expose" $net_softnet_expose])
    }
    if $net_host {
        $args = ($args | append "--net-host")
    }
    if $root_disk_opts != null {
        $args = ($args | append ["--root-disk-opts" $root_disk_opts])
    }
    if $suspendable {
        $args = ($args | append "--suspendable")
    }
    if $capture_system_keys {
        $args = ($args | append "--capture-system-keys")
    }
    if $no_trackpad {
        $args = ($args | append "--no-trackpad")
    }
    if $no_pointer {
        $args = ($args | append "--no-pointer")
    }
    if $no_keyboard {
        $args = ($args | append "--no-keyboard")
    }

    ^tart ...$args
}

# Gracefully stop a running VM. Tart sends ACPI shutdown to the guest OS.
# Use --timeout to limit how long to wait before force-killing.
export def "vm stop" [
    name: string@vm-running-local-names
    --timeout(-t): int
] {
    mut args = [stop $name]
    if $timeout != null {
        $args = ($args | append ["--timeout" ($timeout | into string)])
    }
    ^tart ...$args
}

# Delete one or more local VMs. Refuses to delete running VMs — stop them first.
# Accepts multiple names for batch cleanup.
export def "vm delete" [
    ...names: string@vm-startable-local-names
] {
    if ($names | is-empty) {
         err "At least one VM name is required."
    }

    let running = vm-running-local-names
    let still_running = ($names | where { |name| $name in $running })
    if not ($still_running | is-empty) {
         err $"Refusing to delete running VMs: ($still_running | str join ', ')."
    }

    let known = vm-local-names
    let unknown = ($names | where { |name| not ($name in $known) })
    if not ($unknown | is-empty) {
         err $"Unknown local VM names: ($unknown | str join ', ')."
    }

    ^tart delete ...$names
}

# Suspend a running VM to disk. The VM can be resumed later with "vm run" and
# will restore its full state (memory, processes). Useful for pausing a dev-box
# overnight without losing context.
export def "vm suspend" [
    name: string@vm-running-local-names
] {
    ^tart suspend $name
}

# Execute a command in a running VM via the Tart guest agent over virtio-socket.
# No SSH, no IP lookup, no passwords.
#
# The guest agent communicates over vsock (a hypervisor-level memory-mapped
# channel). Security is enforced by Unix file permissions on the control socket
# in ~/.tart/vms/<name>/ — only your macOS user can connect.
#
# Examples:
#   vm exec dev-box-2 uname -a           # run a command
#   vm exec -it dev-box-2 bash           # interactive shell (prefer "vm shell")
export def "vm exec" [
    name: string@vm-running-local-names
    --interactive(-i)           # Attach host stdin to the remote command
    --tty(-t)                   # Allocate a remote pseudo-terminal (PTY)
    ...command: string
] {
    if ($command | is-empty) {
        err "vm exec requires a command. Use 'vm shell' for an interactive shell."
    }

    mut args = [exec]

    if $interactive {
        $args = ($args | append "-i")
    }
    if $tty {
        $args = ($args | append "-t")
    }

    $args = ($args | append $name)
    $args = ($args | append $command)

    ^tart ...$args
}

# Open an interactive shell in a running VM via the Tart guest agent. This is an interesting alternative to ssh'ing into it.
# No IP addressing, no SSH keys, no passwords.
export def "vm shell" [
    name: string@vm-running-local-names
] {
    ^tart exec -i -t $name bash
}

# SSH into a running VM over vsock (no IP lookup, no host key churn). Tunnels
# the SSH connection through the guest agent via ProxyCommand
# ("tart exec -i <name> nc localhost 22") to reach the guest's sshd on
# localhost:22.
#
# Extra SSH flags can be passed as trailing arguments, e.g. for port forwarding:
#   vm ssh dev-box-2 -L 8080:localhost:8080
#
# Run "vm configure-ssh <name>" first to push your SSH key and write the
# ~/.ssh/config.d/ entry for VS Code Remote SSH.
#
export def "vm ssh" [
    name: string@vm-running-local-names
    --user(-u): string          # SSH user (default: admin)
    ...ssh_args: string
] {
    let ssh_user = if $user != null { $user } else { "admin" }

    mut args = [
        "-o" "StrictHostKeyChecking=no"
        "-o" "UserKnownHostsFile=/dev/null"
        "-o" "LogLevel=ERROR"
        "-o" $"ProxyCommand=tart exec -i ($name) nc localhost 22"
    ]
    $args = ($args | append $ssh_args)
    ^ssh ...$args $"($ssh_user)@($name)"
}

# Forward a host port to a port inside the VM. Uses an SSH tunnel over vsock,
# so no IP lookup is needed. After running this, localhost:<host_port> on your
# Mac reaches <vm_port> inside the guest.
#
# Examples:
#   vm forward dev-box-2 8080         # host 8080 → guest 8080
#   vm forward dev-box-2 8080 3000    # host 8080 → guest 3000
export def "vm forward" [
    name: string@vm-running-local-names
    host_port: int
    vm_port?: int
    --user(-u): string
] {
    let ssh_user = if $user != null { $user } else { "admin" }
    let guest_port = if $vm_port != null { $vm_port } else { $host_port }

    let forward = $"($host_port):localhost:($guest_port)"
    log debug $"Forwarding localhost:($host_port) → ($name):($guest_port)"

    let args = [
        -N -L $forward
        -o StrictHostKeyChecking=no
        -o UserKnownHostsFile=/dev/null
        -o LogLevel=ERROR
        -o $"ProxyCommand=tart exec -i ($name) nc localhost 22"
        $"($ssh_user)@($name)"
    ]
    ^ssh ...$args
}

# Configure SSH connectivity for a running Tart VM.
#
# Expects the guest image to include the Tart guest agent, and to have the SSH server running.
#
# Host side:
#   - writes a VM-specific SSH config entry
#   - ensures ~/.ssh/config includes ~/.ssh/config.d/*
#
# Guest side:
#   - appends your public key to authorized_keys
#
# This enables you to run "ssh <name>" on the host to easily connect to the VM.
#
export def "vm configure-ssh" [
    name: string@vm-running-local-names
    --user(-u): string          # Guest user (default: admin)
    --key: string               # Path to public key (default: ~/.ssh/id_ed25519.pub)
] {
    let ssh_user = if $user != null { $user } else { "admin" }
    let key_path = if $key != null { $key } else { "~/.ssh/id_ed25519.pub" | path expand }

    if not ($key_path | path exists) {
        err $"Public key not found: ($key_path)"
    }

    let pubkey = (open $key_path | str trim)

    let setup_script = $"mkdir -p /home/($ssh_user)/.ssh && chmod 700 /home/($ssh_user)/.ssh && echo '($pubkey)' >> /home/($ssh_user)/.ssh/authorized_keys && chmod 600 /home/($ssh_user)/.ssh/authorized_keys"

    log debug $"Running setup script in VM '($name)'"
    # I don't understand why sometimes this takes 5+ seconds. Is the guest still starting/booting? Or is there some
    # other indeterminism?
    ^tart exec -i $name sh -c $setup_script
    log debug $"SSH public key installed for '($ssh_user)' on VM '($name)'."

    let config_dir = "~/.ssh/config.d" | path expand
    mkdir $config_dir

    let ssh_config_path = "~/.ssh/config" | path expand
    let include_line = "Include config.d/*"
    if ($ssh_config_path | path exists) {
        let existing = (open $ssh_config_path)
        if not ($existing | str contains $include_line) {
            [$include_line $existing] | save -f $ssh_config_path
        }
    } else {
        [$include_line] | save $ssh_config_path
    }

    let host_file = $"($config_dir)/vm-($name)"
    [$"Host ($name)"
        $"    User ($ssh_user)"
        $"    ProxyCommand tart exec -i ($name) nc localhost 22"
        "    StrictHostKeyChecking no"
        "    UserKnownHostsFile /dev/null"
    ] | save -f $host_file

    log debug $"SSH config written to ($host_file). Testing SSH connectivity..."

    let test = (^ssh -o BatchMode=yes -o ConnectTimeout=5 $name true | complete)

    if $test.exit_code != 0 {
        error make {
            msg: $"SSH connectivity test failed for VM '($name)'."
            help: $"stderr: ($test.stderr)"
        }
    }

    log debug $"SSH connectivity verified. You can now use: ssh ($name)"
}

export def "vm wait-for-ip" [name: string@vm-running-local-names, timeout: duration = 10sec] {
    log debug $"Waiting for VM '($name)' to get an IP address..."
    let expire_time = (date now) + $timeout

    loop {
        if (date now) > $expire_time {
            err $"Timed out waiting for VM '($name)' to get an IP address."
        }

        log debug "Checking for IP address via 'tart ip'..."
        let result = (do { ^tart ip $name } | complete)
        if $result.exit_code == 0 and ($result.stdout | str trim) != "" {
            return ($result.stdout | str trim)
        }

        sleep 250ms
    }
}
