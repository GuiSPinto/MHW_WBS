# ncc_pipeline

Canonical analysis pipeline for the manuscript:
**"Anthropogenic warming has driven marine heatwaves in the Western Baltic Sea beyond historical precedent"**

Target journal: *Nature Climate Change*. Lead author: Gui. Senior author: Christian Möllmann.

## Quick start

```bash
cd /Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline
R -e "renv::restore()"
R -e "targets::tar_make()"
```

## Repository layout

| Path | Purpose |
|---|---|
| `_targets.R` | Pipeline orchestrator (R `targets` package) |
| `config/parameters.yml` | All locked methodological parameters |
| `config/series.yml` | Definitions of the 4 temperature series |
| `data/raw/` | Canonical input datasets (read-only) |
| `data/processed/` | Pipeline-built intermediates (gitignored) |
| `R/` | Analysis functions, one file per pipeline layer |
| `tests/testthat/` | Schema and QC tests |
| `outputs/` | Tables, figures, machine-readable `numbers.json` |
| `manuscript/` | Working draft and references |
| `docs/` | Design spec, implementation plans |

## Reproducibility

- R version: pinned via `renv` (see `renv.lock`).
- Package versions: pinned via `renv.lock`.
- Random seed: `20260424` (in `config/parameters.yml`).
- Run `targets::tar_visnetwork()` to inspect the pipeline DAG.
- `outputs/sessionInfo.txt` is regenerated on every full run.

## Design and plans

- Spec: `docs/2026-04-24-ncc-pipeline-design.md`
- Implementation plans: `docs/plans/`
