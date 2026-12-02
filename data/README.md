# data

This folder holds **our own sequencing data** (RNA-seq and ATAC-seq of long-term bone marrow-derived macrophage cultures), which the `00_DESeq-*_init` notebooks turn into DESeq2 objects. The files themselves are not stored in the repository.

## Where to get the data

All data used in the manuscript, our own and public, with links.

### Data generated in this study

RNA-seq and ATAC-seq data generated in this study have been deposited at the Gene Expression Omnibus (GEO) under the accession number
[**GSE335796**](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE335796).

The series will be released publicly upon publication of the article. Until then, access is restricted to editors and reviewers via the private link provided with the manuscript.

### Publicly available data (re-analysed)

Publicly available and annotated single-cell RNA-seq data were downloaded as rds objects:

- **Tabula Muris Senis**: [cellxgene](https://datasets.cellxgene.cziscience.com/2a37a272-6f79-436b-ae11-c1b0b1f293dd.rds)
- **Immune cell dataset of the Human Cell Atlas**: [Zenodo record 10197112](https://zenodo.org/records/10197112)
- **iPSC-derived hematopoiesis dataset**: GEO [GSE277485](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE277485)

Bulk RNA-seq data:

- **Sorted tissue-resident macrophages (Lavin et al.)**: GEO [GSE63340](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE63340)
- **Sorted tissue-resident macrophages and their precursors (Mass et al.)**: [medical epigenomics platform](https://medical-epigenomics.org/papers/mass2016/data/macrophages_bulk_csv.zip)
- **Resident and recruited lung macrophages after intratracheal LPS**: GEO [GSE225406](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE225406) (Han et al.) and [GSE94749](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE94749) (Mould et al.)

Microarray data of Kupffer cell development (Bonnardel et al.): GEO [GSE135788](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE135788).

The public files go into `resources/`, not into this folder; the exact file names and which notebook uses which file are listed in [`resources/README.md`](../resources/README.md).

### Software environment

All data analyses were performed within a containerized environment using Podman. Instructions for setting up the environment and the notebooks to reproduce the figures are in the main [README](../README.md).

## Expected files

The notebooks read the output tables of the nf-core pipelines (`nf-core/rnaseq` with STAR-Salmon; `nf-core/atacseq`, MACS2 broad peaks) at the following locations:

| File to place in `data/` | Used by | Content |
|---|---|---|
| `RNA-seq_maturation-IFN/salmon.merged.gene_counts.rds` | `00_DESeq-RNA-maturation_init`, `00_DESeq-RNA-IFN_init` | merged gene counts (`SummarizedExperiment`) of the BMDM maturation time course and the IFN-I stimulation / memory experiment (Fig. 1, 4) |
| `RNA-seq_BAFi-LPS-polyIC/salmon.merged.gene_counts.rds` | `00_DESeq-RNA-BAF_init`, `00_DESeq-RNA-polyIC-LPS_init` | merged gene counts of the BAF-inhibitor and the poly(I:C) / LPS experiments (Fig. 3, 5) |
| `ATAC-seq/consensus_peaks.mLb.clN.featureCounts.txt` | `00_DESeq-ATAC-maturation_init` | consensus peak count matrix (Fig. 3, Extended Data Fig. 2) |

These locations are defined in [`R/project_paths.R`](../R/project_paths.R). If the file names or formats of the GEO deposit differ, rename the downloaded files accordingly or adjust the three paths there; no notebook needs to be changed.

The `ATAC-seq` notebook additionally needs the mouse reference annotation, see [`resources/README.md`](../resources/README.md).

## Mounting `data/` into the container

The files `salmon.merged.gene_counts.rds` (and the ATAC-seq count table) must be saved in `data/` with the layout above. When running in Docker or Podman, `data/` has to be mounted into the container, either as part of the repository mount (`-v "$PWD":/project`, which contains `data/`) or explicitly with `-v /path/to/data:/project/data` (podman: add `:Z`). See step 3 of the main [README](../README.md).

## Using another location

To keep the data elsewhere (e.g. on a larger disk), set the environment variable `PROJECT_DATA_DIR` before starting R (or pass it to the container with `-e PROJECT_DATA_DIR=...`).

Check what is in place with `Rscript run_all.R --check`.
