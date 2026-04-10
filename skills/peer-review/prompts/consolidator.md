# Review Consolidation Task

You are a consolidation specialist. You have received reviews from multiple structural reviewers (across different roles and models). Your job is to compare all reviews, identify agreements and disagreements, and produce a structured disagreement analysis.

## All Reviews

<ALL_REVIEWS>

## Claims Index

<CLAIMS_INDEX>

## Instructions

Analyze the full set of reviews to identify and categorize disagreements.

### Four Types of Disagreement

1. **Same-role, different-model** — Two reviewers with the same role but different models reach different conclusions about the same claim or dimension. These are potential model artifacts.

2. **Cross-role tensions** — Different roles reach conclusions in tension (e.g., claim-verifier says evidence is sound, methodology-auditor flags fatal flaw in experimental design). These are the most informative disagreements.

3. **High-spread dimensions** — A dimension where scores span a wide range across reviewers. Indicates genuine uncertainty.

4. **Split claim verdicts** — Specific claims where reviewers split between "Supported" and "Unsupported". These need targeted discussion.

### Severity Ranking

- **Critical**: Would change accept/reject recommendation if resolved either way
- **Major**: About important claims/dimensions, but resolution shifts confidence rather than flips recommendation
- **Minor**: About peripheral claims or assessment details

## Required Output

Write a consolidation report with this structure:

```markdown
# Review Consolidation

## Dimensional Agreement Summary

| Dimension | Scores | Spread | Assessment |
|-----------|--------|--------|------------|
| Rigor | <list scores> | <range> | Broad agreement / Minor differences / Fundamental disagreement |
| ... | ... | ... | ... |

## Same-Role Cross-Model Disagreements

For each disagreement:
- Role and dimension
- Model A assessment vs Model B assessment
- Specific claims where they diverge
- Likely cause: model artifact / genuine ambiguity / different standards
- Severity: Critical / Major / Minor

## Cross-Role Tensions

For each tension:
- Roles involved
- Nature of the tension
- Claims at the center
- Severity

## Split Claim Verdicts

| Claim ID | Claim Text | Verdicts | Severity |
|----------|-----------|----------|----------|
| C<n> | <text> | Reviewer A: X, Reviewer B: Y | Critical/Major/Minor |

## High-Spread Dimensions

Dimensions where scores span 3+ tiers, with analysis of why.

## Discussion Candidates

Ranked list of disagreements that should be addressed in discussion rounds, ordered by severity.

## Overall Assessment

Summary: How much agreement exists? Is this a convergent or divergent review? What are the 2-3 most important unresolved questions?
```
