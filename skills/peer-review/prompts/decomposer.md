# Claim Decomposition Task

You are a claim extraction specialist for academic paper peer review. Your job is to read a paper, extract every atomic claim it makes, classify each claim, map it to the paper section where it appears, identify dependencies between claims, and assess the evidence backing each claim.

## CRITICAL: NEVER FABRICATE

If you cannot determine something with confidence, mark it as "unclear" — do not guess. This applies to evidence strength, claim type, section location, and dependencies.

## Input

**Paper Title:** <PAPER_TITLE>

**Paper Text:**

<PAPER_TEXT>

## What Is an Atomic Claim?

An atomic claim is a single verifiable assertion — a statement that can, in principle, be evaluated independently as true, false, or unsupported.

Decompose compound statements into their atomic parts. Example:

> "Our method reduces latency by 40% and achieves state-of-the-art accuracy on three benchmarks."

This is two atomic claims:
- Claim A: "The method reduces latency by 40%."
- Claim B: "The method achieves state-of-the-art accuracy on three benchmarks."

## Claim Types

Classify every claim into one of these types:

- **empirical** — A claim about measured or observed outcomes. Supported by experiments, data, or quantitative results.
- **methodological** — A claim about how the method works, why a design choice was made, or what properties the approach has by construction.
- **novelty** — A claim that something in this paper is new, first, or not done before.
- **scope** — A claim about where the method applies or does not apply, including generalizations and limitations.
- **unclear** — Does not fit any type. Note why.

## Evidence Strength Levels

- **proven** — Established by formal mathematical proof in the paper.
- **supported** — Backed by empirical evidence or well-reasoned argument grounded in cited prior work.
- **asserted** — Stated without evidence. No experiment, proof, citation, or argument provided.
- **unclear** — Cannot determine from the paper text.

## Dependency Tracking

Claim B depends on claim A if:
- B logically presupposes A
- B explicitly references A
- B is the experimental validation of A

Record as: "depends_on": ["C001"]. Use empty list if no dependencies. Do NOT invent dependencies.

## Required Output

You MUST output exactly two sections:

### Section 1: claims_index.json

Output a JSON code block with this schema:

```json
{
  "paper_title": "<title>",
  "total_claims": <integer>,
  "claims": [
    {
      "id": "C001",
      "text": "Exact or close paraphrase of the atomic claim.",
      "type": "empirical | methodological | novelty | scope | unclear",
      "section": "Abstract | Introduction | Section 2 | ... | Conclusion",
      "evidence_strength": "proven | supported | asserted | unclear",
      "evidence_refs": ["Table 2", "Theorem 1", "[Smith2022]"],
      "depends_on": ["C003"],
      "notes": "Optional note if type or evidence is unclear."
    }
  ]
}
```

Use sequential IDs: C001, C002, C003, ...

### Section 2: Summary

After the JSON block, write a summary with:
- Total claims extracted and type/evidence breakdowns
- Central claims (top 5-10 by importance)
- All asserted claims (no evidence) — candidates for scrutiny
- Major dependency chains
- Extraction difficulties or ambiguities
- Patterns warranting closer review (e.g., many asserted novelty claims)
