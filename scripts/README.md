# Analysis scripts

## 1. Parse SnpEff annotations directly from VCF

Install dependency:

```r
install.packages("data.table")
```

Run:

```bash
Rscript scripts/01_parse_snpeff_vcf.R path/to/snpeff_annotated.vcf results/
```

This parses SnpEff `ANN=` entries from the VCF INFO field and writes `annotated_variants.tsv`, `Candidate_genes.csv`, `HIGH_gene_summary.csv`, `STOP_GAINED.csv`, and `STOP_GAINED_gene_summary.csv`.

## 2. Summarise an annotation-expanded CSV

```bash
Rscript scripts/01_summarise_snpeff.R data/annotated_variants.csv results/
```

This script expects an annotation-expanded CSV with at least `GeneID`, `Impact`, and `Effect` columns.

## Counting caveat

Both scripts count SnpEff annotation records per gene. Multiple transcript annotations for one genomic variant may contribute multiple records. Confirm this matches the dissertation's original counting convention before interpreting counts as unique genomic variants.

## Workflow command templates

See the [workflow folder](../workflow/) for FastQC, BWA-MEM2, SAMtools, Picard, GATK4, and SnpEff command templates. Set real input/reference paths and verify the reference assembly, sample design, tool versions, and SnpEff database before running. These templates have not yet been executed against the original data.
