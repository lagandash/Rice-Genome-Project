# Results

This directory contains the reported project findings and space for generated analysis outputs.

## Reported results

- [Project results summary](summary.md) — dataset, QC, alignment, variant discovery, annotation, Pokkali-specific prioritization, and Saltol-region candidates transcribed from the project presentation.
- [Saltol candidate genes](candidate_genes.csv) — the two candidate gene/variant records reported in the presentation.

**Important:** these are presentation-reported values, not independently recalculated results. The summary documents count discrepancies and differences between the presentation's filtering criteria and the current workflow scripts. Resolve these against the original VCFs, R outputs, and command logs before claiming a fully reproduced analysis.

## Generated outputs

Expected locations for future outputs:

- `qc/`: FastQC reports.
- `alignment/`: sorted, read-group-corrected, duplicate-marked BAM files and metrics.
- `variants/`: GVCFs, cohort VCFs, filtered PASS VCFs, and SnpEff annotations.
- `annotation/`: R-generated annotation tables and candidate-gene summaries.
- `pokkali/`: genotype-specific comparison outputs.

Keep raw FASTQ files, reference genome files, large BAM/VCF files, and other bulky intermediate data out of Git unless there is a clear reason to publish them.
