# Scripts

Run all commands from the repository root.

## Shell workflow

1. `bash scripts/quality_control.sh` — FastQC on the paired-end reads.
2. `bash scripts/alignment.sh` — reference indexing, BWA-MEM alignment, BAM sorting/indexing, read groups, and duplicate marking.
3. `bash scripts/variant_analysis.sh` — GATK GVCF calling, cohort genotyping, SNP/INDEL filtering, PASS selection, and SnpEff annotation.

## R analysis

- `01_parse_snpeff_vcf.R` expands SnpEff ANN transcript records and creates HIGH, STOP_GAINED, MISSENSE, and candidate-gene summaries.
- `02_pokkali_genotype_comparison.R` compares Pokkali, ISM, and IET genotype calls and summarizes Pokkali-specific annotations.

The sample mapping and three-sample cohort need confirmation against the original sample sheet. See [methodology](../docs/methodology.md).
