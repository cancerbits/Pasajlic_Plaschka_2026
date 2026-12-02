#!/usr/bin/env Rscript
# Run the notebooks of this repository with a single command.
#
#   Rscript run_all.R                      # init notebooks + all figure notebooks
#   Rscript run_all.R --with-additional    # ... plus the additional analyses
#   Rscript run_all.R --only=Figure_1      # only notebooks whose name contains "Figure_1"
#                                          # (their prerequisites are added automatically;
#                                          #  several patterns: --only=Figure_1,Figure_4)
#   Rscript run_all.R --check              # only check that all inputs are in place
#   Rscript run_all.R --list               # show the notebooks that would be run
#
# What is run, in which order and with which prerequisites is defined in
# notebook/manifest.tsv. Every notebook is rendered in its own R process.
#
# Output (in results/, or PROJECT_RESULTS_DIR):
#   reports/<notebook>.html and reports/<notebook>_files/   rendered notebook + figures (png, pdf)
#   logs/<notebook>.log                                    console output of each notebook
#   logs/run_summary.tsv                                   status and run time of each notebook
#   *.rds, *.tsv, ...                                      intermediate objects and tables

args <- commandArgs(trailingOnly = TRUE)
flag <- function(x) any(args == x)
opt  <- function(name) {
  a <- grep(paste0("^--", name, "="), args, value = TRUE)
  if (length(a)) strsplit(sub(paste0("^--", name, "="), "", a[1]), ",")[[1]] else NULL
}
known <- c("--with-additional", "--check", "--list", "--help")
bad <- args[!(args %in% known) & !grepl("^--only=", args)]
if (length(bad) || flag("--help")) {
  cat(readLines(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]), n = 14)[2:13], sep = "\n")
  if (length(bad)) cat("\nUnknown argument(s):", bad, "\n")
  quit(status = as.integer(length(bad) > 0))
}

# work from the repository root, wherever the script is started from
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(script)) setwd(dirname(normalizePath(script)))
source("R/project_paths.R")

nb_dir   <- file.path(PROJECT_ROOT, "notebook")
manifest <- read.delim(file.path(nb_dir, "manifest.tsv"), stringsAsFactors = FALSE,
                       quote = "", comment.char = "", na.strings = character(0))
split_field <- function(x) if (is.na(x) || !nzchar(x)) character(0) else strsplit(x, ";")[[1]]

# --- consistency of manifest and notebook folder -----------------------------
on_disk <- sub("\\.Rmd$", "", list.files(nb_dir, pattern = "\\.Rmd$"))
if (length(miss <- setdiff(manifest$notebook, on_disk)))
  stop("Listed in notebook/manifest.tsv but not found: ", paste(miss, collapse = ", "), call. = FALSE)
if (length(extra <- setdiff(on_disk, manifest$notebook)))
  warning("Not listed in notebook/manifest.tsv (will not be run): ", paste(extra, collapse = ", "), call. = FALSE)

# --- select notebooks --------------------------------------------------------
only <- opt("only")
if (!is.null(only)) {
  sel <- manifest$notebook[Reduce(`|`, lapply(only, function(p) grepl(p, manifest$notebook, fixed = TRUE)))]
  if (!length(sel)) stop("--only did not match any notebook; see `Rscript run_all.R --list --with-additional`", call. = FALSE)
} else {
  stages <- c("init", "figure", if (flag("--with-additional")) "additional")
  sel <- manifest$notebook[manifest$stage %in% stages]
}
repeat {  # add prerequisites
  need <- unique(unlist(lapply(manifest$requires[manifest$notebook %in% sel], split_field)))
  if (!length(add <- setdiff(need, sel))) break
  sel <- union(sel, add)
}
plan <- manifest[manifest$notebook %in% sel, ]  # keeps the order of the manifest

