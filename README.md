# Rice Genome Project

[![R script validation](https://github.com/lagandash/Rice-Genome-Project/actions/workflows/r-validation.yml/badge.svg)](https://github.com/lagandash/Rice-Genome-Project/actions/workflows/r-validation.yml)
[![GitHub repository](https://img.shields.io/badge/GitHub-Rice--Genome--Project-181717?logo=github)](https://github.com/lagandash/Rice-Genome-Project)

A bioinformatics workflow for **rice (*Oryza sativa*) whole-genome variant analysis and salinity-stress candidate-gene prioritization**, comparing Pokkali with ISM and IET28784.

## Project at a glance

- **Research focus:** computational discovery of candidate genetic variants associated with salinity tolerance.
- **Samples:** Pokkali (SRR15604639), ISM (SRR15604640), and IET28784 (SRR15604641).
- **Reference genome:** *O. sativa* IRGSP-1.0.
- **Core tools:** FastQC, BWA-MEM, SAMtools, GATK, SnpEff, R, and data.table.
- **Outputs:** QC/alignment summaries, annotated variant summaries, genotype-specific variant sets, and a shortlist of Saltol-region candidate genes.

## Workflow

1. **Read QC** — inspect paired-end Illumina reads with FastQC.
2. **Alignment** — map reads to IRGSP-1.0 using BWA-MEM; process and mark duplicates with SAMtools/GATK.
3. **Variant discovery** — call and genotype variants with GATK; apply SNP/INDEL filters.
4. **Functional annotation** — annotate variants with SnpEff and summarize consequences in R.
5. **Comparative prioritization** — compare Pokkali, ISM, and IET28784 genotypes to identify accession-specific and shared variants.
6. **Candidate review** — inspect HIGH-impact variants in the Saltol interval.

## Repository structure

```text
Rice-Genome-Project/
├── .github/workflows/       # Automated R regression test
├── docs/                    # Methods and reproducibility notes
├── notebooks/               # Guided analysis notebook
├── results/                 # Presentation-derived summaries and candidate table
├── scripts/                 # QC, alignment, variant and R analysis scripts
└── tests/                   # Synthetic VCF regression test
```

## Key project results

The project presentation reports:
- 6.72 million variants identified before final filtering (5.66 million SNPs and 1.06 million INDELs).
- Approximately 5.0 million high-quality variants after filtering.
- 22,550 HIGH-impact annotated variants reported across SNPs and INDELs.
- Two candidate genes in the reported Saltol interval shortlist.

See [results/summary.md](results/summary.md) for the reported metrics and [results/candidate_genes.csv](results/candidate_genes.csv) for the two candidate records.

> **Reproducibility note:** These numerical results were transcribed from the project presentation; they have not yet been independently regenerated from the original raw sequencing data. The methods document records unresolved differences in filtering criteria and candidate-gene counts. The GitHub Actions test validates the R scripts against a small synthetic VCF, not the complete biological pipeline.

## Getting started

### Requirements

FastQC, BWA, SAMtools, GATK, SnpEff, R, and the R package data.table.

Place paired-end FASTQ files under data/raw/ (or set FASTQ_DIR) using the expected naming convention, for example:

- SRR15604639_1.fastq and SRR15604639_2.fastq
- SRR15604640_1.fastq and SRR15604640_2.fastq
- SRR15604641_1.fastq and SRR15604641_2.fastq

Run commands from the repository root:

```bash
bash scripts/quality_control.sh
bash scripts/alignment.sh
bash scripts/variant_analysis.sh
```

The R analysis scripts expect annotated VCF inputs and output directories; see [docs/methodology.md](docs/methodology.md) for the recorded command-line usage and assumptions.

## Automated validation

A GitHub Actions workflow runs a synthetic three-sample VCF regression test when scripts, tests, or the workflow change. It checks annotation parsing and Pokkali/ISM/IET genotype comparisons.

[View workflow runs](https://github.com/lagandash/Rice-Genome-Project/actions).

## Data availability

Raw FASTQ files, reference genomes, BAM files, and large intermediate VCFs are not stored in this repository. This keeps the repository lightweight and avoids redistributing large external datasets.

## Author

**Laganjeet Dash**  
M.Sc. Bioinformatics  
[GitHub profile](https://github.com/lagandash)
