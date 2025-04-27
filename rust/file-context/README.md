# file-context

Filter and bundle local files into useful context for LLM inference.


## Overview

Context is king in AI-based workflows like AI chat, AI pair programming, AI code review, agentic research, etc. Files
are the bread and butter of context. This tool is designed to help you filter and group larger subsets of local files
into a smaller bundle so that it is ready to feed to an LLM. The size savings translates to cost savings and helps you
stay within the context window limits of an LLM.

In practice, we as developers are often taking the contents of a Git repository and feeding it to an LLM. Many tools
exist to help do this kind of work, like [`gitingest`][gitingest] and [`files-to-prompt`][files-to-prompt]. I've developed [my own
solution][my-software-nu] using [`fd`][fd] and Nushell. The `file-context` Rust library is an attempt to formalize
concepts and provide an ergonomic implementation that will suit my "bundle up a Git repo"-style needs. The tool also
works for any files on the file system, but the Git repo use case is the primary one.

In particular, I don't care for a CLI-only interface because that's unstructured and doesn't accommodate integrations
with the [Model Context Protocol][mcp] or with structured shell environments like Nushell. I'm implementing `file-sets`
with JSON input and output.


## Pruning & Selecting

Let's ground ourselves in the problem space. For me, the process of building context from local files often goes "start
with everything and whittle it down to a core". This is a **pruning then selecting** lifecycle. We prune out swaths of
noisy files, often full directories at a time, until a small set of relevant files are revealed. We then select those
specific files and bring them into the context window to steer the LLM inference.

For example, when I'm learning open source tech that's new to me, like [Apache Iceberg][iceberg], I'll clone the GitHub
repository and start browsing. I don't immediately know where to find the core APIs, the core user docs, or the core
example code (often in test cases). By contrast, I can quickly spot files and directories that I know aren't relevant
for my learning objective: `gradlew`, various dot files, various CI files, etc. I'll exclude these files from my search.
Then, I'll notice entire directories I know I don't care about in the moment. With Iceberg, these things are plentiful:
modules like `dell`, `delta-lake`, `azure`, etc. I'll exclude these from my search.

**Self reflection**: I'm realizing this is so close to what `.gitignore` already provides. Is there already a compressed
workflow that I'm on the verge of discovering? Would a new context dive start by creating a work tree (?) of a local
clone, then get into a loop of "add new rule to the `.gitignore` then compute token count"? 

## File Sets

The `file-context` tool encodes  

With the `file-context` tool, I can express my pruning rules in a  

Consider the example where I'm developing an app that integrates with
Kafka. I have Kafka experience, but this time I'm trying to use Kafka Connect and I've never used it before. I want to
learn the Kafka Connect API and other concepts. AI chat is perfect for that. I'm going to go on a workflow of pruning
down the [Apache Kafka codebase][kafka] into some set of files (docs, tests, and source code) that 

and I'll usually start iterating on a file set with a "take everything and continuously exclude uninteresting things"
strategy. Take Apache Kafka, for example. I'll define a file set that points to my local clone of Kafka. Kafka is huge,
so I don't know exactly what I want at first, but I know I need to pare it down because it's way too huge for an LLM
context window (millions of tokens). So, I'll start excluding files like `gradlew`, test files, etc. The file set
definition might look like this:

```json5
{
   "root": "~/repos/opensource/kafka",
   "exclude": [
      "gradlew",
      "*test*", 
   ]
}
```

When no `include` patterns exist, there is an implicit "include everything" rule. Eventually, I'll have clarified my
view of the Kafka codebase down to the subprojects and files that I know I care about. Maybe it's the `core` and
`connect` subprojects. I still care about the exclude patterns, but now I'll add some include patterns:

```json5
{
   "root": "~/repos/opensource/kafka",
   "include": [
      "core",
      "connect"
   ],
   "exclude": [
      "gradlew",
      "*test*", 
   ]
}
```

undling file sets based on include/exclude rules or exact lists. This is primarily designed to help prepare context, such as code from a local Git repository, for use with Large Language Models (LLMs).

When working with large codebases or documentation sets, it's often necessary to select a specific subset of files relevant to a task, especially when interacting with LLMs that have limited context windows. This tool provides a way to define these subsets using simple JSON configuration files and then bundle the content of the selected files into a single formatted string.

It supports two main ways to define a file set:

1.  **Pattern-based (`PatternFileSet`):** Uses glob patterns to include and exclude files relative to a root directory. This is useful for broadly selecting files (e.g., all `.rs` files in `src/`) while excluding others (e.g., files in `target/` or test files).
2.  **Exact-list-based (`ExactFileSet`):** Uses an explicit list of file paths relative to a root directory. This is useful when you know precisely which files you need.

The tool can then take the list of selected files (derived from either configuration type) and bundle their content, prepending metadata like the file path and line count, similar to the `cat-with-frontmatter` Nushell function found elsewhere in the `my-software` repository.

This project aims to formalize and provide a more robust implementation of concepts previously scripted in Nushell (`bundle`, `new-subject`, `file-set`, `cat-with-frontmatter`).


## Configuration Formats

### PatternFileSet (`*.file-set.json`)

This format uses glob patterns for inclusion and exclusion.

