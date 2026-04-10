# Peer Review

Simulated academic peer review using parallel structural reviewer agents. A Claude Code plugin that reads your paper, decomposes its claims, fans out 5 reviewer roles across multiple AI models, identifies disagreements, runs discussion rounds, and produces a structured review report.

**Not a replacement for human review** — a pre-submission check: "how would reviewers likely respond to this draft?"

## Install

```bash
git clone git@github.com:clsandoval/peer-review.git
cd peer-review
./install.sh
```

This symlinks the skill into `~/.claude/skills/`. To uninstall: `./uninstall.sh`

## Usage

In Claude Code:

```
/peer-review
```

The skill will ask you for:
1. **Paper path** — PDF, .tex, or .md file
2. **Additional CLIs** — which other model CLIs to run alongside Claude (e.g., `gemini --model gemini-2.5-pro`), or "none" for Claude-only
3. **Max discussion rounds** — how many rounds of targeted reviewer debate (default: 1)

## What It Does

1. **Reads the paper** using Claude's native file reading (no Python dependencies)
2. **Decomposes claims** — extracts every atomic assertion, classifies by type, maps to sections
3. **Structural review** — 5 roles evaluate different dimensions in parallel:
   - `claim-verifier` — Rigor, Reproducibility
   - `methodology-auditor` — Rigor, Reproducibility
   - `novelty-assessor` — Novelty, Related Work
   - `clarity-evaluator` — Clarity
   - `significance-assessor` — Significance
4. **Multi-model diversity** — each role runs on Claude (subagent) + your chosen CLIs, catching model-specific artifacts
5. **Consolidation** — compares all reviews, identifies disagreements by type and severity
6. **Discussion rounds** — targeted challenges for disputed reviewers, independent re-assessment
7. **Final report** — editorial report with recommendation, per-dimension scores, claim-level evidence table

## Output

Reports go to a timestamped directory in your working directory:

```
peer-review-<paper-slug>-<date>-<time>-<hex>/
├── report.md              # Editorial report with recommendation
├── report.json            # Machine-readable structured data
├── claims_index.json      # Extracted atomic claims
├── config.json            # Session configuration
├── decomposition/         # Claim extraction outputs per model
├── reviews/               # Individual reviewer outputs
├── consolidation.md       # Cross-review analysis
└── discussion/            # Discussion round outputs (if any)
```

## Models

Claude runs as a subagent within Claude Code — no extra API cost beyond your CC session. Other models run via their CLI tools:

| CLI | Example | Default Model |
|-----|---------|---------------|
| `gemini` | `gemini --model gemini-2.5-pro` | gemini-2.5-pro |
| `codex` | `codex --model o3-pro` | o3-pro |

You can use any CLI that accepts piped input and writes to stdout.

## Other Platforms

If you're not using Claude Code, see the guides for running the review workflow manually:

- [OpenCode](guides/opencode.md) — points to the full decision-lab dpack
- [Codex CLI](guides/codex.md) — step-by-step manual orchestration
- [Gemini CLI](guides/gemini-cli.md) — step-by-step manual orchestration

## License

MIT
