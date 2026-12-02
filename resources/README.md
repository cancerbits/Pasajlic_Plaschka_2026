# resources

This folder holds **public third-party data sets and reference files** that the notebooks re-analyse or use. Nothing here is stored in the repository; download what you need as described below. File names must match exactly, because the notebooks refer to them.

To keep the files elsewhere, set the environment variable `PROJECT_RESOURCES_DIR`. Run `Rscript run_all.R --check` to see which files are missing.

## Download manually

| File to place in `resources/` | Used by | Source |
|---|---|---|
| `Tabula-Muris-Senis_Ageing-Atlas/TabulaMurisSenis.rds` | `Figure_1D-F_tabula-muris-senis` | Tabula Muris Senis, Seurat v5 object from [cellxgene](https://datasets.cellxgene.cziscience.com/2a37a272-6f79-436b-ae11-c1b0b1f293dd.rds) ([Tabula Muris Consortium, _Nature_ 2020](https://www.nature.com/articles/s41586-020-2496-1); raw data [GSE132042](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE132042)). Save the downloaded file under the name given here. |
| `Lavin-2014_GSE63340_OUT_merged4_norm.tsv` | `Figure_1G_lavin-residency` | Normalised expression table of [Lavin et al., _Cell_ 2014](https://pubmed.ncbi.nlm.nih.gov/25480296/), from [GSE63340](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE63340) (rename the downloaded table to the name given here). |
| `Mass_Science_2016/macrophages_bulk.csv` | `Figure_1H_mass-development` | [Mass et al., _Science_ 2016](https://www.science.org/doi/10.1126/science.aaf4238); table from [macrophages_bulk_csv.zip](https://medical-epigenomics.org/papers/mass2016/data/macrophages_bulk_csv.zip) (unzip). |
| `MultiOrgan_MetaAtlas_total_level3_qc.rds` | `Figure_2A-C_human-cell-atlas` | Immune cell subset of the Human Cell Atlas multi-organ meta-atlas, Seurat object, [Zenodo record 10197112](https://zenodo.org/records/10197112) ([publication](https://www.nature.com/articles/s41597-024-03152-z)). |
| `Shoeb_iPSC-derived-Mac.rds` | `Figure_2D-F_ipsc-hematopoiesis` | Pre-processed, annotated Seurat object of the human iPSC-derived hematopoiesis single-cell atlas (Shoeb et al.; data in GEO [GSE277485](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE277485)); the notebook expects the object under this file name. |
| `Kupffer_GSE135788_series_matrix.txt` | `Figure_1I-ED1F_bonnardel-kupffer` | Series matrix of [Bonnardel et al., _Immunity_ 2019](https://pubmed.ncbi.nlm.nih.gov/31561945/), GEO [GSE135788](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE135788) (download the `GSE135788_series_matrix.txt.gz` from the GEO page, unzip it and save it under this name) |
| `ChEA_2022.txt` | `Figure_3A-D_rna-atac-integration`, `Figure_3F-I_BAF-inhibition` | ChEA 2022 gene-set library from [Enrichr](https://maayanlab.cloud/Enrichr/): `https://maayanlab.cloud/Enrichr/geneSetLibrary?mode=text&libraryName=ChEA_2022` (save the text file). |
| `regionsets/ReMap/remap2022_nr_macs2_mm10_v1_0.bed.gz` | `Figure_3B-ED2A_lola-region-overlaps` | ReMap2022 non-redundant transcription-factor binding peaks for mouse (mm10), from the [ReMap download page](https://remap.univ-amu.fr/download_page) ([Hammal et al., _Nucleic Acids Res._ 2022](https://pubmed.ncbi.nlm.nih.gov/34751401/)). Save the `remap2022_nr_macs2_mm10_v1_0.bed.gz` file in this folder without unpacking it; the notebook converts it into a LOLA region database next to it on the first run. |
| `regionsets/custom_macrophage_data/gosselin2014_GSE62826/*.regions.txt.gz` | `Figure_3B-ED2A_lola-region-overlaps` | Active enhancer regions of tissue-specific macrophages, [Gosselin et al., _Cell_ 2014](https://doi.org/10.1016/j.cell.2014.11.023), GEO [GSE62826](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE62826): download the per-sample `GSM*.regions.txt.gz` files from the supplementary files of the series and save them in this folder, keeping their original names (the notebook reads cell type, antibody and strain from the file names). The LOLA region database is created next to the files on the first run. |
| `iGenomes/Mus_musculus/Ensembl/GRCm38/Annotation/Genes/genes.gtf` | `00_DESeq-ATAC-maturation_init` | Mouse reference annotation used for the nf-core pipelines (iGenomes, Ensembl GRCm38), in the folder layout of the iGenomes reference collection (as used by nf-core). |

## Downloaded automatically by the notebooks

No action needed (an internet connection is required on first run; files are stored in `resources/` and reused afterwards):

- Han et al. 2023, [GSE225406](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE225406) and Mould et al. 2017, [GSE94749](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE94749) (`Figure_5G-ED4A_in-vivo-LPS_han`, `Figure_ED4B-C_in-vivo-LPS_mould`)
- Enrichr gene-set libraries (`Figure_5B-F_polyIC-LPS-response`)
- Mouse-human homology table of the Mouse Genome Informatics (`HOM_MouseHumanSequence.rpt`; `Figure_2*`)
- Ensembl BioMart gene ID mappings (Ensembl 116 archive, the last release with BioMart; cached in `ensembl/` after the first successful query; `Figure_1G_lavin-residency`, `Figure_1H_mass-development`). Delete the cached file to query Ensembl again.
- ENCODE SCREEN candidate cis-regulatory elements v3 (mm10 and GRCh38 bed files from `downloads.wenglab.org`, stored in `regionsets/ENCODE_SCREEN/`; `Figure_3B-ED2A_lola-region-overlaps`)

## Additional analyses only (not part of the manuscript figures)

Needed only for `Rscript run_all.R --with-additional`: `Additional_*` notebooks use the pan-cancer macrophage atlas of Coulton et al. ([Zenodo 11222158](https://zenodo.org/records/11222158), `mac.atlas.zenodo.200524.rds`), the processed Seurat object of Ressler et al. (`2024-09-11_Ressler2024_NeoBCC.Rds`, [GSE268728](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE268728); annotations from the authors), the ScPCA solid-tumour projects (`ScPCA_all_solid_tumors/`, merged `SingleCellExperiment` objects from the [ScPCA portal](https://scpca.alexslemonade.org/)), and public COVID-19 and cystic-fibrosis data sets that are downloaded automatically. See the header of each notebook.

_If you have difficulty downloading a required data set or reproducing our code, please open an [issue](https://github.com/cancerbits/Pasajlic_Plaschka_2026/issues/new)._
