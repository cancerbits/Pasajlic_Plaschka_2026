# Notebooks

R Markdown notebooks that reproduce the figures of the manuscript. Run them all with `Rscript run_all.R` from the repository root (see the [main README](../README.md)); the run order, prerequisites and required input files of every notebook are listed in [`manifest.tsv`](manifest.tsv).

## Naming

| Pattern | Meaning |
|---|---|
| `00_DESeq-*_init.Rmd` | Prepare the data: read the GEO count tables (`data/`) and create the DESeq2 objects that the figure notebooks use (saved in `results/`). Run first. |
| `Figure_<panels>_<comment>.Rmd` | Produces the figure panels in the name, e.g. `Figure_4C-H_ifn-response-memory.Rmd` produces Fig. 4c-h. Extended Data panels that are made by the same analysis are listed in the table below. `ED` in a name stands for Extended Data Fig. |
| `Additional_*.Rmd` | Further analyses that are not part of the manuscript figures. Only run with `run_all.R --with-additional`. |

Each notebook sources [`../R/project_paths.R`](../R/project_paths.R) for the input and output locations and starts with the libraries and parameters it uses. Knit a notebook from within `notebook/`.

## Figure panels and notebooks

Panel letters refer to the manuscript version `Manuscript_final_MFedits`.

### Main figures

| Panel | Content | Notebook |
|---|---|---|
| Fig. 1a-b | Culture scheme, flow cytometry | no code (experimental) |
| Fig. 1c | BMDM maturation signature (DEGs day x+2 vs x) | `Figure_1C_maturation-signature` |
| Fig. 1d-f | Maturation scores, Tabula Muris Senis | `Figure_1D-F_tabula-muris-senis` |
| Fig. 1g | Residency scores, Lavin et al. | `Figure_1G_lavin-residency` |
| Fig. 1h | Maturation scores, Mass et al. | `Figure_1H_mass-development` |
| Fig. 1i | Maturation scores, Bonnardel et al. (Kupffer cell replenishment) | `Figure_1I-ED1F_bonnardel-kupffer` |
| Fig. 2a-c | Maturation scores, human multi-organ immune cell atlas | `Figure_2A-C_human-cell-atlas` |
| Fig. 2d-f | Maturation scores, human iPSC-derived hematopoiesis | `Figure_2D-F_ipsc-hematopoiesis` |
| Fig. 3a, 3d | ATAC-seq: DAR heatmap with distance to TSS, RNA/ATAC integration | `Figure_3A-D_rna-atac-integration` (data prepared by `00_DESeq-ATAC-maturation_init`) |
| Fig. 3b | LOLA enrichment of the DARs in macrophage enhancer landscapes (Gosselin et al.) | `Figure_3B-ED2A_lola-region-overlaps` (uses the DAR regions exported by `Figure_3A-D_rna-atac-integration`) |
| Fig. 3c, 3e | HOMER motif enrichment, genome browser tracks | no code in this repository |
| Fig. 3f-i | BAF inhibition: DEGs, overlap with maturation genes, ChEA enrichment | `Figure_3F-I_BAF-inhibition` |
| Fig. 4a-b | Phagocytosis, SA-β-gal | no code (experimental) |
| Fig. 4c-h | IFN-I response clusters, priming and memory | `Figure_4C-H_ifn-response-memory` |
| Fig. 5a | Scheme | no code |
| Fig. 5b-f | poly(I:C) / LPS response: PCA, Jaccard overlap, ChEA enrichment, Venn, GSEA | `Figure_5B-F_polyIC-LPS-response` |
| Fig. 5g | In vivo LPS response, Han et al. | `Figure_5G-ED4A_in-vivo-LPS_han`, `Figure_5G-ED4_in-vivo-LPS_combined` |

### Extended Data figures

| Panel | Content | Notebook |
|---|---|---|
| ED Fig. 1a-c, e | Brightfield, viability, gating, qPCR | no code (experimental) |
| ED Fig. 1d | Hallmark / GO enrichment of the maturation signature | `Figure_1C_maturation-signature` |
| ED Fig. 1f | Maturation scores, Bonnardel et al. (embryonic macrophages) | `Figure_1I-ED1F_bonnardel-kupffer` |
| ED Fig. 2a | LOLA (ReMap2022) enrichment of DARs | `Figure_3B-ED2A_lola-region-overlaps` |
| ED Fig. 2b | ChEA enrichment of the DAR groups | `Figure_3A-D_rna-atac-integration` |
| ED Fig. 2c | DEGs after BAF inhibition | `Figure_3F-I_BAF-inhibition` |
| ED Fig. 3a | p16 / p21 immunofluorescence | no code in this repository (Cellpose / ilastik image analysis) |
| ED Fig. 3b-c | poly(I:C) and LPS response clusters (heatmaps) | `Figure_5B-F_polyIC-LPS-response` |
| ED Fig. 3d | Jaccard overlap of the LPS / poly(I:C) clusters with the IFN-I clusters | `Figure_ED3D_ifn-lps-polyic-overlap` (LPS vs poly(I:C), Fig. 5c: `Figure_5B-F_polyIC-LPS-response`) |
| ED Fig. 4a | In vivo LPS response, Han et al. | `Figure_5G-ED4A_in-vivo-LPS_han`, `Figure_5G-ED4_in-vivo-LPS_combined` |
| ED Fig. 4b-c | In vivo LPS response, Mould et al. | `Figure_ED4B-C_in-vivo-LPS_mould`, `Figure_5G-ED4_in-vivo-LPS_combined` |

Some panel labels inside the notebooks (headings, chunk names) follow the panel numbering of earlier versions of the figures; the file names and the tables above follow the current manuscript.

### Additional analyses

Not part of the manuscript figures (`Additional_*.Rmd`): the maturation and stimulus-response signatures in further public data sets (Öz et al., COVID-19 bronchoalveolar lavage of Liao et al. / Grant et al., the pan-cancer macrophage atlas of Coulton et al., Ressler et al., the ScPCA atlas) and per-sample scatter plots for the in vivo LPS data sets.
