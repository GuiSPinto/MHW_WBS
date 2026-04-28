# NCC Submission Package

**Built:** 2026-04-26 08:38:18 CEST

## Contents

- `main_text.md` — manuscript main text (auto-injected numbers)
- `cover_letter.md` — cover letter to editor
- `figures/` — Figures 1–5 (PDF + 600 dpi PNG)
- `extended_data/` — methodological reports for each pipeline layer
- `supplementary_tables/` — data tables underlying figures and numbers
- `numbers.json` — machine-readable manifest of every numerical claim
- `audit_trail/` — design spec + 8 implementation plans showing pipeline derivation

## Reproducibility

Full pipeline at: <https://github.com/USERNAME/ncc_pipeline>
Zenodo DOI: [to be minted at submission]

Reproduce all numbers, tables, and figures with one command:

```bash
git clone https://github.com/USERNAME/ncc_pipeline.git
cd ncc_pipeline
R -e 'renv::restore(); targets::tar_make()'
```

R version 4.5.3, package versions pinned in `renv.lock`,
random seed 20260424.
