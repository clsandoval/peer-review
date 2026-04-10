# Peer Review with Codex CLI

You can run the peer review workflow manually using the Codex CLI. This requires more manual orchestration but works without Claude Code.

## Prerequisites

- [Codex CLI](https://github.com/openai/codex) installed and authenticated
- A paper file (PDF, .tex, or .md)

## Step 1: Claim Decomposition

Copy `skills/peer-review/prompts/decomposer.md`, fill in the placeholders (`<PAPER_TITLE>`, `<PAPER_TEXT>`), and run:

```bash
codex --model o3-pro < filled-decomposer-prompt.md > decomposition.md
```

## Step 2: Structural Review (5 roles)

Run all 5 roles in parallel using background processes:

```bash
for role in claim-verifier methodology-auditor novelty-assessor clarity-evaluator significance-assessor; do
  codex --model o3-pro < "filled-reviewer-${role}.md" > "review-${role}.md" &
done
wait
```

You'll need to prepare 5 filled prompt files, one per role. Copy `skills/peer-review/prompts/reviewer.md` and fill in `<ROLE>`, `<SCOPE>`, paper text, claims index, and knowledge file contents.

## Step 3: Consolidation

```bash
codex --model o3-pro < filled-consolidator-prompt.md > consolidation.md
```

## Step 4: Final Report

```bash
codex --model o3-pro < filled-reporter-prompt.md > report.md
```

## Limitations

- No automatic claim merging across decomposers
- No automated discussion rounds (you'd need to manually construct challenges)
- No structured JSON output (unless you add it to the reporter prompt)
- Manual prompt filling required for each step
