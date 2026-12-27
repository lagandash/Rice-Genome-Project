# Workflow methodology

This repository documents the rice NGS variant-analysis workflow based on research notes and result files supplied so far.

## Documented stages

1. Raw-read quality assessment with FastQC.
2. Paired-end alignment using BWA-MEM2.
3. BAM sorting, indexing, and alignment metrics using SAMtools.
4. Read-group processing using Picard where required.
5. Variant calling with GATK (exact original parameters pending verification).
6. Variant annotation with SnpEff.
7. R-based summaries of HIGH-impact, STOP_GAINED, and MISSENSE annotations.

## Supplied result-file inventory

- `Candidate_genes.csv`: 23,225 rows; columns GeneID, HIGH, STOP_GAINED, MISSENSE.
- `HIGH_gene_summary.csv`: 2,936 gene rows.
- `STOP_GAINED.csv`: 2,086 annotation rows, all labelled stop_gained and HIGH, mapping to 1,702 distinct GeneIDs.
- `STOP_GAINED_gene_summary.csv`: 1,702 gene rows.
- `IET_Saltol_candidate_variants.csv`: header-only file (zero data rows) at inspection; filtering needs investigation.

These are descriptive observations, not biological validation. Annotation-row counts are not automatically unique genomic-variant counts.

## Pending reproducibility checks

Confirm reference assembly, annotation database/version, sample-to-accession mapping, filtering thresholds, and whether counts represent transcript annotations or unique variants. Reconcile documented commands with the original R scripts and dissertation records.
