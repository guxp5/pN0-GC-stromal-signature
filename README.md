# pN0-GC-stromal-signature

Analysis code for:

> [Author names]. **A stroma-related 10-gene score for recurrence risk in node-negative gastric cancer: a retrospective multi-cohort analysis of public transcriptomic data.** *Discover Oncology* (in press). <https://doi.org/[article> DOI]

Software archive: <https://doi.org/10.5281/zenodo.25759969> (version 1.0.1).

The code derives a 10-gene recurrence score in the ACRG cohort (LASSO-Cox, 257 M0 patients) and validates the locked score in GSE26253 (pre-specified primary validation), GSE26899/GSE26901 (KUGH + KUCM), TCGA-STAD and GSE13861, including the external node-negative (pN0) patients. It also covers the exploratory pN0 nomogram, the sensitivity and comparator analyses (including a generic Hallmark EMT score) and the biological characterisation (GSEA, ssGSEA). All analyses use public data. **This repository contains no data**: the scripts download every input from its public source.

The pre-specified analysis plan and the deviation log are in [`docs/PREREGISTRATION.md`](docs/PREREGISTRATION.md). They are reproduced verbatim, with the time stamps recorded when the plan was written (before any expression–outcome analysis), and the post hoc deviations are logged at the end of the file.

## Data sources

| Cohort / resource                                          | Accession / source                                                                                                           | Used for                                           | Obtained by                                                                  |
| ---------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------- | ---------------------------------------------------------------------------- |
| ACRG (Samsung Medical Center), Affymetrix HG-U133 Plus 2.0 | GEO [GSE62254](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE62254)                                                  | Training                                           | series matrix + platform annotation GPL570                                   |
| ACRG clinical data                                         | Cristescu et al., *Nat Med* 2015;21:449–456, Supplementary Table (file `41591_2015_BFnm3850_MOESM34_ESM.xls`, sheet `FINAL`) | Training endpoints (DFS, recurrence, TNM, subtype) | `00_download_data.sh` (Springer Nature ESM link)                             |
| GSE26253 (SMC), Illumina WG-DASL, FFPE                     | GEO [GSE26253](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE26253), platform GPL8432                                | Primary validation                                 | series matrix (RFS and stage in sample characteristics) + GPL8432 full table |
| KUGH, Illumina HT-12 v3                                    | GEO [GSE26899](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE26899), GPL6947                                         | Validation                                         | series matrix                                                                |
| KUCM, Illumina HT-12 v3                                    | GEO [GSE26901](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE26901), GPL6947                                         | Validation                                         | series matrix                                                                |
| YUHS, Illumina WG-6 v3                                     | GEO [GSE13861](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE13861), GPL6884                                         | Validation (all-stage and pN0)                     | series matrix + GEO supplementary clinical file                              |
| RFS for KUGH, KUCM, YUHS                                   | Oh et al., *Nat Commun* 2018;9:1777 (doi:10.1038/s41467-018-04179-8), Supplementary Data 2 (`MOESM5`)                        | Validation endpoints                               | `00_download_data.sh`                                                        |
| TCGA-STAD expression                                       | UCSC Xena, `TCGA.STAD.sampleMap/HiSeqV2` (log2 RSEM + 1)                                                                     | Validation (all-stage and pN0)                     | `00_download_data.sh`                                                        |
| TCGA-STAD clinical endpoints                               | TCGA Pan-Cancer Clinical Data Resource (Liu et al., *Cell* 2018), `TCGA-CDR-SupplementalTableS1.xlsx` (GDC)                  | DFI (primary), PFI                                 | `00_download_data.sh`                                                        |
| TCGA-STAD clinical (TNM, subtype)                          | cBioPortal `stad_tcga_pan_can_atlas_2018` and `stad_tcga` (Firehose Legacy)                                                  | Covariates, sensitivity analysis                   | cBioPortal public API (`00c`, `00d`)                                         |
| Gene sets                                                  | MSigDB 2023.2.Hs Hallmark and KEGG legacy; ESTIMATE signatures (Yoshihara et al., *Nat Commun* 2013, Supplementary Data 1)   | GSEA, ssGSEA, EMT comparator                       | `00_download_data.sh`                                                        |

All files are openly downloadable without an account (MSigDB terms of use apply to the gene sets). `docs/data_checksums.md5` lists the MD5 checksums of the downloaded files used for the manuscript, and `docs/derived_data_checksums.md5` lists those of the clinical tables built in step 0 (on macOS, use `md5 -r` instead of `md5sum`). If a source file has been updated since December 2026, the checksum check reports it.

## Environment

- Python **3.13** (the analysis was run with CPython 3.13 on Linux)
- Packages: `requirements.txt` (pinned versions)
- About 1.5 GB of free disk space; internet access for step 0
- Shell scripts need bash (Linux, macOS, or WSL/Git Bash on Windows)
- Run time: about 10 min on 2 CPU cores (download speed permitting)

