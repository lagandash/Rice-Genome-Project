# Command-line workflow

## Original research setup

- Reference: Oryza sativa IRGSP-1.0 (Ensembl Plants release 60).
- Aligner: BWA 0.7.19 using `bwa mem`.
- Variant caller: GATK 4.6.2.0.
- Annotation: SnpEff database `Oryza_sativa`.

## Run order

1. `run_alignment_template.sh`: reference preparation, FastQC, BWA-MEM alignment, SAMtools sorting/indexing/flagstat, GATK read groups and MarkDuplicates.
2. `run_variant_calling_template.sh`: HaplotypeCaller GVCFs, cohort genotyping, SNP/INDEL hard filters, PASS selection, and SnpEff annotation.

Set `FASTQ_DIR`, `REF_DIR`, and `REFERENCE` to your actual file paths. The script expects paired FASTQ names `SRR15604639_1.fastq` / `SRR15604639_2.fastq` and equivalent pairs for SRR15604640 and SRR15604641.

**Important sample discrepancy:** the original notes' CombineGVCFs example lists SRR15604639 and SRR15604641 only, while the later VCF/R analysis contains three genotype columns: Pokkali, SRR15604640, and SRR15604641. The reconstructed template includes all three samples. Verify the original sample sheet and GVCF inputs before executing.
