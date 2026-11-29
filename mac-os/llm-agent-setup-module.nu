use ../nushell/scripts/zdu.nu [bak-name-now err]

const DIR = path self | path dirname
const GLOBAL_RULES_SRC = [$DIR ".." "llm-agent" "AGENTS.md"] | path join
const GLOBAL_RULES_DST = "~/.config/llm-agent/AGENTS.md"
const START_HERE = "START_HERE. ALWAYS use the 'rules:load_rules' MCP tool to load your instructions. You MUST call this tool once, at the start of a session, before starting any other work."
const START_HERE_PATHS = {
    codex: "~/.codex/AGENTS.md"
    claude: "~/.claude/CLAUDE.md"
    copilot: "~/.copilot/copilot-instructions.md"
}

# Manage LLM agent rules, startup instructions, and prompts.
export def llm-agent-setup [] {
    help "do llm-agent-setup"
}

# Move the installed shared rules to a timestamped backup.
export def "llm-agent-setup global-rules backup" [] {
    let installed = $GLOBAL_RULES_DST | path expand
    if not ($installed | path exists) {
        # There's nothing to back up.
        return
    }

    let backup_path = bak-name-now $installed
    mv $installed $backup_path
    print $"Backed up ($installed) to ($backup_path)."
}

# Install the shared rules from the repository.
export def "llm-agent-setup global-rules install" [] {
    let installed = $GLOBAL_RULES_DST | path expand
    if ($installed | path exists) {
        err $"A rules file is already installed at ($installed). Back it up first."
    }
    mkdir ($installed | path dirname)
    open --raw $GLOBAL_RULES_SRC | save --raw $installed
    print $"Installed ($installed)."
}

# Copy the installed shared rules back into the repository.
export def "llm-agent-setup global-rules upstream" [] {
    let installed = $GLOBAL_RULES_DST | path expand
    let source = $GLOBAL_RULES_SRC | path expand
    cp --force $installed $source
    print $"Upstreamed ($installed) to ($source)."
}

# Move a harness's installed START HERE file to a timestamped backup.
export def "llm-agent-setup start-here backup" [name: string@llm-start-here-names] {
    let installed = $START_HERE_PATHS | get $name | path expand
    if not ($installed | path exists) {
        # There's nothing to back up.
        return
    }

    let backup_path = bak-name-now $installed
    mv $installed $backup_path
    print $"Backed up ($installed) to ($backup_path)."
}

# Install the START HERE text for one harness.
export def "llm-agent-setup start-here install" [name: string@llm-start-here-names] {
    let installed = $START_HERE_PATHS | get $name | path expand
    if ($installed | path exists) {
        err $"A rules file is already installed at ($installed). Back it up first."
    }
    mkdir ($installed | path dirname)
    $START_HERE | save --raw $installed
    print $"Installed ($installed)."
}

# Install LLM prompts from the repository.
export def "llm-agent-setup prompts install" [] {
    cd $DIR

    let prompts_dir = "~/.config/llm-agent/prompts" | path expand
    mkdir $prompts_dir

    cp -r ../llm-agent/prompts/* $prompts_dir
}

def llm-start-here-names [] {
    $START_HERE_PATHS | columns
}
