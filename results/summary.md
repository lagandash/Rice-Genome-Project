# Project Results Summary

**Source:** project presentation, *Computational Approach for Multi-omics Discovery of Stress-Sensing Adaptive Regulators in Rice for Climate-Oriented Crop Engineering*.

**Status:** Values below are transcribed from the presentation. They are reported project results, not independently recalculated from the raw FASTQ/VCF files in this repository.

## 1. Dataset

| Variety | SRA accession | Reported trait | Sequencing platform |
|---|---|---|---|
| Pokkali | SRR15604639 | High salinity tolerant | Illumina NovaSeq 6000 |
| ISM | SRR15604640 | Salinity tolerant | Illumina NovaSeq 6000 |
| IET28784 | SRR15604641 | Salinity tolerant | Illumina NovaSeq 6000 |

## 2. Read quality control

| Variety | Reads per direction | Total bases | Reported quality grade |
|---|---:|---:|---:|
| Pokkali | 85,633,757 | 12.9 Gbp | 9.8/10 |
| ISM | 92,292,102 | 13.9 Gbp | 9.9/10 |
| IET28784 | 114,142,675 | 17.2 Gbp | 9.9/10 |

## 3. Alignment summary

| Metric | Pokkali | ISM | IET28784 |
|---|---:|---:|---:|
| Total reads | 174,599,169 | 188,405,058 | 233,102,560 |
| Overall mapped | 98.16% | 97.04% | 97.15% |
| Primary mapped | 98.13% | 96.97% | 97.09% |
| Properly paired | 92.31% | 90.59% | 91.07% |
| Singletons | 0.50% | 0.54% | 0.48% |

## 4. Variant discovery and filtering

The presentation reports:

- **6.72 million** total variants detected.
- **5.66 million SNPs** and **1.06 million INDELs**.
- Approximately **5.0 million** high-quality variants retained after filtering.

The reported hard-filter criteria were:

- **SNPs:** QD < 2.0, FS > 60.0, MQ < 40.0, MQRankSum < -12.5, ReadPosRankSum < -8.0.
- **INDELs:** QD < 2.0, FS > 200.0, ReadPosRankSum < -20.0.

Note: these presentation criteria differ from the earlier workflow notes/scripts, which also included SOR filters and used a different INDEL filter set. Resolve this against the actual GATK command history before treating either set as the definitive reproducible pipeline.

## 5. Functional annotation

SnpEff annotation of PASS SNPs and INDELs is reported to have identified:

| Annotation result | Reported count |
|---|---:|
| HIGH-impact SNPs | 3,956 |
| HIGH-impact INDELs | 18,594 |
| Total HIGH-impact variants | 22,550 |
| Genes carrying annotated variants | 45,315 |

Missense SNPs were also extracted for separate review.

## 6. Pokkali-specific prioritization

The presentation describes genotype comparison across Pokkali, ISM, and IET28784. Variants were considered Pokkali-specific when Pokkali carried an alternate genotype and both comparison varieties were homozygous reference. HIGH-impact annotations were then retained.

| Prioritization stage | Reported count |
|---|---:|
| HIGH-impact Pokkali-specific variants | 484 |
| Unique genes in the Pokkali-specific HIGH-impact set (reported in conclusion) | 427 |
| Pokkali-unique HIGH-impact genes after comparison with ISM and IET28784 | 421 |
| Final candidates within the Saltol interval | 2 |

The presentation also gives a workflow figure showing 421 unique genes and a conclusion stating 427 genes before comparison. These are retained as presented; verify the underlying gene lists to confirm the exact counts and definitions.

## 7. Saltol-region candidate genes

The presentation defines the Saltol interval as chromosome 1, 10,700,000–12,300,000 bp, and reports two prioritized candidates:

| Gene ID | Position | Variant | Predicted effect | Protein consequence |
|---|---|---|---|---|
| Os01g0298301 | Chr1: 10,932,691 | A>T | Stop-lost | p.Ter251Lysext*? |
| Os01g0318202 | Chr1: 12,092,292 | G>A | Stop-gained | p.Gln340* |

These are computationally prioritized candidate variants. Their effects on gene function and salinity tolerance require further validation.

## 8. Interpretation and reproducibility notes

1. These figures are transcribed from the project presentation and have not been independently recalculated from the original sequencing data in this repository.
2. The presentation reports 427 Pokkali-specific HIGH-impact genes in its conclusion, while its prioritization workflow reports 421 Pokkali-unique genes after comparison. Preserve the distinction until source tables are checked.
3. The presentation's hard-filter criteria are not identical to the earlier command notes used to construct `scripts/variant_analysis.sh`. Confirm the actual commands/logs and update the script to match the executed analysis.
4. Confirm that the sample names in the joint VCF correspond to Pokkali, ISM, and IET28784 before rerunning the genotype comparison.
5. The two Saltol-region genes are candidate findings from computational annotation, not experimentally validated salinity-tolerance genes.

## 9. Next validation steps

- Reconcile the final PASS VCFs and SnpEff annotations with the reported counts.
- Recompute unique variant, transcript annotation, and unique gene counts using documented counting rules.
- Verify the 427-to-421 gene comparison and inspect the two candidate records directly in the annotated VCF.
- Follow up with transcriptomic evidence, protein/structural analysis, and experimental validation where feasible.
