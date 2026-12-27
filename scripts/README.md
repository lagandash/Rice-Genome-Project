# R analysis scripts

Install the R packages used in the original analysis:

```r
install.packages(c("data.table", "dplyr", "stringr", "tidyr"))
```

## 1. Global SnpEff summaries

```bash
Rscript scripts/01_parse_snpeff_vcf.R results results/variants/PASS_snps.ann.vcf results/variants/PASS_indels.ann.vcf
```

Expands all comma-separated SnpEff ANN transcript records and creates HIGH, STOP_GAINED, MISSENSE, gene summaries, and a combined candidate-gene table. Gene counts are based on unique genomic variant–gene–effect records, avoiding repeated transcript annotations for the same gene/variant/effect.

## 2. Pokkali / ISM / IET genotype comparison

```bash
Rscript scripts/02_pokkali_genotype_comparison.R results/variants/PASS_snps.ann.vcf results/pokkali
```

Requires sample columns named `Pokkali`, `SRR15604640`, and `SRR15604641`. Creates Pokkali-specific, ISM-specific, IET-specific, and shared genotype subsets, then extracts Pokkali-specific HIGH, STOP_GAINED, and MISSENSE annotations.

The second script reconstructs the comparison logic in the supplied notes. Confirm the sample labels and whether the original genotype comparison was intended to use SNPs only or SNPs plus INDELs.
