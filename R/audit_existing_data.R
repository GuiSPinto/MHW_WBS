# One-off audit of CSV/data files in the existing 7 analysis folders.
# Output: outputs/tables/data_provenance.csv
# Run manually via `source("R/audit_existing_data.R")`; not part of the targets DAG.

library(tidyverse)
library(here)

base <- "/Users/christianmollmann/Documents/Papers/Gui/final_analyses"
folders <- c(
  "consolidated_TOE",
  "consolidated_attribution",
  "consolidated_changepoint_analysis",
  "consolidated_optimal_fingerprinting_temperature",
  "consolidated_probabilistic_event_attribution",
  "consolidated_record_shattering",
  "mhw_analysis_antigravity"
)

inventory <- map_dfr(folders, function(f) {
  files <- list.files(file.path(base, f), pattern = "\\.(csv|xlsx|data|ascii)$",
                      recursive = TRUE, full.names = TRUE)
  if (length(files) == 0L) return(tibble())
  tibble(
    folder = f,
    file = basename(files),
    relative_path = sub(base, "", files, fixed = TRUE),
    size_kb = round(file.info(files)$size / 1024, 1),
    mtime = file.info(files)$mtime
  )
})

# Add empty annotation columns for manual completion
inventory <- inventory %>%
  mutate(
    canonical_role = NA_character_,
    notes = NA_character_
  )

write_csv(inventory, here("outputs", "tables", "data_provenance.csv"))

# Print duplicate filenames for review
cat("\n--- Duplicate filenames (need authoritative-source decision) ---\n")
inventory %>%
  count(file, sort = TRUE) %>%
  filter(n > 1) %>%
  print(n = Inf)
