# Rice Stress Genomics and Variant Analysis

## Project overview

This repository documents an NGS-based computational analysis of rice (*Oryza sativa*), focused on Pokkali rice, genomic variation, variant annotation, and candidate-gene prioritization in the context of stress adaptation.

The supplied materials include gene-level summaries and SnpEff-annotated STOP_GAINED records. The workflow is being reconstructed from available outputs; exact parameters will be added after checking the original analysis.

## Research objectives

- Assess sequencing-read quality.
- Align paired-end reads to a rice reference genome.
- Process alignment files and call variants.
- Annotate variants and summarize predicted effects.
- Prioritize candidate genes for further biological investigation.

## Data and samples

Research notes identify Pokkali rice and NCBI SRA accessions SRR15604639, SRR15604640, and SRR15604641. Confirm sample-to-accession mapping and reference assembly from original records before reproducing the analysis.

## Tools

FastQC, BWA-MEM2, SAMtools, Picard, GATK, SnpEff, R, data.table, Python, and Linux/Bash.

## Repository layout

- `scripts/`: R analysis script and documentation.
- `workflow/`: paired-end alignment command template.
- `docs/`: workflow methodology and reproducibility notes.
- `data/`: reserved for small, shareable metadata only.
- `results/`: reserved for selected, non-sensitive derived results.

Do not commit large raw FASTQ files or reference-genome bundles. Use accession links or documented download instructions instead.

## Current result inventory

The supplied files include 23,225 rows in `Candidate_genes.csv`, 2,936 rows in `HIGH_gene_summary.csv`, 2,086 HIGH-impact STOP_GAINED annotation rows across 1,702 genes in `STOP_GAINED.csv`, and a header-only `IET_Saltol_candidate_variants.csv` with zero data rows.

These are computational summaries, not experimentally validated findings. See [workflow methodology](docs/methodology.md) for caveats.

## Reproduce annotation summaries

```bash
Rscript scripts/01_parse_snpeff_vcf.R path/to/snpeff_annotated.vcf results/
```

See [scripts/README.md](scripts/README.md) for details.

## Author

Laganjeet Dash  
M.Sc. Bioinformatics  
[GitHub profile](https://github.com/lagandash)
