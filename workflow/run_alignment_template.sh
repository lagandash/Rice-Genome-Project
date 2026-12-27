#!/usr/bin/env bash
# Paired-end rice NGS alignment template. Set paths before running.
set -euo pipefail
SAMPLE="${SAMPLE:-Pokkali}"
READ1="${READ1:-data/raw/${SAMPLE}_R1.fastq.gz}"
READ2="${READ2:-data/raw/${SAMPLE}_R2.fastq.gz}"
REFERENCE="${REFERENCE:-reference/rice_reference.fa}"
THREADS="${THREADS:-4}"
OUT="results/alignment"
mkdir -p "$OUT" results/qc
# 1. Raw-read quality control
fastqc -t "$THREADS" -o results/qc "$READ1" "$READ2"
# 2. Paired-end alignment with BWA-MEM2 and coordinate sorting
bwa-mem2 mem -t "$THREADS" -R "@RG\\tID:${SAMPLE}\\tSM:${SAMPLE}\\tPL:ILLUMINA" \
  "$REFERENCE" "$READ1" "$READ2" |
  samtools sort -@ "$THREADS" -o "$OUT/${SAMPLE}.sorted.bam" -
# 3. Index and summarize
samtools index "$OUT/${SAMPLE}.sorted.bam"
samtools flagstat "$OUT/${SAMPLE}.sorted.bam" > "$OUT/${SAMPLE}.flagstat.txt"
# 4. Add/replace read groups when required by the GATK workflow
picard AddOrReplaceReadGroups \
  I="$OUT/${SAMPLE}.sorted.bam" O="$OUT/${SAMPLE}.rg.bam" \
  RGID="$SAMPLE" RGLB="${SAMPLE}_lib" RGPL=ILLUMINA \
  RGPU="${SAMPLE}.unit1" RGSM="$SAMPLE" CREATE_INDEX=true
echo "Alignment template completed for $SAMPLE."
echo "Add verified project-specific GATK calling and SnpEff annotation commands next."