# --- check inputs ------------------------------------------------------------
resolve <- function(x) {
  if (startsWith(x, "data:"))      return(file.path(DATA_DIR,      sub("^data:", "", x)))
  if (startsWith(x, "resources:")) return(file.path(RESOURCES_DIR, sub("^resources:", "", x)))
  NA_character_
}
missing_inputs <- lapply(setNames(plan$inputs, plan$notebook), function(x) {
  p <- vapply(split_field(x), resolve, character(1))
  p <- p[!is.na(p)]
  p[!file.exists(p)]
})
n_missing <- sum(lengths(missing_inputs) > 0)

cat(sprintf("%d notebook(s) selected\n", nrow(plan)))
for (i in seq_len(nrow(plan))) {
  m <- missing_inputs[[plan$notebook[i]]]
  note <- if (grepl("auto-download", plan$inputs[i], fixed = TRUE)) "  [downloads its public data]" else ""
  cat(sprintf("  %-3d %-10s %-50s %s%s\n", i, plan$stage[i], plan$notebook[i],
              if (length(m)) "MISSING INPUT" else "ok", note))
  for (f in m) cat("        missing:", sub(paste0(PROJECT_ROOT, "/"), "", f, fixed = TRUE), "\n")
}
if (flag("--list")) quit(status = 0)
if (flag("--check")) {
  cat(if (n_missing) sprintf("\n%d notebook(s) have missing inputs; see data/README.md and resources/README.md\n", n_missing)
      else "\nAll inputs found.\n")
  quit(status = as.integer(n_missing > 0))
}

# --- run ---------------------------------------------------------------------
reports <- file.path(RESULTS_DIR, "reports"); logs <- file.path(RESULTS_DIR, "logs")
dir.create(reports, recursive = TRUE, showWarnings = FALSE)
dir.create(logs,    recursive = TRUE, showWarnings = FALSE)

render_cmd <- function(nb) {
  expr <- sprintf("rmarkdown::render(%s, output_dir = %s, knit_root_dir = %s, quiet = TRUE)",
                  deparse(file.path(nb_dir, paste0(nb, ".Rmd"))), deparse(reports), deparse(nb_dir))
  c("-e", shQuote(expr))
}

status <- setNames(rep(NA_character_, nrow(plan)), plan$notebook)
minutes <- setNames(rep(NA_real_, nrow(plan)), plan$notebook)
for (i in seq_len(nrow(plan))) {
  nb <- plan$notebook[i]
  bad_req <- Filter(function(r) !identical(status[[r]], "ok"), split_field(plan$requires[i]))
  if (length(missing_inputs[[nb]])) {
    status[[nb]] <- "skipped: missing input"
  } else if (length(bad_req)) {
    status[[nb]] <- paste0("skipped: prerequisite not run successfully (", paste(bad_req, collapse = ", "), ")")
  } else {
    cat(sprintf("[%d/%d] %s ... ", i, nrow(plan), nb)); flush.console()
    t0 <- Sys.time()
    rc <- system2(file.path(R.home("bin"), "Rscript"), render_cmd(nb),
                  stdout = file.path(logs, paste0(nb, ".log")), stderr = file.path(logs, paste0(nb, ".log")))
    minutes[[nb]] <- round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
    status[[nb]] <- if (rc == 0) "ok" else paste0("FAILED (see results/logs/", nb, ".log)")
    cat(status[[nb]], sprintf("(%.1f min)\n", minutes[[nb]]))
  }
  if (grepl("^skipped", status[[nb]])) cat(sprintf("[%d/%d] %s ... %s\n", i, nrow(plan), nb, status[[nb]]))
}

summary <- data.frame(notebook = plan$notebook, stage = plan$stage, status = unname(status), minutes = unname(minutes))
write.table(summary, file.path(logs, "run_summary.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
n_ok <- sum(summary$status == "ok")
cat(sprintf("\n%d of %d notebooks completed. Reports: %s\n", n_ok, nrow(summary), reports))
quit(status = as.integer(n_ok < nrow(summary)))
