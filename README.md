# Rice Stress Genomics

A reproducible workflow for rice (*Oryza sativa*) variant analysis, SnpEff annotation, and candidate-gene prioritization, with a focus on Pokkali and comparison accessions.

## Workflow overview

1. **Quality control** — FastQC on paired-end Illumina reads.
2. **Alignment** — BWA-MEM alignment to the IRGSP-1.0 reference, followed by SAMtools and GATK BAM preprocessing.
3. **Variant analysis** — GATK HaplotypeCaller, cohort genotyping, SNP/INDEL filtering, and SnpEff annotation.
4. **Annotation summaries** — R scripts to summarize HIGH, STOP_GAINED, and MISSENSE effects.
5. **Genotype comparison** — Pokkali-specific, ISM-specific, IET-specific, and shared variant sets.

## Repository structure

```text
rice-stress-genomics/
├── README.md
├── notebooks/
│   └── rice_variant_analysis.ipynb
├── scripts/
│   ├── quality_control.sh
│   ├── alignment.sh
│   ├── variant_analysis.sh
│   ├── 01_parse_snpeff_vcf.R
│   └── 02_pokkali_genotype_comparison.R
├── results/
│   └── README.md
└── docs/
    └── methodology.md
```

The two R scripts are retained in `scripts/` because they contain the annotation parsing and genotype-comparison logic. The three shell scripts are the main execution steps.

## Research setup recorded in the original notes

- Reference: *Oryza sativa* IRGSP-1.0, Ensembl Plants release 60.
- BWA 0.7.19 using `bwa mem`.
- FastQC 0.12.1.
- GATK 4.6.2.0.
- SnpEff database argument: `Oryza_sativa`.
- Sequencing accessions: SRR15604639, SRR15604640, SRR15604641.

The original notes and later genotype-comparison code are not fully consistent about the three-sample cohort. The scripts currently include all three accessions, but confirm sample identities and cohort membership against the original sample sheet before running.

## Getting started

Place paired-end FASTQ files in `data/raw/` (or set `FASTQ_DIR`) using names such as `SRR15604639_1.fastq` and `SRR15604639_2.fastq`. Install FastQC, BWA, SAMtools, GATK, SnpEff, and R with the `data.table` package.

Run from the repository root:

```bash
bash scripts/quality_control.sh
bash scripts/alignment.sh
bash scripts/variant_analysis.sh
Rscript scripts/01_parse_snpeff_vcf.R results/annotation results/variants/PASS_snps.ann.vcf results/variants/PASS_indels.ann.vcf
Rscript scripts/02_pokkali_genotype_comparison.R results/variants/PASS_snps.ann.vcf results/pokkali
```

A guided notebook is available at [notebooks/rice_variant_analysis.ipynb](notebooks/rice_variant_analysis.ipynb).

## Data and results

Raw FASTQ files, reference genomes, BAMs, and large VCFs are not included. Keep bulky input and intermediate data out of Git unless there is a specific reason to publish them. See [results/README.md](results/README.md) for output locations and [docs/methodology.md](docs/methodology.md) for recorded filters and caveats.

The supplied result inventory previously reviewed included 23,225 rows in Candidate_genes.csv, 2,936 rows in HIGH_gene_summary.csv, and 2,086 rows in STOP_GAINED.csv. These are computational outputs, not experimental validation; counts depend on whether annotation rows, genomic variants, or variant-gene records are counted.

## Author

Laganjeet Dash · M.Sc. Bioinformatics  
[GitHub profile](https://github.com/lagandash)
