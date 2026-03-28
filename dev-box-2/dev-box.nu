# Build and configure a Linux "dev box" VM using Tart.
#
# (WARNING: The following snippet is from my `dev-box` branch. I'm having some analysis paralysis with where I define the code. Not sure what is right yet. Just need to experiment) This script handles the "build" side of the dev box lifecycle: pulling base images, creating VMs, and installing tools
# inside them. For day-to-day "start/stop/connect" operations, see nushell/scripts/dev-box.nu.

use std/log

const BASE_IMAGE = "ghcr.io/cirruslabs/debian:latest"
const DEFAULT_VM = "dev-box"

# Start a dev box VM and map a host directory into the guest.
#
# Defaults to mapping the current working directory as "workspace".
export def start [
    name: string = $DEFAULT_VM
    --dir: string
    --read-only(-r)
] {
    log debug $"Creating VM '($name)' from image '($BASE_IMAGE)'..."
    ^tart clone $BASE_IMAGE $name

    let host_dir = if $dir == null { (pwd) } else { ($dir | path expand) }
    let share = if $read_only {
        $"workspace:($host_dir):ro"
    } else {
        $"workspace:($host_dir)"
    }

    let tart_args = [run $name --no-graphics --dir $share]
    let job_id = (job spawn -t $"dev-box-2-start:($name)" {
        ^tart ...$tart_args | complete
    })

    log debug $"Started background job ($job_id) for VM '($name)'."
    let ip = (vm wait-for-ip $name)
    log debug $"VM '($name)' is running at ($ip)"

    vm configure-ssh $name
}

export def list [] {
    ^tart list --format json | from json
}

export def stop [
    name: string = $DEFAULT_VM
    --timeout(-t): int
] {
    mut args = [stop $name]
    if $timeout != null {
        $args = ($args | append ["--timeout" ($timeout | into string)])
    }

    ^tart ...$args
}

export def suspend [name: string = $DEFAULT_VM] {
    ^tart suspend $name
}

export def delete [name: string = $DEFAULT_VM] {
    ^tart delete $name
}
