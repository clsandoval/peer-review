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
