# Workflow methodology

## Reference and software in the original notes

- Reference: *Oryza sativa* IRGSP-1.0, Ensembl Plants release 60 top-level FASTA.
- BWA 0.7.19 using `bwa mem` (not BWA-MEM2).
- Java: OpenJDK 17.0.19.
- FastQC: 0.12.1.
- GATK: 4.6.2.0.
- SnpEff database argument: `Oryza_sativa`.
- Sequencing accessions: SRR15604639, SRR15604640, SRR15604641.

## Recorded analysis stages

1. FastQC on paired-end FASTQ files.
2. Reference indexing and sequence dictionary generation.
3. BWA-MEM alignment; SAM/BAM conversion, sorting, indexing, and mapping statistics.
4. GATK AddOrReplaceReadGroups and MarkDuplicates.
5. GATK HaplotypeCaller in GVCF mode, followed by CombineGVCFs and GenotypeGVCFs.
6. SNP and INDEL extraction with SelectVariants.
7. SNP hard filters: QD < 2.0, FS > 60.0, MQ < 40.0, SOR > 3.0, MQRankSum < -12.5, ReadPosRankSum < -8.0.
8. INDEL hard filters: QD < 2.0, FS > 200.0, SOR > 10.0.
9. PASS-only extraction and SnpEff annotation with `Oryza_sativa`.
10. R analysis of HIGH, STOP_GAINED, MISSENSE effects and genotype-specific variants across Pokkali, ISM, and IET.

## Reconciliation and interpretation notes

- One original CombineGVCFs command lists only SRR15604639 and SRR15604641, but the later VCF/R code contains three genotype columns (Pokkali, SRR15604640, SRR15604641). The reconstructed template includes all three and flags this for verification.
- The R comparison logic treats SRR15604640 as ISM and SRR15604641 as IET; confirm these labels against the original sample sheet.
- The original R code used a fixed 16-field split on ANN. A VCF record can contain multiple comma-separated transcript annotations; the revised parser expands all ANN records before summarizing.
- Counts distinguish annotation rows, unique genomic variants, and unique variant–gene–effect records. These are not interchangeable.
- The supplied IET Saltol candidate-variant CSV contains zero data rows. Regenerate the genotype-specific IET output and apply the correct Saltol target-region definition before interpretation.
- Confirm contig naming, reference FASTA/SnpEff database compatibility, and sample ploidy before rerunning.

## Supplied output inventory

- Candidate_genes.csv: 23,225 rows.
- HIGH_gene_summary.csv: 2,936 rows.
- STOP_GAINED.csv: 2,086 rows.
- STOP_GAINED_gene_summary.csv: 1,702 rows.
- IET_Saltol_candidate_variants.csv: zero data rows at inspection.