```bash
# with uv (https://docs.astral.sh/uv/)
uv venv -p 3.13 .venv
uv pip install -p .venv/bin/python -r requirements.txt
# or with the standard library
python3.13 -m venv .venv && .venv/bin/pip install -r requirements.txt
```

The figures use the Liberation Sans font (metric-compatible with Arial) if it is installed. Otherwise matplotlib falls back to its default font, which changes only the typeface.

## How to run

Run the whole pipeline from the repository root:

```bash
PYTHON=.venv/bin/python bash run_all.sh
```

Or run each step yourself, in this order (`python` = the environment's interpreter, run from the repository root):

| Step | Script                                                                                                  | What it does                                                                                                                  | Main outputs                                                                                           |
| ---- | ------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| 0    | `scripts/00_download_data.sh`                                                                           | Downloads all public inputs and verifies checksums                                                                            | `data/`                                                                                                |
| 0a   | `scripts/00a_parse_geo_characteristics.py <GSE>` (for GSE62254, GSE26253, GSE26899, GSE26901, GSE13861) | Parses GEO sample characteristics                                                                                             | `data/<GSE>_geo_characteristics.csv`                                                                   |
| 0b   | `scripts/00b_acrg_clinical.py`                                                                          | Links ACRG clinical data (MOESM34) to GEO samples                                                                             | `data/ACRG_GSE62254_clinical_full.csv`                                                                 |
| 0c   | `scripts/00c_tcga_cbioportal_pancan.py`                                                                 | cBioPortal PanCancer Atlas clinical data                                                                                      | `data/TCGA_STAD_cbioportal_panCan_clinical.csv`                                                        |
| 0d   | `scripts/00d_tcga_cbioportal_legacy.py`                                                                 | cBioPortal Firehose Legacy clinical data                                                                                      | `data/cbio_stad_tcga_patient.csv`                                                                      |
| 0e   | `scripts/00e_tcga_merge_cdr.py`                                                                         | Merges the TCGA CDR endpoints                                                                                                 | `data/TCGA_STAD_clinical_merged.csv`                                                                   |
| 0f   | `scripts/00f_other_clinical_and_genesets.py`                                                            | GSE26253, Oh 2018 and GSE13861 clinical tables; TCGA legacy vs PanCancer table; ESTIMATE GMT                                  | `data/*_clinical*.csv`, `data/genesets/ESTIMATE_SI.gmt`                                                |
| 1    | `scripts/01_prep_expression.py`                                                                         | Probe → gene (multi-gene probes dropped; max-mean probe), log2 check (ACRG log10 → log2), harmonised clinical data            | `results/intermediate/expr_*.parquet`, `clin_*.csv`                                                    |
| 2    | `scripts/02_zscore_universe.py`                                                                         | Genes common to 6 datasets (10,947), pre-specified filter (4,302), within-cohort z-scores                                     | `z_*.parquet`, `gene_universe.csv`                                                                     |
| 3    | `scripts/03_discovery.py`                                                                               | ACRG M0 univariable Cox → FDR < 0.05 → LASSO-Cox, 10-fold CV, pre-specified λ rule → 500 bootstrap resamples                  | `uni_cox_ACRG.csv`, `lasso_cv.csv`, `signature.csv`, `bootstrap_freq.csv`                              |
| 4    | `scripts/04_validation.py`                                                                              | Score in every cohort/subset: HR per SD, high vs low, log-rank, C-index (bootstrap CI), td-AUC, multivariable Cox             | `results/tables/validation_summary.csv`, `multivariable_cox.csv`, `intermediate/analysis_sets.parquet` |
| 5    | `scripts/05_nomogram_pN0.py`                                                                            | Pooled pN0 cohort-stratified Cox (score + T), optimism-corrected C, nomogram, 3-year calibration, DCA                         | `tables/nomogram_*.csv`, `figures/Fig5A*`, `Fig5BC*`                                                   |
| 5b   | `scripts/05b_nomogram_external_only.py`                                                                 | Post hoc: same models in external pN0 patients only                                                                           | `tables/nomogram_models_external_pN0_only.csv`                                                         |
| 6    | `scripts/06_figures_validation.py`                                                                      | Figures 1–4 and S1                                                                                                            | `figures/Fig1–4*`, `FigS1_tdAUC*`                                                                      |
| 7    | `scripts/07_biology.py gsea`, then `scripts/07_biology.py ssgsea`                                       | Preranked GSEA (Hallmark, KEGG legacy); ssGSEA (ESTIMATE, CAF, F-TBRS, cytolytic activity, …); subtype associations; Figure 6 | `tables/GSEA_*.csv`, `biology_associations.csv`, `figures/Fig6*`                                       |
| 8    | `scripts/08_sensitivity.py`                                                                             | Post hoc sensitivity and comparator analyses (generic EMT score, subtype adjustment, TCGA subsets, cohort-specific cut-offs)  | `tables/sensitivity_analyses.csv`                                                                      |
| 9    | `scripts/09_tables.py`                                                                                  | Analysis tables (baseline, signature genes, uni/multivariable Cox, validation summary), risk-score formula, combined workbook | `tables/Table*.csv`, `risk_score_formula.txt`, `All_tables.xlsx`                                       |
| 10   | `scripts/10_export_journal_figures.py`                                                                  | Journal figure files (TIFF, LZW, ≥600 dpi; Fig. 5 = 5a over 5b–c) and ESM 4                                                   | `results/journal/figures/Fig1–6.tif`, `results/journal/additional_files/ESM_4_Figure_S1.pdf`           |
| 11   | `scripts/11_manuscript_tables.py`                                                                       | Manuscript Tables 1–4 (Markdown) and ESM 3 (Tables S1–S6)                                                                     | `results/journal/Tables_1-4.md`, `results/journal/additional_files/ESM_3_Tables_S1-S6.xlsx`            |

`scripts/common.py` holds the shared helpers (data loading, score computation, Cox models, C-index, td-AUC). The random seed is 2026 throughout. Step 1 skips cohorts that have already been processed unless `--force` is given.

## Outputs and the manuscript

| Manuscript item                                 | File(s)                                                                                                     | Script                   |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------- | ------------------------ |
| Fig. 1 (discovery)                              | `results/figures/Fig1_discovery_ACRG.*`                                                                     | 06                       |
| Fig. 2 (KM, all-stage)                          | `results/figures/Fig2_KM_allstage.*`                                                                        | 06                       |
| Fig. 3 (forest plot)                            | `results/figures/Fig3_forest_validation.*`                                                                  | 06                       |
| Fig. 4 (KM, pN0)                                | `results/figures/Fig4_KM_pN0.*`                                                                             | 06                       |
| Fig. 5 (nomogram, calibration, DCA)             | `results/figures/Fig5A_nomogram_pN0.*`, `Fig5BC_calibration_DCA_pN0.*`                                      | 05 (combined in 10)      |
| Fig. 6 (biology)                                | `results/figures/Fig6_biology.*`                                                                            | 07                       |
| Table 1 (cohorts)                               | `results/tables/Table1_baseline.csv`                                                                        | 09 (formatted in 11)     |
| Table 2 (signature genes and locked formula)    | `results/tables/Table2_signature_genes.csv`, `risk_score_formula.txt`                                       | 09 (formatted in 11)     |
| Table 3 (score–recurrence associations)         | `results/tables/Table4_validation_summary.csv`, `Table3_uni_multivariable_cox.csv`, `multivariable_cox.csv` | 04, 09 (formatted in 11) |
| Table 4 (comparison with the generic EMT score) | `results/tables/sensitivity_analyses.csv`, `Table4_validation_summary.csv`                                  | 08, 09 (formatted in 11) |
| ESM 3, Tables S1–S6                             | `results/journal/additional_files/ESM_3_Tables_S1-S6.xlsx`                                                  | 11                       |
| ESM 4, Figure S1 (time-dependent AUC)           | `results/figures/FigS1_tdAUC.pdf`                                                                           | 06                       |

The file names `Table1_…`–`Table4_…` in `results/tables` are analysis-table names; the mapping to the manuscript tables is given above. The REMARK and TRIPOD checklists (ESM 1–2) are documents, not code outputs.


## Reproducibility check

The repository was tested in December 2026 by running `run_all.sh` from an empty `data/` folder in a fresh Python 3.13 environment built from `requirements.txt` (Linux, 2 cores, about 7 min including downloads). All downloaded files matched `docs/data_checksums.md5`, all step-0 tables matched `docs/derived_data_checksums.md5`, and every analysis output (`results/intermediate/*.csv` and `results/tables/*.csv`, including the signature, validation, nomogram, sensitivity, GSEA and ssGSEA tables) was **byte-identical** to the files from which the manuscript tables and figures were produced. Figures differ from the published ones only in the typeface when Liberation Sans is not installed (on Debian/Ubuntu: `apt install fonts-liberation`); matplotlib then prints many harmless `findfont` warnings.

## License

Code: MIT License (see `LICENSE`). The input data remain subject to the terms of their original providers (GEO, GDC/TCGA, UCSC Xena, cBioPortal, MSigDB and the journals' supplementary materials).

## Citation

Please cite the article above and the Zenodo archive (see `CITATION.cff`).

## Contact

Yu Sun, Department of Gastrointestinal Surgery, The Seventh Affiliated Hospital, Sun Yat-sen University, Shenzhen, China. Email: suny369@mail.sysu.edu.cn
