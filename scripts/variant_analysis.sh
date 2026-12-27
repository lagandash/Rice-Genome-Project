#!/usr/bin/env bash
# GATK variant calling, hard filtering, PASS selection, and SnpEff annotation.
set -euo pipefail

REFERENCE="${REFERENCE:-reference/genome.fa}"
BAM_DIR="${BAM_DIR:-results/alignment}"
OUT="results/variants"
mkdir -p "$OUT/gvcf"

# Confirm sample-to-accession mapping and cohort membership before running.
# The source notes contain a discrepancy: one CombineGVCFs example lists only
# SRR15604639 and SRR15604641, while later comparison code has three samples.
for SAMPLE in SRR15604639 SRR15604640 SRR15604641; do
  gatk HaplotypeCaller -R "$REFERENCE" \
    -I "$BAM_DIR/${SAMPLE}.markdup.bam" \
    -O "$OUT/gvcf/${SAMPLE}.g.vcf.gz" -ERC GVCF
done

gatk CombineGVCFs -R "$REFERENCE" \
  -V "$OUT/gvcf/SRR15604639.g.vcf.gz" \
  -V "$OUT/gvcf/SRR15604640.g.vcf.gz" \
  -V "$OUT/gvcf/SRR15604641.g.vcf.gz" \
  -O "$OUT/combined.g.vcf.gz"

gatk GenotypeGVCFs -R "$REFERENCE" -V "$OUT/combined.g.vcf.gz" \
  -O "$OUT/raw_variants.vcf.gz"

gatk SelectVariants -R "$REFERENCE" -V "$OUT/raw_variants.vcf.gz" \
  --select-type SNP -O "$OUT/raw_snps.vcf.gz"
gatk SelectVariants -R "$REFERENCE" -V "$OUT/raw_variants.vcf.gz" \
  --select-type INDEL -O "$OUT/raw_indels.vcf.gz"

gatk VariantFiltration -R "$REFERENCE" -V "$OUT/raw_snps.vcf.gz" \
  -O "$OUT/filtered_snps.vcf.gz" \
  --filter-name "QD2" --filter-expression "QD < 2.0" \
  --filter-name "FS60" --filter-expression "FS > 60.0" \
  --filter-name "MQ40" --filter-expression "MQ < 40.0" \
  --filter-name "SOR3" --filter-expression "SOR > 3.0" \
  --filter-name "MQRankSum-12.5" --filter-expression "MQRankSum < -12.5" \
  --filter-name "ReadPosRankSum-8" --filter-expression "ReadPosRankSum < -8.0"

gatk VariantFiltration -R "$REFERENCE" -V "$OUT/raw_indels.vcf.gz" \
  -O "$OUT/filtered_indels.vcf.gz" \
  --filter-name "QD2" --filter-expression "QD < 2.0" \
  --filter-name "FS200" --filter-expression "FS > 200.0" \
  --filter-name "SOR10" --filter-expression "SOR > 10.0"

gatk SelectVariants -R "$REFERENCE" -V "$OUT/filtered_snps.vcf.gz" \
  --exclude-filtered true -O "$OUT/PASS_snps.vcf.gz"
gatk SelectVariants -R "$REFERENCE" -V "$OUT/filtered_indels.vcf.gz" \
  --exclude-filtered true -O "$OUT/PASS_indels.vcf.gz"

snpEff -stats "$OUT/PASS_snps.html" Oryza_sativa "$OUT/PASS_snps.vcf.gz" \
  > "$OUT/PASS_snps.ann.vcf" 2> "$OUT/snpEff_snps_error.log"
snpEff -stats "$OUT/PASS_indels.html" Oryza_sativa "$OUT/PASS_indels.vcf.gz" \
  > "$OUT/PASS_indels.ann.vcf" 2> "$OUT/snpEff_indels_error.log"

echo "Variant calling, filtering, and SnpEff annotation completed."
