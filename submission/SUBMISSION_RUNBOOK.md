# NCC Submission Runbook

**Owner:** Gui (lead author, from Phase 6 onward).
**Hand-off context:** Christian has built the canonical pipeline through `phase-7-draft-lock`. This runbook covers everything from "draft is ready for lead-author review" to "manuscript is in NCC's submission system".

---

## Step 1 — Take ownership of the draft

```bash
cd /Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline
git pull
git tag --list   # confirm phase-7-draft-lock present
```

Read these in order:
1. `manuscript/draft.md` — the current draft (numbers auto-injected from `outputs/numbers.json`)
2. `outputs/reports/*.md` — methodological reports for each pipeline layer
3. `docs/2026-04-24-ncc-pipeline-design.md` — the design spec (especially §3 on locked methodological choices)
4. `docs/plans/2026-04-25-phase-3-fingerprinting.md` and `phase-4-probabilistic-eva.md` — the two layers where locked numbers diverge from the original `paper_outline.md`. Verify you understand the divergences before sending to coauthors.

## Step 2 — Lead-author revisions

Edit `manuscript/draft_template.md` (NOT `draft.md`). The latter is built from the former with `{{num:KEY}}` placeholders replaced from `outputs/numbers.json`.

After any edit:
```bash
R -e 'targets::tar_make()'
```
Re-renders `manuscript/draft.md` with current numbers.

**Do NOT** retype any number from the JSON manifest. If a value seems wrong, check why the pipeline produced it — never edit the draft to "fix" a number, change the analysis or the template's choice of which number to cite.

## Step 3 — Coauthor review

Share `manuscript/draft.md` (the built artefact) with coauthors. Collect comments. Resolve in `draft_template.md`, re-run, share again.

## Step 4 — External review (gate)

Identify ONE trusted colleague outside the author list. Send `manuscript/draft.md` plus the cover letter. Ask them to flag:
- methodological concerns
- claims that overstate evidence
- presentation issues that hurt clarity for an NCC editor

When they reply, capture their sign-off in:

```bash
cat > submission/audit_trail/external_review_signoff.md <<EOF
# External Review Sign-Off

**Reviewer:** [name]
**Date:** YYYY-MM-DD

## Comments addressed

- [comment 1] — addressed in [section/edit]
- ...

## Sign-off

The reviewer reviewed manuscript/draft.md commit [SHA] and confirmed
no further changes required before submission.
EOF
```

This file is checked by `check_submission_ready()`.

## Step 5 — Push to GitHub + mint Zenodo DOI

(This requires a Christian/Gui account and a GitHub-Zenodo link. The pipeline cannot do this autonomously.)

1. Create a public GitHub repo at `https://github.com/USERNAME/ncc_pipeline`
2. Push: `git remote add origin git@github.com:USERNAME/ncc_pipeline.git && git push -u origin main --tags`
3. In Zenodo, link the GitHub repo and trigger a release on the `phase-7-draft-lock` tag. Zenodo mints a DOI.
4. Update `submission/README.md` and `manuscript/draft_template.md`: replace `[to be minted at submission]` with the actual DOI string. Re-run `tar_make()`.

## Step 6 — Build submission package + verify

```bash
R -e 'source("R/build_submission_package.R"); build_submission_package()'
R -e 'source("R/check_submission_ready.R"); check_submission_ready()'
```

All checks must pass. If any fail, fix the underlying issue (don't bypass the check).

## Step 7 — Submit to NCC

1. Log in to NCC's manuscript system
2. Upload from `submission/`:
   - `main_text.md` (convert to .docx if NCC requires; pandoc one-liner: `pandoc submission/main_text.md -o main_text.docx`)
   - `cover_letter.md` (or .pdf)
   - Each PDF figure as a separate file
   - `supplementary_tables/` zipped as a single archive
3. Paste 4–6 suggested reviewers in the submission system
4. Confirm GitHub URL + Zenodo DOI in the data/code availability section
5. Submit

## Step 8 — Tag the submission

```bash
git tag -a phase-8-submitted -m "Submitted to Nature Climate Change YYYY-MM-DD; NCC tracking ID: [ID]"
git push --tags
```

## Step 9 — Revise & resubmit (when reviews come back)

1. For each reviewer comment, decide: accept, partial accept with rationale, push back with rationale.
2. Pipeline-side changes (analysis revisions): edit relevant `R/*.R`, run `tar_make()`, all numbers auto-update. New phase tag `phase-8-revision-N-pipeline`.
3. Manuscript-side changes: edit `manuscript/draft_template.md`. Re-run, re-build submission package.
4. Use `submission/RESPONSE_TO_REVIEWERS_TEMPLATE.md` to draft response.
5. Submit revision; tag `phase-8-revision-N-submitted`.
