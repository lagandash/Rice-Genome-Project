#!/usr/bin/env bash
# Raw-read quality assessment for the three configured rice accessions.
set -euo pipefail
FASTQ_DIR="${FASTQ_DIR:-data/raw}"
OUT="${QC_OUT:-results/qc}"
THREADS="${THREADS:-2}"
mkdir -p "$OUT"

for SAMPLE in SRR15604639 SRR15604640 SRR15604641; do
  READ1="$FASTQ_DIR/${SAMPLE}_1.fastq"
  READ2="$FASTQ_DIR/${SAMPLE}_2.fastq"
  [[ -s "$READ1" && -s "$READ2" ]] || {
    echo "Missing paired FASTQ for $SAMPLE: $READ1 / $READ2" >&2
    exit 1
  }
  fastqc --threads "$THREADS" --outdir "$OUT" "$READ1" "$READ2"
done

echo "FastQC completed. Review the HTML reports in $OUT before alignment."
