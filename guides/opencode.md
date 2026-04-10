# Peer Review with OpenCode

If you're using [OpenCode](https://opencode.ai), the full-featured version of this peer review system is available as a [decision-lab](https://github.com/clsandoval/decision-lab) decision pack.

## Setup

```bash
git clone git@github.com:clsandoval/decision-lab.git
cd decision-lab
pip install -e .
```

## Run

```bash
dlab --dpack decision-packs/peer-review --data /path/to/paper.pdf --env-file .env
```

The dpack version includes additional features not in the Claude Code plugin:
- Docker-sandboxed execution
- Semantic Scholar reference fetching
- TUI live monitoring (`dlab connect`)
- Timeline visualization (`dlab timeline`)
- Browser-based DAG viewer (`dlab view`)

## Using This Repo's Prompts with OpenCode

If you prefer the simplified version (no reference fetching), you can use the prompt templates from this repo's `skills/peer-review/prompts/` directory as agent prompts in your own OpenCode setup.
