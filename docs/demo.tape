# Short demo for the README and announcement. Render with:
#   brew install vhs          # pulls ttyd and ffmpeg
#   vhs docs/demo.tape        # writes docs/demo.gif
# Run from the repo root after `make dylib`. Keep it under a minute.

Output docs/demo.gif
Set Shell zsh
Set FontSize 16
Set Width 1100
Set Height 600
Set Theme "Catppuccin Mocha"
Set TypingSpeed 40ms

# Enable comments in interactive zsh so '# ...' lines don't trigger command not found
Hide
Type "setopt interactive_comments && clear" Enter
Show

Type "# 1. Audit unproven proof holes by AST, not regex" Enter
Sleep 1s
Type "cat docs/demo/Proof.idr" Enter
Sleep 2.5s
Type "./bin/idris2-agent-tools run -k hole docs/demo" Enter
Sleep 5s

Type "clear" Enter
Type "# 2. Structural search by AST node kind: every data declaration" Enter
Sleep 1s
Type "./bin/idris2-agent-tools run -k data_declaration docs/demo" Enter
Sleep 5s

Type "clear" Enter
Type "# 3. Universal Ctags for Idris 2, so jump-to-definition works in any editor" Enter
Sleep 1s
Type "./bin/idris2-agent-tools tags docs/demo /tmp/tags && grep -v '^!' /tmp/tags | cut -f1,4" Enter
Sleep 4s

Type "clear" Enter
Type "# 4. The ast-grep rule suite the agents are held to" Enter
Sleep 1s
Type "make test-ast 2>&1 | tail -5" Enter
Sleep 6s
