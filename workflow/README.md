# Workflow command templates

## 1. Alignment

See [run_alignment_template.sh](run_alignment_template.sh) for FastQC, BWA-MEM2, SAMtools sorting/indexing, flagstat, and Picard read-group processing.

## 2. GATK4 variant calling and SnpEff annotation

See [run_variant_calling_template.sh](run_variant_calling_template.sh). It shows per-sample HaplotypeCaller GVCF generation, cohort combination/genotyping, and SnpEff annotation.

Before running, confirm the reference genome assembly, matching SnpEff database, sample-to-BAM mapping, ploidy, and exact original GATK options. These are templates, not a record of an executed run.
