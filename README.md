# Rice Stress Genomics and Variant Analysis

## Project overview

Computational analysis of rice (*Oryza sativa*) genomic variation, focusing on Pokkali and comparison samples, variant filtering, SnpEff annotation, and candidate-gene prioritization in the context of stress adaptation.

## Reconstructed research setup

- Reference assembly: **Oryza sativa IRGSP-1.0**, Ensembl Plants release 60.
- Sequencing: Illumina paired-end.
- Accessions in the notes: SRR15604639 (Pokkali), SRR15604640 (ISM), SRR15604641 (IET).
- Alignment: BWA 0.7.19 `bwa mem`.
- Variant calling: GATK 4.6.2.0 HaplotypeCaller in GVCF mode.
- Annotation: SnpEff database `Oryza_sativa`.
- R analysis: data.table, dplyr, stringr, tidyr.

Sample-to-accession labels are reconstructed from the supplied command notes and genotype-comparison code; verify them against the original sample sheet before treating them as final.

## Workflow

1. FastQC raw-read quality assessment.
2. BWA-MEM paired-end alignment to IRGSP-1.0.
3. SAMtools sorting, indexing, and flagstat.
4. GATK read-group processing and MarkDuplicates.
5. GATK HaplotypeCaller GVCF generation and cohort genotyping.
6. SNP and INDEL separation and hard-filtering using the documented thresholds.
7. SnpEff annotation with `Oryza_sativa`.
8. R parsing of all ANN transcript records, unique variant/gene summaries, and genotype-specific comparisons for Pokkali, ISM, and IET.

## Repository layout

- `scripts/`: R scripts for annotation summaries and genotype comparisons.
- `workflow/`: alignment and GATK/SnpEff shell command templates.
- `docs/`: methodology, parameters, and reproducibility caveats.
- `data/` and `results/`: placeholders; do not commit large raw FASTQ/VCF files or reference-genome bundles.

## Reproduce

See [workflow README](workflow/README.md) and [scripts README](scripts/README.md). Run the shell templates only after confirming file paths and sample identity mapping.

## Result inventory supplied for review

- `Candidate_genes.csv`: 23,225 rows.
- `HIGH_gene_summary.csv`: 2,936 rows.
- `STOP_GAINED.csv`: 2,086 rows; 1,702 distinct GeneIDs in the supplied summary.
- `IET_Saltol_candidate_variants.csv`: zero data rows in the supplied file.

These are computational outputs, not experimental validation. Annotation rows, unique genomic variants, and unique variant–gene pairs are different counting units.

## Author

Laganjeet Dash · M.Sc. Bioinformatics  
[GitHub profile](https://github.com/lagandash)
