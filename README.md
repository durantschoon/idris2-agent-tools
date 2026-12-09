# idris2-agent-tools

High-performance Developer & LLM Agent Tooling for Idris 2.

Provides:
- **`ast-grep` Tree-Sitter Support for Idris 2**: Native AST pattern matching, structural search, and linting rules for Idris 2 codebases.
- **Universal Ctags Optlib Rules**: Jump-to-definition tags for Idris 2 modules, data types, interfaces, records, and type signatures.
- **Agent Directives & Rules**: Battle-tested drop-ins for `CLAUDE.md`, `AGENTS.md`, Cursor (`.cursorrules`), and Antigravity (`.agents/rules/`, workflows) enforcing totality (`%default total`), hole auditing, and Chez Scheme stack hygiene.
- **CLI Utility**: `bin/idris2-agent-tools` for zero-friction command-line scanning, running, and tagging.

---

## 1. ast-grep (`sg`) Tree-Sitter Support for Idris 2

`ast-grep` provides fast structural code search for Idris 2.

### Setup & Compilation
```bash
# 1. Clone with the tree-sitter-idris submodule
git clone --recursive https://github.com/durantschoon/idris2-agent-tools.git
cd idris2-agent-tools
# (If already cloned without --recursive: git submodule update --init --recursive)

# 2. Install prerequisites (C compiler, ast-grep, and Universal Ctags)
# macOS:
brew install ast-grep universal-ctags
# Debian/Ubuntu:
# sudo apt-get install -y build-essential universal-ctags && npm install -g @ast-grep/cli

# 3. Build the Tree-sitter dynamic library
make dylib

# 4. Run rule tests
make test-ast
```

> **Version & security notes:**
> - **Tree-sitter ABI 15:** `kayhide/tree-sitter-idris` (v0.1.0) compiles to Tree-sitter ABI 15, requiring an `ast-grep` build linked against Tree-sitter 0.25+ (verified with `ast-grep` 0.42.1 and 0.50+).
> - **`ast-grep` >= 0.50:** `ast-grep` requires explicit opt-in to load native custom-language libraries. Both `Makefile` and `bin/idris2-agent-tools` auto-detect and pass `--custom-languages allow`; if invoking `ast-grep` directly, pass `--custom-languages allow` (or `--custom-languages trust` once per checkout).

### Pre-Configured Rule Catalogue (`rules/`)

| Rule ID | Description | Match Kind / Rule |
| :--- | :--- | :--- |
| `find-data-declarations` | Data type declarations (`data Name ... where` / `data Name = ...`) | `data` |
| `find-constructors` | GADT-style data constructor declarations | `signature` inside `data_body` |
| `find-type-signatures` | Top-level and interface type signatures (`name : Type`) | `signature` outside `data_body` |
| `find-function-definitions` | Function pattern matching equations | `function` |
| `find-module-declarations` | Module declarations (`module Name`) | `module` |
| `find-import-declarations` | Import declarations (`import Name`) | `import` |
| `find-with-declarations` | Dependent pattern matching with-rules | `with` / `exp_with` |
| `find-case-expressions` | `case ... of` and `\case` expressions | `exp_case` / `exp_lambda_case` |
| `find-holes` | Implementation and proof holes (`?hole`) | `hole` (plus `?` + `exp_name`/`wildcard` workaround) |

> **Known grammar limitations (`kayhide/tree-sitter-idris` `5104c80` / v0.1.0):**
> - **Literate `.lidr` files:** Bird-track `.lidr` files are not supported by `kayhide/tree-sitter-idris`, so `sgconfig.yml` only maps `.idr` (`ctags.d/idris2.ctags` still indexes both `.idr` and `.lidr`).
> - **Proof holes (`?name`):** The external scanner currently lexes `?` as `operator` before the `hole` token rule, so `find-holes` matches `operator` (`^\?$`) immediately preceding `exp_name`/`wildcard` (and `bin/idris2-agent-tools run -k hole` delegates to `find-holes`). Standalone infix `?` operators, if defined, could also match.
> - **ADT vs GADT constructors:** `find-constructors` matches GADT-style `signature` constructors inside `data_body`, not Haskell-style `data Color = Red | Green | Blue` constructors.

### CLI Usage
```bash
# Scan a directory against all Idris 2 rules:
./bin/idris2-agent-tools scan src/

# Find all remaining unproven holes in the codebase:
./bin/idris2-agent-tools run -k hole src/

# Find all data declarations:
./bin/idris2-agent-tools run -k data src/
```

---

## 2. Universal Ctags Optlib (`ctags.d/idris2.ctags`)

Universal Ctags does not include built-in support for Idris 2. This optlib provides a language definition for `.idr` and `.lidr` files (requires **Universal Ctags**, not GNU or Exuberant ctags).

### Supported Language Kinds
- `m`: Modules (`module Module.Name`)
- `d`: Data types (`data TypeName ... where`)
- `i`: Interfaces (`interface InterfaceName ... where`)
- `r`: Records (`record RecordName ... where`)
- `t`: Type signatures (`name : Type`)

### Generating Tags
```bash
# Project-level generation:
./bin/idris2-agent-tools tags src/ tags

# Or install globally for Universal Ctags:
make install-ctags
```

---

## 3. LLM Agent Directives (`directives/`)

Drop-in directives for autonomous coding assistants:
- **`directives/claude/CLAUDE.md`**: Tailored for Claude Code agents. Includes test commands, totality enforcement, hole discovery, and Chez Scheme limits.
- **`directives/codex/AGENTS.md`**: Invariants for autonomous agent workers (totality checking, visibility rules, proof rewriting, zero unresolved holes).
- **`directives/antigravity/`**: Antigravity rules (`.agents/rules/idris2.md`) and workflows (`totality.md`, `interactive-editing.md`).
- **`directives/cursor/`**: `.cursorrules` optimized for Idris 2 development.

### Installing Directives to a Target Repository
```bash
# Existing files are skipped by default; pass --force to overwrite:
./bin/idris2-agent-tools install-directives /path/to/my-idris2-repo
```

Add `bin/` to your `PATH` (or symlink `bin/idris2-agent-tools` into `~/.local/bin`) so the `idris2-agent-tools` commands referenced in the installed directives work from any repository.

---

## 4. Verification & Testing

Run all test suites across ast-grep and Universal Ctags:
```bash
make test
```

Expected output:
- `ast-grep`: 9 passed, 0 failed.
- Universal Ctags: all tag assertions passed.

---

## Credits
- Tree-sitter grammar via [`kayhide/tree-sitter-idris`](https://github.com/kayhide/tree-sitter-idris) (pinned at `5104c80` / v0.1.0; MIT License, Copyright (c) 2014 Max Brunsfeld, 2023 Maskhjarna / postsolar, 2024 Hideaki Kawai / kayhide).

## License
BSD-3-Clause. See [`LICENSE`](LICENSE).
