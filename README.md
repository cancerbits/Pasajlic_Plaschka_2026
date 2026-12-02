# A conserved maturation program establishes macrophage immune competence independently of tissue specialization

Code repository for the RNA-seq and ATAC-seq analyses of

<p align="justify">
 
 **Pasajlic D\*, Plaschka M\*, Assen FP, Kusienicka A, Shaw LE, Traxler P, Mann U, Petrovic M, Bogdanovic J, Weninger W, Decker T, Halbritter F#, Farlik M#.**
_A conserved maturation program establishes macrophage immune competence independently of tissue specialization._
[bioRxiv](https://www.biorxiv.org/content/10.64898/2026.07.01.735834v1.full.pdf) · peer-reviewed version: _link to be added upon publication_

(\* equal contribution, # joint supervision)

Analysis by Maud Plaschka and Florian Halbritter, St. Anna Children's Cancer Research Institute (CCRI), Vienna, Austria.

## About the project

<div align="justify">
 
Macrophage identity is widely viewed as a product of ontogeny and tissue-specific imprinting. Here, we identify a conserved, chromatin-driven maturation checkpoint that operates independently of initial lineage commitment and broadly across tissue contexts. Using long-term bone marrow-derived macrophage (BMDM) cultures, we uncover a late-stage transition characterized by coordinated transcriptional and epigenomic remodeling. Integration with in vivo developmental, tissue-resident, and monocyte-repopulation datasets demonstrates that this program is conserved across ontogenies, tissues, species, and experimental systems, revealing a previously unrecognized stage of macrophage maturation. Functionally, late maturation preserves core macrophage activities while promoting lysosomal expansion and fundamentally rewiring innate immune responsiveness. Mature macrophages display enhanced stimulus-specific responses to interferons and microbial danger signals, coupled to increased metabolic and inflammatory competence while restricting interferon-induced transcriptional memory. Together, our findings identify late macrophage maturation as a conserved regulatory checkpoint that reprograms the logic of innate immune responsiveness through chromatin remodeling shaping innate immune function.


## Repository content

| Folder / file | Content |
|---|---|
| [`notebook/`](notebook/) | R Markdown notebooks: one per figure (`Figure_<panels>_<comment>.Rmd`), plus the `00_DESeq-*_init` notebooks that prepare the data. [`notebook/README.md`](notebook/README.md) maps every figure panel to its notebook. |
| [`run_all.R`](run_all.R) | Runs all notebooks with one command (see below). |
| [`R/project_paths.R`](R/project_paths.R) | Where the notebooks look for data and write results. |
| [`data/`](data/) | Our own sequencing data (GEO GSE335796). Not part of the repository, see [`data/README.md`](data/README.md). |
| [`resources/`](resources/) | Public third-party data sets and references. Not part of the repository, see [`resources/README.md`](resources/README.md). |
| [`Dockerfile`](Dockerfile), [`renv.lock`](renv.lock) | Software environment (container image, R package versions). |
| `results/` | Created by the notebooks: rendered reports, figures, tables, logs. |

## Data

**Our data.** RNA-seq and ATAC-seq data generated in this study are deposited at the Gene Expression Omnibus (GEO) under accession
[**GSE335796**](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE335796).
The series will be made publicly available upon publication of the article; until then it is accessible to editors and reviewers through the private access link provided with the manuscript.
Once public, download the processed count tables from GEO and place them in `data/` as described in [`data/README.md`](data/README.md).

**Public data.** Some figures re-analyse published data sets (Tabula Muris Senis, Human Cell Atlas, Lavin et al., Mass et al., Han et al., Mould et al., among others). Where and how to obtain them is listed in [`resources/README.md`](resources/README.md); several notebooks download their data automatically.

Please open an [issue](https://github.com/cancerbits/Pasajlic_Plaschka_2026/issues/new) if you have difficulties obtaining the data or reproducing an analysis.

## Reproduce the figures

### 1. Get the code

```bash
git clone https://github.com/cancerbits/Pasajlic_Plaschka_2026.git
cd Pasajlic_Plaschka_2026
```

We recommend cloning the repository (instead of downloading a zip file) and running everything from the repository folder.

### 2. Set up the environment

All analyses were run in a container based on the `bioconductor/bioconductor_docker:3.19` image (R 4.4.1) with the R packages pinned in [`renv.lock`](renv.lock).

```bash
docker build . -t macrophage-maturation --platform linux/amd64
# with podman:  podman buildx build . -t macrophage-maturation --platform linux/amd64
```

_Without a container:_ install R 4.4.1 and Bioconductor 3.19, then restore the packages from the lock file with
`Rscript -e 'install.packages("renv"); renv::restore()'`.

### 3. Add the data and mount it into the container

**Our data (GEO GSE335796).** The count tables `salmon.merged.gene_counts.rds` (nf-core/rnaseq, STAR-Salmon) and the ATAC-seq consensus peak count table will be available from GEO [GSE335796](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE335796) upon publication. Save them in the `data/` folder of the repository with this layout (details in [`data/README.md`](data/README.md)):

```
data/
├── RNA-seq_maturation-IFN/salmon.merged.gene_counts.rds
├── RNA-seq_BAFi-LPS-polyIC/salmon.merged.gene_counts.rds
└── ATAC-seq/consensus_peaks.mLb.clN.featureCounts.txt
```

**Public data sets.** Place the downloaded public files in `resources/` ([`resources/README.md`](resources/README.md)); some are downloaded automatically.

**`data/` must be mounted into the container.** The data are not part of the image. The commands below mount the whole repository folder (including `data/`, `resources/` and `results/`) at `/project` with `-v "$PWD":/project`. If you keep the data elsewhere, mount that folder explicitly onto `/project/data`, e.g. `-v /path/to/data:/project/data`. Check that everything is in place:

```bash
# Docker
docker run --rm -v "$PWD":/project -w /project macrophage-maturation Rscript run_all.R --check

# Podman (same command; :Z relabels the mount for SELinux, e.g. on Fedora/RHEL)
podman run --rm -v "$PWD":/project:Z -w /project localhost/macrophage-maturation Rscript run_all.R --check
```

### 4. Run all notebooks with one command

```bash
# Docker
docker run --rm -v "$PWD":/project -w /project macrophage-maturation Rscript run_all.R

# Podman
podman run --rm -v "$PWD":/project:Z -w /project localhost/macrophage-maturation Rscript run_all.R

# Without a container
Rscript run_all.R
```

`data/` has to be mounted as described in step 3 (it is, when you mount the whole repository folder as above), otherwise the notebooks are skipped because of missing inputs.

This renders the `00_DESeq-*_init` notebooks first and then all figure notebooks, each in its own R process, in the order and with the prerequisites defined in [`notebook/manifest.tsv`](notebook/manifest.tsv). Everything is written to `results/`:

| Output | Content |
|---|---|
| `results/reports/<notebook>.html` | rendered notebook with all plots |
| `results/reports/<notebook>_files/` | the figures as `png` and `pdf` |
| `results/logs/<notebook>.log` | console output of each notebook |
| `results/logs/run_summary.tsv` | status and run time of each notebook |

A notebook whose input files or prerequisite notebooks are missing is skipped (and reported), the others still run; the exit status is non-zero if anything failed.

Useful options:

```bash
Rscript run_all.R --only=Figure_4        # one notebook (prerequisites are added automatically)
Rscript run_all.R --only=Figure_1,Figure_2   # several
Rscript run_all.R --with-additional      # also run the additional analyses that are not part of the figures
Rscript run_all.R --list                 # show what would be run
```

To work on a single notebook interactively (e.g. in RStudio), open it from `notebook/`, make sure the `00_DESeq-*_init` notebooks it depends on have been run, and knit it.

> The single-cell atlases are large; run the notebooks on a machine with ample memory.

## License

The code in this repository is released under the [MIT License](LICENSE). The data sets (GEO GSE335796 and the public data sets listed in [`resources/README.md`](resources/README.md)) are subject to their own terms.

## Citation

If you use this code, please cite the paper (see above). The version of the code that accompanies the published article will be archived on Zenodo and linked here.

## Contact

Please use [GitHub issues](https://github.com/cancerbits/Pasajlic_Plaschka_2026/issues) for questions about the code and data. Correspondence about the study: Matthias Farlik (Medical University of Vienna) and Florian Halbritter (CCRI).
