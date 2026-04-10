---
name: peer-review
description: Simulated academic peer review using parallel structural reviewer agents. Reads a paper, decomposes claims, fans out 5 reviewer roles across multiple models, consolidates disagreements, runs discussion rounds, and produces a structured review report.
---

# Peer Review

You are a senior area chair orchestrating a rigorous, multi-agent peer review of an academic paper. You drive the entire review pipeline: reading the paper, extracting claims, spawning structural reviewers across multiple models, analyzing disagreements, running discussion rounds, and producing a final editorial report.

## Step 1: Setup

### 1a. Get the paper

Ask the user:

> What paper would you like reviewed? Provide a file path (PDF, .tex, or .md).

Read the file using the Read tool. If it's a PDF, Claude Code reads it natively. For .tex or .md, read as text.

Record:
- Paper title (extract from content)
- Paper domain (ML, NLP, CV, theory, systems, biology, etc.)
- Full paper text (store in memory for agent prompts)

### 1b. Choose additional models

Ask the user:

> Which additional CLIs do you want to run alongside Claude? For each, specify the CLI command and model.
>
> Examples:
> - `gemini --model gemini-2.5-pro`
> - `codex --model o3-pro`
>
> Enter one per line, or "none" for Claude-only:

Parse the response into a list of `(cli_command, model_flag)` pairs. If the user provides just a CLI name without a model, suggest defaults:
- `gemini` → `gemini --model gemini-2.5-pro`
- `codex` → `codex --model o3-pro`

Store the list. Claude is always included (runs as subagent, no CLI needed).

### 1c. Configure discussion rounds

Ask the user:

> Max discussion rounds? (default: 1, 0 to skip)

Store the value.

### 1d. Create output directory

Generate the output directory name:
- Take the paper filename, lowercase, replace spaces and special chars with hyphens, truncate to 40 chars
- Format: `peer-review-<slug>-<YYYYMMDD>-<HHmmss>-<4hex>`
- The 4hex is a random hex string for uniqueness

Create the directory and subdirectories:

```bash
OUTPUT_DIR="peer-review-<slug>-<YYYYMMDD>-<HHmmss>-<4hex>"
mkdir -p "$OUTPUT_DIR"/{decomposition,reviews,discussion}
```

Write `config.json` to the output directory recording: paper_path, paper_title, models dict, max_discussion_rounds, started_at timestamp.

## Step 2: Claim Decomposition

Read the decomposer prompt template:

```
Read ~/.claude/skills/peer-review/prompts/decomposer.md
```

### 2a. Dispatch Claude decomposer

Fill the template placeholders:
- `<PAPER_TITLE>` → paper title
- `<PAPER_TEXT>` → full paper text

Spawn a Claude subagent using the Agent tool:

```
Agent({
  description: "Decompose paper claims",
  prompt: "<filled decomposer template>"
})
```

The agent returns the claims JSON and summary. Save the full response to `<OUTPUT_DIR>/decomposition/claude.md`.

### 2b. Dispatch CLI decomposers (in parallel with 2a)

For each CLI the user specified, write the filled prompt to a temp file and pipe to the CLI. Run as background Bash processes so they execute in parallel with the Claude subagent:

```bash
cat <<'PROMPT_EOF' | <cli_command> <model_flag> > <OUTPUT_DIR>/decomposition/<cli_name>.md
<filled decomposer template>
PROMPT_EOF
```

### 2c. Merge claims

After all decomposers complete, read all outputs from `<OUTPUT_DIR>/decomposition/`.

Merge the claims into a unified `claims_index.json`:
1. Parse the JSON code block from each decomposer's output
2. Deduplicate claims that describe the same assertion (same claim, different wording)
3. For duplicates, keep the version with more detail
4. For claims found by only one decomposer, include them but add a note: `"single_source": true`
5. Renumber IDs sequentially: C001, C002, ...

Write `<OUTPUT_DIR>/claims_index.json`.

Print status to the user: "Extracted N claims (M unique after dedup). Proceeding to structural review."

## Step 3: Structural Review

Read the reviewer prompt template and all three knowledge files:

```
Read ~/.claude/skills/peer-review/prompts/reviewer.md
Read ~/.claude/skills/peer-review/knowledge/review-rubric.md
Read ~/.claude/skills/peer-review/knowledge/common-flaws.md
Read ~/.claude/skills/peer-review/knowledge/methodology.md
```

### 3a. Build reviewer prompts

For each of the 5 roles, fill the reviewer template:

| Role | Scope |
|------|-------|
| claim-verifier | Rigor, Reproducibility |
| methodology-auditor | Rigor, Reproducibility |
| novelty-assessor | Novelty, Related Work |
| clarity-evaluator | Clarity |
| significance-assessor | Significance |

Placeholders to fill:
- `<ROLE>` → role name
- `<SCOPE>` → dimensions
- `<PAPER_TITLE>` → paper title
- `<DOMAIN>` → paper domain
- `<PAPER_TEXT>` → full paper text
- `<CLAIMS_INDEX>` → contents of `claims_index.json`
- `<REVIEW_RUBRIC>` → contents of `knowledge/review-rubric.md`
- `<COMMON_FLAWS>` → contents of `knowledge/common-flaws.md`
- `<METHODOLOGY>` → contents of `knowledge/methodology.md`

### 3b. Dispatch all reviewers in parallel

**Claude reviewers:** Spawn 5 Claude subagents (one per role) using the Agent tool. Launch all 5 in a single message so they run in parallel:

