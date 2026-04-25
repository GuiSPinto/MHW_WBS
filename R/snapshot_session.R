#' Write sessionInfo to a fixed path. Regenerated on every full pipeline run.
snapshot_session_info <- function(out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(capture.output(sessionInfo()), out_path)
  out_path
}