```json5
// Example: my-project.file-set.json
{
  // Required: Absolute path to the root directory to scan.
  "root": "/Users/dave/repos/opensource/my-project",

  // Optional: Glob patterns for files to include.
  // If omitted or empty, defaults to including everything ("**/*").
  // Paths are relative to the 'root'.
  "include": [
    "src/**/*.rs", // Include all Rust files in src and subdirectories
    "docs/*.md"    // Include Markdown files directly under docs
  ],

  // Optional: Glob patterns for files to exclude.
  // Exclusions apply *after* inclusions.
  // Paths are relative to the 'root'.
  "exclude": [
    "src/tests/**", // Exclude test files
    "target/**",    // Exclude build artifacts
    ".*",           // Exclude hidden files/dirs at the root
    "**/*.log"      // Exclude log files anywhere
  ]
}
```

### ExactFileSet (`*.file-set.json`)

This format uses an explicit list of files. While it uses the same `.file-set.json` extension convention for now, the presence of the `"files"` key distinguishes it.

```json5
// Example: specific-files.file-set.json
{
  // Required: Absolute path to the root directory.
  "root": "/Users/dave/repos/opensource/my-project",

  // Required: A list of exact file paths relative to the 'root'.
  "files": [
    "src/main.rs",
    "src/utils/parsing.rs",
    "README.md",
    "docs/concepts.md"
  ]
}
```
*Note: The tool currently relies on the structure (presence of `"files"` vs `"include"/"exclude"`) to differentiate between the formats when parsing. A more explicit type field might be added later.*


## Instructions

Follow these instructions to build, test, and potentially use the `file-sets` library:

1.  **Prerequisites:**
    *   Install Rust: [Rust Installation][rust-install]
2.  **Build the library:**
    *   Navigate to the `rust/file-sets` directory.
    *   ```bash
      cargo build
      ```
3.  **Run tests:**
    *   ```bash
      cargo test
      ```
4.  **(Optional) Using the library:**
    *   You can add `file-sets` as a dependency in another Rust project's `Cargo.toml`:
        ```toml
        [dependencies]
        file-sets = { path = "../file-sets" } # Adjust path as needed
        ```
    *   Then use the functions like `parse_pattern_file_set`, `find_files_pattern`, `bundle_files`, `format_bundle`, etc., in your code.


## Miscellaneous

Unorganized but still important notes.

This looks pretty neat: <https://github.com/mufeedvh/code2prompt>.

By designing my own tool, `file-context`, I need to hit a unique value proposition. I can't develop as many total
features as some of the other projects, so I have to win by making something that wins on low-maintenance and "best fit"
to my own needs. I have to focus on true [simplicity](https://www.youtube.com/watch?v=SxdOUGdseq4). This experiment may
fail and that's ok, I'll just upgrade to open source tooling.

One adjacent positive I want to get from this work is seeing how effective a smart LLM can be at one-shotting a working
Rust implementation from a well-described README plus tests. Importantly, this is a single-thread synchronous workload.
Should be a good fit.


## Wish List

General clean-ups, TODOs, and things I wish to implement for this project:

*   [ ] **CLI Tool:** Create a simple command-line interface (`src/main.rs`) to expose functionality (e.g., `file-sets bundle <config_path>`).
*   [ ] **Configuration Validation:** Add more robust validation for glob patterns and file paths during parsing.
*   [ ] **Error Handling:** Improve error messages and potentially provide more context.
*   [ ] **Async Support:** Explore using asynchronous operations for file I/O, especially for bundling large numbers of files.
*   [ ] **Format Differentiation:** Add an explicit `"type"` field (e.g., `"pattern"` or `"exact"`) to the JSON configurations to make parsing less ambiguous.
*   [ ] **Token Counting:** Integrate token counting (perhaps optionally via a feature flag and external crate like `tiktoken-rs`) into the bundling metadata.
*   [ ] **Directory Support:** Consider how/if to represent included directories in the `ExactFileSet` or bundle output.
*   [ ] **Performance:** Profile and optimize file walking and reading for large directories.
*   [ ] **Nushell Integration:** Explore creating custom Nushell commands that wrap the Rust CLI (once built) for a smoother workflow.


## Reference

* [gitingest][gitingest]: Same type of tool. Great tool and I use it on mobile sometimes. Has a CLI.
* [files-to-prompt][files-to-prompt]: Same type of tool. CLI based. Very well focused.
* [fd][fd]: Amazing CLI tool for finding files. I use it all the time. This is what I've been using to script out my own
  'files-to-prompt' style of workflow in Nushell (my [code][my-software-nu]).
* [`ignore` crate][ignore-crate]: This is what's used by `fd` for `.gitignore`. This is an important feature to retain in a "files-to-prompt" style
  tool.

[gitingest]: https://github.com/cyclotruc/gitingest
[files-to-prompt]: https://github.com/simonw/files-to-prompt
[fd]: https://github.com/sharkdp/fd
[my-software-nu]: https://github.com/dgroomes/my-software/blob/91af07b6729bd923a37f2c37b0e2e29ff4a884c5/nushell/scripts/lib.nu#L447
[ignore-crate]: https://github.com/BurntSushi/ripgrep/tree/master/crates/ignore
[rust-install]: https://www.rust-lang.org/tools/install
[mcp]: https://github.com/modelcontextprotocol
[kafka]: https://github.com/apache/kafka
[iceberg]: https://github.com/apache/iceberg#