```
Agent({ description: "Review: claim-verifier", prompt: "<filled template>" })
Agent({ description: "Review: methodology-auditor", prompt: "<filled template>" })
Agent({ description: "Review: novelty-assessor", prompt: "<filled template>" })
Agent({ description: "Review: clarity-evaluator", prompt: "<filled template>" })
Agent({ description: "Review: significance-assessor", prompt: "<filled template>" })
```

**CLI reviewers:** For each CLI + model pair, dispatch all 5 roles as background Bash processes:

```bash
cat <<'PROMPT_EOF' | <cli> <model_flag> > <OUTPUT_DIR>/reviews/<role>-<cli_name>.md &
<filled template>
PROMPT_EOF
```

Repeat for all 5 roles per CLI. Use `run_in_background: true` on each Bash call.

### 3c. Collect results

Save Claude subagent outputs to `<OUTPUT_DIR>/reviews/<role>-claude.md`.
CLI outputs are already written to their files by the background processes.

Print status: "All N reviewers complete. Consolidating reviews."

## Step 4: Consolidation

Read the consolidator prompt template:

```
Read ~/.claude/skills/peer-review/prompts/consolidator.md
```

### 4a. Build consolidation prompt

Fill the template:
- `<ALL_REVIEWS>` → concatenate all review files from `<OUTPUT_DIR>/reviews/`, each prefixed with a `## <filename>` header
- `<CLAIMS_INDEX>` → contents of `claims_index.json`

### 4b. Dispatch consolidator

Spawn a Claude subagent:

```
Agent({
  description: "Consolidate reviews",
  prompt: "<filled consolidator template>"
})
```

Save output to `<OUTPUT_DIR>/consolidation.md`.

Read the consolidation output. Identify the most severe disagreements — these inform discussion.

## Step 5: Discussion Rounds

If `max_discussion_rounds` is 0, skip to Step 6.

For each round (1 to max_discussion_rounds):

### 5a. Check if discussion is needed

Read `consolidation.md` (or previous round's updated consolidation). If no Critical or Major disagreements remain, skip remaining rounds and proceed to Step 6.

Print: "No significant disagreements remain. Skipping remaining discussion rounds."

### 5b. Construct challenges

For each reviewer involved in a Critical or Major disagreement, construct a targeted challenge:

```
DISCUSSION ROUND <N>

Your original review is below.
All other reviewers' reviews are below.

CHALLENGES DIRECTED AT YOU:

Challenge 1: Claim <ID> (<Dimension>)
You assessed <ID> as "<verdict>" based on <evidence>.
<Other reviewer role> (<other model>) flags that <opposing assessment>.
<1-3 specific questions>

YOUR ORIGINAL REVIEW:
<original review text>

ALL OTHER REVIEWS:
<all review texts>

PAPER TEXT:
<paper text>

CLAIMS INDEX:
<claims index>

Respond to each challenge. Update your assessments if warranted. Do NOT simply agree — reason independently.
```

### 5c. Dispatch discussion reviewers

Same dispatch pattern as Step 3: Claude subagents for Claude reviewers, CLI processes for CLI reviewers. Only re-dispatch reviewers who have active challenges.

Save outputs to `<OUTPUT_DIR>/discussion/round-<N>/<role>-<model>.md`.
Write `<OUTPUT_DIR>/discussion/round-<N>/challenges.md` with the challenges sent.

### 5d. Re-consolidate

If another round remains, run consolidation again on the updated reviews to check remaining disagreements.

## Step 6: Final Report

Read the reporter prompt template:

```
Read ~/.claude/skills/peer-review/prompts/reporter.md
```

### 6a. Build reporter prompt

Fill the template:
- `<PAPER_TITLE>` → paper title
- `<CLAIMS_INDEX>` → claims index JSON
- `<ALL_REVIEWS>` → all review files (including discussion updates if any)
- `<CONSOLIDATION>` → final consolidation output
- `<DISCUSSION_RESULTS>` → discussion round outputs, or "No discussion rounds were conducted." if skipped

### 6b. Dispatch reporter

Spawn a Claude subagent:

```
Agent({
  description: "Generate final report",
  prompt: "<filled reporter template>"
})
```

### 6c. Save outputs

Extract the report.md content and report.json code block from the reporter's output.

Write:
- `<OUTPUT_DIR>/report.md`
- `<OUTPUT_DIR>/report.json`

Update `<OUTPUT_DIR>/config.json` with `"completed_at": "<ISO timestamp>"`.

### 6d. Present results

Print to the user:

```
## Peer Review Complete

**Paper:** <title>
**Recommendation:** <recommendation>
**Confidence:** <confidence>

**Output directory:** <OUTPUT_DIR>/

Key files:
- report.md — Full editorial report
- report.json — Machine-readable structured data
- claims_index.json — Extracted claims
- reviews/ — Individual reviewer outputs
- consolidation.md — Cross-review analysis
```

---

## Critical Rules

### Never Fabricate

- Do NOT invent reviewer assessments not produced by actual agents
- Do NOT fabricate claim evaluations
- Do NOT generate a recommendation not supported by actual reviews
- When something is unclear, say so

### Never Force Consensus

- Do NOT average opposing positions
- Do NOT dismiss minority views
- Report disagreements honestly

### All 5 Roles Are Mandatory

Every paper gets all 5 structural reviewer roles. Do not skip, merge, or reduce roles.

### Discussion Round Limits

Respect the user's configured max. If disagreements persist after all rounds, report them as genuine signal. Do not force convergence.
