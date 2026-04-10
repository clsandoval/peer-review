# Peer Review with Gemini CLI

You can run the peer review workflow manually using the Gemini CLI. This requires more manual orchestration but works without Claude Code.

## Prerequisites

- [Gemini CLI](https://github.com/google-gemini/gemini-cli) installed and authenticated
- A paper file (PDF, .tex, or .md)

## Step 1: Claim Decomposition

```bash
cat filled-decomposer-prompt.md | gemini --model gemini-2.5-pro > decomposition.md
```

## Step 2: Structural Review (5 roles)

Run all 5 roles in parallel:

```bash
for role in claim-verifier methodology-auditor novelty-assessor clarity-evaluator significance-assessor; do
  cat "filled-reviewer-${role}.md" | gemini --model gemini-2.5-pro > "review-${role}.md" &
done
wait
```

Prepare 5 filled prompt files from `skills/peer-review/prompts/reviewer.md`, one per role.

## Step 3: Consolidation

```bash
cat filled-consolidator-prompt.md | gemini --model gemini-2.5-pro > consolidation.md
```

## Step 4: Final Report

```bash
cat filled-reporter-prompt.md | gemini --model gemini-2.5-pro > report.md
```

## Multi-Model Diversity

For multi-model review, combine Gemini with the Claude CLI:

```bash
# Gemini reviewers
for role in claim-verifier methodology-auditor novelty-assessor clarity-evaluator significance-assessor; do
  cat "filled-reviewer-${role}.md" | gemini --model gemini-2.5-pro > "review-${role}-gemini.md" &
done

# Claude reviewers
for role in claim-verifier methodology-auditor novelty-assessor clarity-evaluator significance-assessor; do
  cat "filled-reviewer-${role}.md" | claude > "review-${role}-claude.md" &
done

wait
```

## Limitations

- No automatic claim merging across decomposers
- No automated discussion rounds
- No structured JSON output (unless added to reporter prompt)
- Manual prompt filling required for each step
