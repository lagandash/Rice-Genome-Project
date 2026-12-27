# Results

This directory is reserved for generated analysis outputs. Large result files are not committed by default.

Expected subdirectories:

- `qc/`: FastQC reports.
- `alignment/`: sorted, read-group-corrected, duplicate-marked BAM files and metrics.
- `variants/`: GVCFs, cohort VCFs, filtered PASS VCFs, and SnpEff annotations.
- `annotation/`: R-generated annotation tables and candidate-gene summaries.
- `pokkali/`: genotype-specific comparison outputs.

Keep raw FASTQ files, reference genome files, large BAM/VCF files, and other bulky intermediate data out of Git unless there is a clear reason to publish them. Review derived tables for sensitive or restricted information before committing.
