# I need to source library code by path because this is a bootstrapping problem. On new installs, nothing will be
# installed into "$nu.default-config-dir/scripts" yet.
use ../nushell/scripts/zdu.nu err
export use llm-agent-setup-module.nu *

const DIR = path self | path dirname
const NUTEST_REPO_URL = "https://github.com/vyadh/nutest.git"
const NUTEST_COMMIT = "c46af12bc6e3819b95d69f54f35526ca3e5810d6"


# Install Nutest module from source.
#
# Call to action: periodically check the upstream and update `NUTEST_COMMIT` as needed.
#
# This command also patches a small problem in Nutest. Nutest dynamically constructs some Nu code with a `use`
# command and executes it, but it is not escaping the runner path. So for me, I was getting parse-time errors like the following:
#
#    use /Users/me/Library/Application Support/nushell/scripts/nutest/runner.nu *
#       ╰── module /Users/me/Library/Application not found
#
export def install-nutest [] {
    cd $DIR

    let source_parent_dir = "~/repos/opensource" | path expand
    let source_dir = [$source_parent_dir nutest] | path join
    let module_parent_dir = [$nu.default-config-dir scripts] | path join
    let module_dir = [$module_parent_dir nutest] | path join

    mkdir $source_parent_dir
    mkdir $module_parent_dir

    if ($source_dir | path exists) {
        ^git -C $source_dir fetch origin
    } else {
        ^git clone $NUTEST_REPO_URL $source_dir
    }

    ^git -C $source_dir checkout --detach $NUTEST_COMMIT

    let checked_out_commit = (^git -C $source_dir rev-parse HEAD | str trim)
    if ($checked_out_commit != $NUTEST_COMMIT) {
        err $"Expected Nutest commit ($NUTEST_COMMIT) but checked out ($checked_out_commit)."
    }

    patch-nutest-file (
        [$source_dir nutest orchestrator.nu] | path join
    ) "use ($runner_module) *" "use ($runner_module | to nuon) *"

    if ($module_dir | path exists) {
        rm -r -f $module_dir
    }
    cp -r ([$source_dir nutest] | path join) $module_parent_dir

    print $"Nutest commit ($NUTEST_COMMIT) installed to ($module_dir)."
    print $"Pinned sources saved in ($source_dir)."
}

# Patch the given Nutest source code file by replacing the "old" string with the "new" one.
#
def patch-nutest-file [file: path, old: string, new: string] {
    let contents = open --raw $file

    if not ($contents | str contains $old) {
        err $"Expected to patch '($file)' but the target text was not found."
    }

    $contents
      | str replace $old $new
      | save --force --raw $file
}
