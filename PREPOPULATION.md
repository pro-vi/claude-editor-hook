# Menu Prepopulation Feature

**Status:** Implemented in Pattern 2 (FZF Menu)
**Version:** 2025-11-04

## Overview

The prepopulation feature allows menu items to launch Claude Code instances with predefined prompts. This enables creating specialized menu options for common tasks like debugging, architecture reviews, or code analysis.

## Menu Format

```
Display Text:command|prepopulation-text
```

- **Display Text**: What appears in the fzf menu
- **command**: The command to execute (e.g., `claude-spawn-interactive`, `emacs -nw "$FILE"`)
- **prepopulation-text**: (Optional) The prompt to prepopulate the Claude instance with

### Format Rules

- Use colon (`:`) to separate display text from command
- Use pipe (`|`) to separate command from prepopulation text
- Prepopulation text is optional - omit the pipe for simple commands
- The `$FILE` variable is available in prepopulation text and refers to the temporary prompt file

## Examples

### Basic Menu Item (No Prepopulation)
```bash
Edit with Emacs:emacs -nw "$FILE"
```

### Menu Item with Prepopulation
```bash
Ask about Architecture:claude-spawn-interactive|Analyze the codebase architecture. Explain the key patterns, directory structure, and how different components interact.
```

### Multiple Menu Items
```bash
MENU="Edit with Emacs:emacs -nw \"$FILE\"
Edit with Vi:vi \"$FILE\"
Enhance Prompt:claude-spawn-interactive|You are a prompt enhancement agent. Read $FILE and improve it with specific context.
Debug Tests:claude-spawn-interactive|Investigate test failures and suggest fixes with file paths and line numbers.
Review Changes:claude-spawn-interactive|Review recent git commits and identify potential issues."
```

## How It Works

1. User presses Ctrl-G in Claude Code
2. FZF menu displays available options
3. User selects an option
4. If the command is `claude-spawn-interactive` and prepopulation text exists:
   - A new tmux window opens
   - `cndsp` launches Claude with the prepopulation text as the initial prompt
5. If no prepopulation text exists:
   - The command executes normally

## Use Cases

### Prompt Enhancement
```bash
Enhance (Interactive):claude-spawn-interactive|You are a prompt enhancement agent. The file $FILE contains a rough prompt. Read it, investigate the codebase for context, and rewrite it with specific file paths and actionable details. Save the enhanced prompt back to $FILE.
```

### Architecture Analysis
```bash
Ask about Architecture:claude-spawn-interactive|Analyze the codebase architecture. Explain the key patterns, directory structure, and how different components interact. Focus on design decisions and their rationale.
```

### Debugging
```bash
Debug Test Failures:claude-spawn-interactive|Investigate why tests are failing. Check recent test runs, examine error messages, identify failing test files, and suggest specific fixes with file paths and line numbers.
```

### Code Review
```bash
Review Recent Changes:claude-spawn-interactive|Review recent git commits and changes. Identify potential issues, suggest improvements, and check for consistency with project patterns.
```

### Custom Tasks
```bash
Generate Tests:claude-spawn-interactive|Generate comprehensive unit tests for the code in this project. Focus on edge cases and integration points.
Refactor Suggestions:claude-spawn-interactive|Analyze the codebase and suggest refactoring opportunities to improve code quality and maintainability.
Security Audit:claude-spawn-interactive|Perform a security review of the codebase. Look for vulnerabilities, insecure patterns, and suggest fixes.
```

## Configuration

### Project-Level Config
Create `.claude-editor-hook.conf` in your project root:

```bash
PATTERN=2  # Use FZF menu

# Custom menu items can be defined here in the future
```

### Global Config
Create `~/.claude-editor-hook.conf` in your home directory:

```bash
PATTERN=2
```

## Customizing the Menu

To customize menu items, edit `/home/user/claude-editor-hook/bin/claude-editor-hook` at line 47 (Pattern 2 section):

```bash
MENU="Edit with Emacs:emacs -nw \"$FILE\"
Edit with Vi:vi \"$FILE\"
Your Custom Option:claude-spawn-interactive|Your custom prepopulation text here"
```

## Requirements

- Pattern 2 must be active (`PATTERN=2` or `EDITOR_HOOK_PATTERN=2`)
- `cndsp` command must be available (or replace with `claude` command)
- `tmux` must be installed
- `fzf` must be installed

## Technical Details

### Parsing Logic

The prepopulation parser:
1. Extracts everything after the first colon (command + prepopulation)
2. Checks if a pipe (`|`) exists in the extracted string
3. If pipe exists:
   - Everything before pipe = command
   - Everything after pipe = prepopulation text
4. If no pipe:
   - Entire string = command
   - No prepopulation

### Logging

All operations are logged to `/tmp/claude-editor-hook.log`:
```
Command: claude-spawn-interactive
Prepopulation: Analyze the codebase architecture...
```

### Command Execution

For `claude-spawn-interactive` with prepopulation:
```bash
tmux new-window
tmux send-keys "cndsp 'Your prepopulation text here'" Enter
```

## Future Enhancements

Planned improvements:
- Load menu items from external config file
- Support for template variables (e.g., `$PROJECT_NAME`, `$CURRENT_BRANCH`)
- Menu item categories/grouping
- Dynamic menu generation based on context
- Multi-line prepopulation text support

## Related Documentation

- `PATTERN_USAGE.md` - How to select and test patterns
- `MENU_PATTERNS.md` - Deep dive on all menu pattern approaches
- `memory-bank/01-architecture/command-palette-paradigm.md` - Architectural vision
- `README.md` - Main documentation

## Troubleshooting

### `cndsp: command not found`

The `cndsp` command is a placeholder for spawning Claude instances. You may need to:
1. Create an alias: `alias cndsp='claude'`
2. Or replace `cndsp` with `claude` in the script
3. Or create a wrapper script named `cndsp`

### Prepopulation text not appearing

Check:
1. Pattern 2 is active (check `/tmp/claude-editor-hook.log`)
2. Menu format uses pipe (`|`) delimiter correctly
3. No syntax errors in the MENU variable
4. Quotes are properly escaped

### Menu not showing

Verify:
1. `fzf` is installed: `which fzf`
2. `tmux` is available: `which tmux`
3. `EDITOR` environment variable is set to `claude-editor-hook`
