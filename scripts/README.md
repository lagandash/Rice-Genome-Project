# Analysis scripts

## SnpEff annotation parser

Install dependency:

```r
install.packages("data.table")
```

Run:

```bash
Rscript scripts/01_parse_snpeff_vcf.R path/to/annotated.vcf results/
```

The script parses SnpEff `ANN=` entries from the VCF INFO field and writes annotated_variants.tsv, Candidate_genes.csv, HIGH_gene_summary.csv, STOP_GAINED.csv, and STOP_GAINED_gene_summary.csv.

**Counting caveat:** summaries count annotation records per gene. Multiple transcript annotations for one genomic variant may contribute multiple records. Confirm this matches the original dissertation counting method before interpreting counts as unique variants.

## Alignment template

`workflow/run_alignment_template.sh` demonstrates FastQC, BWA-MEM2, SAMtools, and Picard read-group processing. Set real input/reference paths before running. It has not been executed on the original data.

GATK and SnpEff commands remain pending confirmation of the exact reference assembly, tool versions, sample design, and SnpEff database used in the original analysis.
