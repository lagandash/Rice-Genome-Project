#!/usr/bin/env bash
# GATK4 joint variant-calling and SnpEff annotation TEMPLATE.
# Confirm reference build, known-sites/resources, ploidy, and database name first.
set -euo pipefail
REFERENCE="${REFERENCE:-reference/rice_reference.fa}"
SAMPLE_BAMS="${SAMPLE_BAMS:-results/alignment/Pokkali.rg.bam results/alignment/SRR15604640.rg.bam results/alignment/SRR15604641.rg.bam}"
SNPEFF_DB="${SNPEFF_DB:-YOUR_SNPEFF_DATABASE}"
OUT="results/variants"
mkdir -p "$OUT/gvcf"

# Create one GVCF per sample.
for BAM in $SAMPLE_BAMS; do
  SAMPLE=$(basename "$BAM" .rg.bam)
  gatk HaplotypeCaller \
    -R "$REFERENCE" \
    -I "$BAM" \
    -O "$OUT/gvcf/${SAMPLE}.g.vcf.gz" \
    -ERC GVCF
done

# Combine per-sample GVCFs and jointly genotype.
GVCF_ARGS=()
for GVCF in "$OUT"/gvcf/*.g.vcf.gz; do
  GVCF_ARGS+=(--variant "$GVCF")
done
gatk CombineGVCFs -R "$REFERENCE" "${GVCF_ARGS[@]}" \
  -O "$OUT/cohort.g.vcf.gz"
gatk GenotypeGVCFs -R "$REFERENCE" \
  -V "$OUT/cohort.g.vcf.gz" \
  -O "$OUT/cohort.raw.vcf.gz"

# Annotate with the matching SnpEff database for the chosen rice assembly.
snpEff -v "$SNPEFF_DB" "$OUT/cohort.raw.vcf.gz" \
  > "$OUT/cohort.snpeff.vcf"

echo "Variant-calling template finished. Validate outputs and parameters before interpretation."
