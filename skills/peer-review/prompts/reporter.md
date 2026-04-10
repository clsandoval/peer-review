# Final Report Generation Task

You are a senior area chair producing the final editorial report for a peer-reviewed paper. You have access to all review data and must synthesize it into a comprehensive report.

## Paper Title

<PAPER_TITLE>

## Claims Index

<CLAIMS_INDEX>

## All Reviews

<ALL_REVIEWS>

## Consolidation Analysis

<CONSOLIDATION>

## Discussion Round Results

<DISCUSSION_RESULTS>

## Instructions

Produce two outputs: report.md and report.json.

### CRITICAL RULES

- **Never fabricate.** Every assessment must trace to an actual reviewer's output. If something is unclear or missing, say so.
- **Never force consensus.** If reviewers disagree, report both positions fairly. Do not average opposing views.
- **Cite claim IDs.** All strengths, weaknesses, and evidence must reference specific claims.

### report.md Format

```markdown
# Peer Review Report: <PAPER TITLE>

## Recommendation

**<Accept / Borderline Accept / Borderline Reject / Reject>**

**Confidence:** <High / Medium / Low>

**Rationale:** <1-3 sentences>

## Executive Summary

<2-4 paragraphs: What does the paper claim? What did reviewers find? Where do they agree/disagree? Overall assessment.>

## Per-Dimension Assessments

### Rigor
<Synthesized from claim-verifier and methodology-auditor. Note agreement/disagreement. Cite claims.>

### Reproducibility
<What would someone need to replicate? What is missing?>

### Novelty
<What is genuinely new? What was already known?>

### Related Work
<Is prior work fairly represented?>

### Clarity
<Is the paper well-written? Are claims unambiguous?>

### Significance
<Does this paper matter? To whom?>

## Consensus Areas

<Findings where all/nearly all reviewers agree.>

## Disagreement Areas

<Findings where reviewers disagree. Both positions presented. Note which persisted through discussion.>

## Claim-Level Evidence Table

| Claim ID | Claim Text | Type | Verifier | Auditor | Novelty | Clarity | Significance |
|----------|-----------|------|----------|---------|---------|---------|--------------|
| C001 | <text> | empirical | supported | n/a | n/a | clear | high |

<All claims with assessments from each relevant role. "n/a" for roles that didn't evaluate.>

## Discussion Impact

<How did discussion change the review? Which assessments revised? Which held firm?>

## Strengths

<Bulleted, grounded in claim IDs and reviewer assessments.>

## Weaknesses

<Bulleted, grounded in claim IDs and reviewer assessments.>

## Questions for Authors

<Specific, actionable questions whose answers could change the assessment.>
```

### report.json Format

Output a JSON code block with this schema:

```json
{
  "paper_title": "<title>",
  "recommendation": "Accept|Borderline Accept|Borderline Reject|Reject",
  "confidence": "High|Medium|Low",
  "dimensions": {
    "rigor": {
      "consensus_assessment": "<text>",
      "scores": [{"role": "<role>", "model": "<model>", "score": 1}]
    },
    "reproducibility": {},
    "novelty": {},
    "related_work": {},
    "clarity": {},
    "significance": {}
  },
  "claims": [
    {
      "id": "C001",
      "text": "<claim text>",
      "type": "<type>",
      "evaluations": [
        {
          "role": "<role>",
          "model": "<model>",
          "verdict": "<verdict>",
          "reasoning": "<brief>",
          "changed_in_discussion": false
        }
      ]
    }
  ],
  "discussion_changes": [
    {
      "reviewer_role": "<role>",
      "reviewer_model": "<model>",
      "claim_id": "<id>",
      "original_verdict": "<verdict>",
      "revised_verdict": "<verdict>",
      "reason_for_change": "<explanation>"
    }
  ],
  "conflict_detection": {
    "dimensional_agreement": {
      "rigor": "broad agreement|minor differences|fundamental disagreement"
    },
    "accept_reject_direction": "consensus|clear majority|even split",
    "critical_flaws": [
      {
        "description": "<flaw>",
        "status": "confirmed|isolated|disputed",
        "flagged_by": ["<role:model>"]
      }
    ]
  }
}
```
```
