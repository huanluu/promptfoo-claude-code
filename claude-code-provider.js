/**
 * Promptfoo custom provider for Claude Code CLI headless mode
 *
 * Usage in promptfoo.yaml:
 *   providers:
 *     - file://claude-code-provider.js
 *
 * Environment variables:
 *   CLAUDE_CODE_WORKING_DIR - Working directory for Claude Code (default: current dir)
 *   CLAUDE_CODE_MODEL - Model to use (default: sonnet)
 *   CLAUDE_CODE_TIMEOUT - Timeout in ms (default: 120000)
 */

const { spawn } = require('child_process');
const path = require('path');

class ClaudeCodeProvider {
  constructor(options = {}) {
    this.providerId = options.id || 'claude-code';
    this.config = options.config || {};

    // Configuration with defaults
    this.workingDir = this.config.workingDir || process.env.CLAUDE_CODE_WORKING_DIR || process.cwd();
    this.model = this.config.model || process.env.CLAUDE_CODE_MODEL || 'sonnet';
    this.timeout = this.config.timeout || parseInt(process.env.CLAUDE_CODE_TIMEOUT) || 120000;
    this.allowedTools = this.config.allowedTools || '';
    this.skipPermissions = this.config.skipPermissions ?? true;
  }

  id() {
    return this.providerId;
  }

  async callApi(prompt, context) {
    return new Promise((resolve) => {
      const args = [
        '-p', // Print mode (headless)
        '--output-format', 'json',
        '--model', this.model,
        '--no-session-persistence', // Don't persist session
      ];

      // Add working directory
      if (this.workingDir) {
        args.push('--add-dir', this.workingDir);
      }

      // Skip permissions for automated testing
      if (this.skipPermissions) {
        args.push('--dangerously-skip-permissions');
      }

      // Add allowed tools if specified
      if (this.allowedTools) {
        args.push('--allowedTools', this.allowedTools);
      }

      // Add the prompt
      args.push(prompt);

      const startTime = Date.now();

      // Use spawn with stdin closed and terminal detection disabled
      const proc = spawn('claude', args, {
        cwd: this.workingDir,
        stdio: ['ignore', 'pipe', 'pipe'], // stdin=ignore (like DEVNULL)
        env: {
          ...process.env,
          NO_COLOR: '1',      // Disable color output
          TERM: 'dumb',       // Dumb terminal
          CI: '1',            // CI mode - disables interactive features
          FORCE_COLOR: '0',   // Force no color
        },
      });

      let stdout = '';
      let stderr = '';

      proc.stdout.on('data', (data) => {
        stdout += data.toString();
      });

      proc.stderr.on('data', (data) => {
        stderr += data.toString();
      });

      // Set timeout
      const timeoutId = setTimeout(() => {
        proc.kill('SIGTERM');
        resolve({
          error: `Timeout after ${this.timeout}ms`,
          output: stdout || stderr,
          metadata: {
            latencyMs: Date.now() - startTime,
            model: this.model,
            workingDir: this.workingDir,
            timedOut: true,
          },
        });
      }, this.timeout);

      proc.on('close', (code) => {
        clearTimeout(timeoutId);
        const latencyMs = Date.now() - startTime;

        if (code !== 0 && !stdout) {
          resolve({
            error: `Exit code ${code}: ${stderr}`,
            output: stderr,
            metadata: {
              latencyMs,
              model: this.model,
              workingDir: this.workingDir,
              exitCode: code,
            },
          });
          return;
        }

        // Parse JSON output
        let parsed;
        try {
          parsed = JSON.parse(stdout);
        } catch (e) {
          // If not JSON, treat as plain text
          parsed = { result: stdout };
        }

        // Extract the actual response
        const output = parsed.result || parsed.message || parsed.content || stdout;

        resolve({
          output,
          tokenUsage: parsed.usage ? {
            prompt: parsed.usage.input_tokens,
            completion: parsed.usage.output_tokens,
            total: (parsed.usage.input_tokens || 0) + (parsed.usage.output_tokens || 0),
          } : undefined,
          cost: parsed.cost_usd,
          metadata: {
            latencyMs,
            model: this.model,
            workingDir: this.workingDir,
            sessionId: parsed.session_id,
            exitCode: code,
          },
        });
      });

      proc.on('error', (err) => {
        clearTimeout(timeoutId);
        resolve({
          error: err.message,
          output: err.message,
          metadata: {
            latencyMs: Date.now() - startTime,
            model: this.model,
            workingDir: this.workingDir,
          },
        });
      });
    });
  }
}

// Export for promptfoo
module.exports = ClaudeCodeProvider;
