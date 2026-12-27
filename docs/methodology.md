# Methodology

## Reference and software recorded in the original notes

- Reference: *Oryza sativa* IRGSP-1.0, Ensembl Plants release 60 top-level FASTA.
- BWA 0.7.19 using `bwa mem` (not BWA-MEM2).
- Java: OpenJDK 17.0.19.
- FastQC: 0.12.1.
- GATK: 4.6.2.0.
- SnpEff database argument: `Oryza_sativa`.
- Sequencing accessions: SRR15604639, SRR15604640, SRR15604641.

## Analysis stages

1. FastQC on paired-end FASTQ files.
2. Reference indexing and sequence dictionary generation.
3. BWA-MEM alignment; SAM/BAM sorting, indexing, and mapping statistics.
4. GATK AddOrReplaceReadGroups and MarkDuplicates.
5. GATK HaplotypeCaller in GVCF mode, followed by CombineGVCFs and GenotypeGVCFs.
6. SNP and INDEL extraction.
7. SNP hard filters in the current script: QD < 2.0, FS > 60.0, MQ < 40.0, SOR > 3.0, MQRankSum < -12.5, ReadPosRankSum < -8.0.
8. INDEL hard filters in the current script: QD < 2.0, FS > 200.0, SOR > 10.0.
9. PASS-only extraction and SnpEff annotation with `Oryza_sativa`.
10. R analysis of HIGH, STOP_GAINED, and MISSENSE effects and genotype-specific comparisons.

## Reconciliation and interpretation notes

- One original CombineGVCFs command lists only SRR15604639 and SRR15604641, while later VCF/R code contains three genotype columns. The current template includes all three accessions; confirm cohort membership against the original sample sheet before running it.
- The current read-group/sample IDs are the accession IDs. The genotype comparison script maps SRR15604639 to Pokkali, SRR15604640 to ISM, and SRR15604641 to IET28784. Confirm this mapping against the original sample sheet and VCF header.
- The PPT-reported hard-filter criteria differ from the current shell script: the PPT lists no SOR filter and includes an INDEL ReadPosRankSum threshold. Do not treat the script outputs as an exact reproduction of PPT counts until original command logs or VCF FILTER annotations resolve this difference.
- The PPT reports 427 Pokkali-specific HIGH-impact genes in one section and 421 in a workflow figure. Resolve this using the underlying gene lists before reporting a single final count.
- The revised SnpEff parser expands comma-separated ANN transcript annotations before summarizing.
- Counts distinguish annotation rows, unique genomic variants, and unique variant-gene-effect records.
- The supplied IET Saltol candidate-variant CSV contained zero data rows at inspection. Regenerate and validate this output before biological interpretation.
- Confirm contig naming, reference FASTA/SnpEff database compatibility, genotype ploidy, and whether the annotated VCFs preserve the expected sample columns before rerunning.

## Reproducibility

Run the shell scripts in order from the repository root:

```bash
bash scripts/quality_control.sh
bash scripts/alignment.sh
bash scripts/variant_analysis.sh
```

Then run the R analysis scripts:

```bash
Rscript scripts/01_parse_snpeff_vcf.R results/annotation results/variants/PASS_snps.ann.vcf results/variants/PASS_indels.ann.vcf
Rscript scripts/02_pokkali_genotype_comparison.R results/variants/PASS_snps.ann.vcf results/pokkali
```

Confirm input paths, accession labels, sample names in the VCF header, and cohort membership before execution. These scripts have been reviewed and corrected for identified consistency issues, but they have not been validated by rerunning the complete analysis against the original raw data. Reported PPT results remain presentation-derived, not independently recalculated from raw data.
