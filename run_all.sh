#!/usr/bin/env bash
# Full pipeline, in order. Run from the repository root after creating the Python environment (see README).
# Total run time about 10 min on 2 CPU cores, plus download time (about 0.5 GB).
set -euo pipefail
cd "$(dirname "$0")"
PY=${PYTHON:-python}

# Step 0: inputs
bash scripts/00_download_data.sh
for g in GSE62254 GSE26253 GSE26899 GSE26901 GSE13861; do $PY scripts/00a_parse_geo_characteristics.py $g > /dev/null; done
$PY scripts/00b_acrg_clinical.py
$PY scripts/00c_tcga_cbioportal_pancan.py      # cBioPortal API (network)
$PY scripts/00d_tcga_cbioportal_legacy.py      # cBioPortal API (network)
$PY scripts/00e_tcga_merge_cdr.py
$PY scripts/00f_other_clinical_and_genesets.py

# Steps 1-11: analysis (outputs in results/)
cd scripts
$PY 01_prep_expression.py
$PY 02_zscore_universe.py
$PY 03_discovery.py
$PY 04_validation.py
$PY 05_nomogram_pN0.py
$PY 05b_nomogram_external_only.py
$PY 06_figures_validation.py
$PY 07_biology.py gsea
$PY 07_biology.py ssgsea
$PY 08_sensitivity.py
$PY 09_tables.py
$PY 10_export_journal_figures.py
$PY 11_manuscript_tables.py
echo "Pipeline finished. See results/tables, results/figures and results/journal."
