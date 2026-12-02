# Project paths ---------------------------------------------------------------
#
# Sourced at the top of every notebook (notebooks are knitted from `notebook/`):
#
#     source("../R/project_paths.R")
#
# It defines where the notebooks read their inputs and write their outputs, so
# that no notebook contains a machine-specific path.
#
#   PROJECT_ROOT   root of this repository
#   DATA_DIR       data/       our own sequencing data (from GEO, see data/README.md)
#   RESOURCES_DIR  resources/  public third-party data sets (see resources/README.md)
#   RESULTS_DIR    results/    everything the notebooks generate (not tracked by git)
#
# Each location can be moved elsewhere (e.g. to a larger disk) with an
# environment variable, set before starting R:
#
#   PROJECT_ROOT, PROJECT_DATA_DIR, PROJECT_RESOURCES_DIR, PROJECT_RESULTS_DIR

.find_project_root <- function(start = getwd()) {
  env <- Sys.getenv("PROJECT_ROOT", unset = "")
  if (nzchar(env)) return(normalizePath(env, mustWork = TRUE))

  d <- normalizePath(start, mustWork = TRUE)
  repeat {
    if (file.exists(file.path(d, "R", "project_paths.R"))) return(d)
    parent <- dirname(d)
    if (identical(parent, d)) {
      stop("Cannot find the project root (looked for R/project_paths.R above '", start, "'). ",
           "Run the notebooks from inside the repository (e.g. with `Rscript run_all.R`) ",
           "or set the environment variable PROJECT_ROOT.", call. = FALSE)
    }
    d <- parent
  }
}

.dir_from_env <- function(var, default) {
  v <- Sys.getenv(var, unset = "")
  if (nzchar(v)) normalizePath(v, mustWork = FALSE) else default
}

PROJECT_ROOT  <- .find_project_root()
DATA_DIR      <- .dir_from_env("PROJECT_DATA_DIR",      file.path(PROJECT_ROOT, "data"))
RESOURCES_DIR <- .dir_from_env("PROJECT_RESOURCES_DIR", file.path(PROJECT_ROOT, "resources"))
RESULTS_DIR   <- .dir_from_env("PROJECT_RESULTS_DIR",   file.path(PROJECT_ROOT, "results"))

dir.create(RESULTS_DIR, recursive = TRUE, showWarnings = FALSE)


# Our own sequencing data (GEO series GSE335796) -----------------------------
#
# The 00_DESeq-*_init notebooks start from the nf-core output tables of our
# experiments. Place the files downloaded from GEO at these locations (see
# data/README.md). If the file names of the GEO deposit differ, adjust them here
# - this is the only place that needs to change.

# nf-core/rnaseq (STAR-Salmon) merged gene counts, as `SummarizedExperiment`
# - BMDM maturation time course and IFN-I stimulation / memory (Fig. 1, 4)
COUNTS_RNA_MATURATION_IFN  <- file.path(DATA_DIR, "RNA-seq_maturation-IFN",
                                        "salmon.merged.gene_counts.rds")
# - BAF inhibitor, poly(I:C) and LPS stimulation (Fig. 3, 5)
COUNTS_RNA_BAFI_LPS_POLYIC <- file.path(DATA_DIR, "RNA-seq_BAFi-LPS-polyIC",
                                        "salmon.merged.gene_counts.rds")

# nf-core/atacseq consensus peak count matrix (MACS2 broad peaks; Fig. 3, Extended Data Fig. 2)
COUNTS_ATAC <- file.path(DATA_DIR, "ATAC-seq", "consensus_peaks.mLb.clN.featureCounts.txt")

# Mouse reference annotation used for nf-core/rnaseq and nf-core/atacseq
# (iGenomes, Mus_musculus / Ensembl / GRCm38; see resources/README.md)
GTF_MM10 <- file.path(RESOURCES_DIR, "iGenomes", "Mus_musculus", "Ensembl", "GRCm38",
                      "Annotation", "Genes", "genes.gtf")


#' Stop with an actionable message if an input file is missing.
#'
#' @param path file that is needed
#' @param how  short hint where it comes from (shown in the error message)
require_input <- function(path, how = "see data/README.md and resources/README.md") {
  if (!file.exists(path)) {
    stop("Input not found: ", path, "\n  -> ", how, call. = FALSE)
  }
  invisible(path)
}
