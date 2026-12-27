#!/usr/bin/env bash
# Reconstructed from the dissertation command notes.
# Reference: Oryza sativa IRGSP-1.0; BWA 0.7.19 (bwa mem).
# Set FASTQ_DIR and REF_DIR to the locations of the downloaded files.
set -euo pipefail

THREADS="${THREADS:-4}"
FASTQ_DIR="${FASTQ_DIR:-data/raw}"
REF_DIR="${REF_DIR:-reference}"
OUT="results/alignment"
mkdir -p "$REF_DIR" "$OUT" results/qc

REFERENCE="${REFERENCE:-$REF_DIR/genome.fa}"

# Download the same Ensembl Plants IRGSP-1.0 top-level reference noted in the
# original workflow. Do not download again if the reference already exists.
if [[ ! -s "$REFERENCE" ]]; then
  wget -O "$REF_DIR/Oryza_sativa.IRGSP-1.0.dna.toplevel.fa.gz" \
    "https://ftp.ensemblgenomes.ebi.ac.uk/pub/plants/release-60/fasta/oryza_sativa/dna/Oryza_sativa.IRGSP-1.0.dna.toplevel.fa.gz"
  gunzip -c "$REF_DIR/Oryza_sativa.IRGSP-1.0.dna.toplevel.fa.gz" > "$REFERENCE"
fi

# Build reference indexes once.
[[ -s "${REFERENCE}.bwt" ]] || bwa index "$REFERENCE"
[[ -s "${REFERENCE}.fai" ]] || samtools faidx "$REFERENCE"
[[ -s "${REF_DIR}/genome.dict" ]] || gatk CreateSequenceDictionary -R "$REFERENCE" -O "${REF_DIR}/genome.dict"

# Original notes identify SRR15604639 as Pokkali, SRR15604640 as ISM,
# and SRR15604641 as IET. Confirm paired FASTQ filenames before running.
for SAMPLE in SRR15604639 SRR15604640 SRR15604641; do
  READ1="$FASTQ_DIR/${SAMPLE}_1.fastq"
  READ2="$FASTQ_DIR/${SAMPLE}_2.fastq"
  [[ -s "$READ1" && -s "$READ2" ]] || {
    echo "Missing paired FASTQ for $SAMPLE: $READ1 / $READ2" >&2
    exit 1
  }

  fastqc -t "$THREADS" -o results/qc "$READ1" "$READ2"

  bwa mem -t "$THREADS" \
    -R "@RG\\tID:${SAMPLE}\\tSM:${SAMPLE}\\tPL:ILLUMINA" \
    "$REFERENCE" "$READ1" "$READ2" |
    samtools sort -@ "$THREADS" -o "$OUT/${SAMPLE}.sorted.bam" -

  samtools index "$OUT/${SAMPLE}.sorted.bam"
  samtools flagstat "$OUT/${SAMPLE}.sorted.bam" > "$OUT/${SAMPLE}.flagstat.txt"

  gatk AddOrReplaceReadGroups \
    -I "$OUT/${SAMPLE}.sorted.bam" \
    -O "$OUT/${SAMPLE}.rg.bam" \
    -RGID "$SAMPLE" -RGLB lib1 -RGPL ILLUMINA \
    -RGPU unit1 -RGSM "$SAMPLE"

  gatk MarkDuplicates \
    -I "$OUT/${SAMPLE}.rg.bam" \
    -O "$OUT/${SAMPLE}.markdup.bam" \
    -M "$OUT/${SAMPLE}.dup_metrics.txt"

  samtools index "$OUT/${SAMPLE}.markdup.bam"
done

echo "Alignment and BAM preprocessing completed for all three configured samples."
