# Structured Nushell commands over Tart VMs.
#
# These are general-purpose VM management commands that wrap Tart and return structured data (Nushell records/tables)
# instead of plain text. The "vm" namespace is intentionally distinct from "tart" — it represents my own interface
# over the underlying VM tooling.

# Completion: all VM names.
def vm-names [] {
    ^tart list --format json | from json | get Name
}

# Completion: only running VM names.
def vm-running-names [] {
    ^tart list --format json | from json | where State == "running" | get Name
}

# Completion: only non-running VM names (stopped or suspended). These are candidates for 'vm run'.
def vm-startable-names [] {
    ^tart list --format json | from json | where State != "running" | get Name
}

# Completion: only non-running VM names. These are safe candidates for 'vm delete'.
def vm-not-running-names [] {
    ^tart list --format json | from json | where State != "running" | get Name
}

# List VMs as a structured table.
#
# Returns a table with columns: Source, Name, Disk, Size, State, Running.
export def "vm list" [] {
    ^tart list --format json | from json
}

# Clone a VM from a source image (local or remote OCI).
export def "vm clone" [
    source: string@vm-names            # Source VM or OCI image name to clone from.
    name: string                       # Name for the new VM.
] {
    ^tart clone $source $name
    print $"VM '($name)' cloned from '($source)'."
}

# Run a VM (starts it). Runs headless (no graphics) by default.
#
# The VM process runs in the foreground of a background Nushell job so that the shell stays interactive.
export def "vm run" [
    name: string@vm-startable-names    # VM name (stopped or suspended VMs).
    --graphics                         # Open the GUI window (default is headless).
    --serial                           # Open serial console.
    --no-audio                         # Disable audio pass-through.
    --no-clipboard                     # Disable clipboard sharing.
    --recovery                         # Boot into recovery mode.
    --vnc                              # Use screen sharing.
    --disk: string                     # Additional disk attachment (path[:options]).
    --dir: string                      # Directory share ([name:]path[:options]).
    --nested                           # Enable nested virtualization.
    --net-bridged: string              # Use bridged networking (interface name).
    --net-softnet                      # Use Softnet networking.
    --net-host                         # Restrict to host-only network.
    --root-disk-opts: string           # Root disk options (e.g. "ro", "sync=none").
    --suspendable                      # Enable suspend support (disables audio/entropy).
] {
    mut args = [run $name]
    if not $graphics {
        $args = ($args | append "--no-graphics")
    }
    if $serial {
        $args = ($args | append "--serial")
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
    if $disk != null {
        $args = ($args | append ["--disk" $disk])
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
    if $net_softnet {
        $args = ($args | append "--net-softnet")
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

    let tart_args = $args
    let job_id = (job spawn -t $"vm-run:($name)" {
        ^tart ...$tart_args
    })

    # Give tart a moment to fail fast (e.g. VM limit exceeded). If the job dies immediately, surface the error.
    sleep 2sec

    let jobs = (job list | where id == $job_id)
    if ($jobs | is-empty) {
        # Job already exited — tart failed. Try running it synchronously to get the error message.
        let result = (do { ^tart ...$tart_args } | complete)
        error make {msg: ($result.stderr | str trim)}
    }

    # Wait for the VM to get an IP address to confirm it's truly running.
    mut attempts = 0
    loop {
        $attempts = $attempts + 1
        if $attempts > 30 {
            print $"Warning: VM '($name)' started but no IP address detected yet. Check with 'vm list'."
            return
        }
        let ip = (do { ^tart ip $name } | complete)
        if $ip.exit_code == 0 and ($ip.stdout | str trim) != "" {
            print $"VM '($name)' is running at ($ip.stdout | str trim)"
            return
        }
        sleep 2sec
    }
}

# Stop a running VM.
export def "vm stop" [
    name: string@vm-running-names  # VM name (only running VMs).
    --timeout(-t): int             # Seconds to wait for graceful shutdown before force kill (default: 30).
] {
    mut args = [stop $name]
    if $timeout != null {
        $args = ($args | append ["--timeout" ($timeout | into string)])
    }
    ^tart ...$args
    print $"VM '($name)' stopped."
}

# Delete a VM.
export def "vm delete" [
    ...names: string@vm-not-running-names  # One or more VM names to delete (non-running only).
] {
    if ($names | is-empty) {
        error make {msg: "At least one VM name is required."}
    }
    ^tart delete ...$names
    print $"Deleted: ($names | str join ', ')"
}

# Suspend a running VM.
#
# The VM must have been started with --suspendable for this to work.
export def "vm suspend" [
    name: string@vm-running-names  # VM name (only running VMs).
] {
    ^tart suspend $name
    print $"VM '($name)' suspended."
}
