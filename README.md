# Promptfoo + Claude Code CLI Setup

Evaluate and tune your CLAUDE.md using promptfoo with Claude Code CLI in headless mode.

## Quick Start

```bash
cd ~/promptfoo-claude-code

# Run basic evaluation
promptfoo eval

# View results in browser
promptfoo view
```

## Directory Structure

```
~/promptfoo-claude-code/
├── promptfooconfig.yaml       # Main promptfoo config
├── claude-code-provider.js    # Custom provider for Claude Code CLI
├── run-variant-test.sh        # A/B test different CLAUDE.md variants
├── claude-md-variants/        # CLAUDE.md variants for testing
│   ├── baseline.md
│   ├── detailed.md
│   └── minimal.md
└── output/                    # Test results
```

## Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `CLAUDE_CODE_WORKING_DIR` | Working directory for Claude Code | Current dir |
| `CLAUDE_CODE_MODEL` | Model to use | `sonnet` |
| `CLAUDE_CODE_TIMEOUT` | Timeout in ms | `120000` |

### Provider Config (in YAML)

```yaml
providers:
  - id: file://claude-code-provider.js
    config:
      workingDir: /path/to/your/project
      model: sonnet              # or opus, haiku
      timeout: 180000            # 3 minutes
      skipPermissions: true      # Skip interactive prompts
      allowedTools: "Read,Glob,Grep"  # Limit tools (optional)
```

## Usage

### Basic Evaluation

Run tests against current CLAUDE.md:

```bash
promptfoo eval
```

### A/B Testing CLAUDE.md Variants

1. Create variants in `claude-md-variants/`:
   ```bash
   cp /Volumes/Office/Office2/src/CLAUDE.md claude-md-variants/current.md
   # Edit to create variations
   ```

2. Run comparison:
   ```bash
   ./run-variant-test.sh baseline detailed minimal
   ```

3. View results:
   ```bash
   promptfoo view
   ```

### Custom Test Cases

Edit `promptfooconfig.yaml` to add test cases:

```yaml
tests:
  - vars:
      prompt: "Your test prompt here"
    assert:
      - type: contains
        value: "expected text"
      - type: icontains      # case-insensitive
        value: "other text"
      - type: llm-rubric
        value: "Response should explain the build system clearly"
```

### Assertion Types

| Type | Description |
|------|-------------|
| `contains` | Exact substring match |
| `icontains` | Case-insensitive substring |
| `contains-any` | Any of the values |
| `contains-all` | All of the values |
| `regex` | Regular expression match |
| `llm-rubric` | LLM judges the response |
| `similar` | Semantic similarity |
| `cost` | Check cost is below threshold |
| `latency` | Check latency is below threshold |

## Tips for CLAUDE.md Tuning

1. **Test common tasks**: Add prompts that represent frequent developer queries
2. **Check edge cases**: Test unusual commands or complex scenarios
3. **Measure clarity**: Use `llm-rubric` to evaluate response quality
4. **Compare verbosity**: Test minimal vs detailed instructions
5. **Iterate**: Run tests after each CLAUDE.md change

## Example Test Prompts for Office Codebase

```yaml
prompts:
  - "How do I build Word for iOS device in ship mode?"
  - "What's the branch naming convention?"
  - "How do I add a new feature gate?"
  - "Where are the Apple build configurations?"
  - "How do I run tests for a liblet?"
```

## Troubleshooting

### Tests timing out
Increase timeout in provider config or use `CLAUDE_CODE_TIMEOUT` env var.

### Permission prompts blocking
Ensure `skipPermissions: true` is set, or use `--dangerously-skip-permissions`.

### Model overloaded
Use `--fallback-model haiku` for faster tests, or reduce parallel test count.

## Resources

- [Promptfoo Docs](https://promptfoo.dev/docs/intro)
- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code)
