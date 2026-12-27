#!/usr/bin/env Rscript
# Small regression test for the repository's two R analysis scripts.
# Uses a synthetic three-sample VCF; no research data are required.

suppressPackageStartupMessages(library(data.table))

repo_root <- normalizePath(".", mustWork = TRUE)
vcf <- tempfile(fileext = ".vcf")
out1 <- tempfile("annotation_test_")
out2 <- tempfile("pokkali_test_")
dir.create(out1)
dir.create(out2)

ann_high <- paste(c("T", "stop_gained", "HIGH", "GeneA", "Os01g0000100",
                    "transcript", "transcript_1", "protein_coding", "1/1",
                    "c.1A>T", "p.Lys1Ter", "1", "1", "1", ".", ""), collapse = "|")
ann_missense <- paste(c("C", "missense_variant", "MODERATE", "GeneB", "Os01g0000200",
                        "transcript", "transcript_2", "protein_coding", "1/1",
                        "c.2G>C", "p.Gly1Ala", "2", "2", "1", ".", ""), collapse = "|")
ann_shared <- paste(c("A", "stop_lost", "HIGH", "GeneC", "Os01g0000300",
                      "transcript", "transcript_3", "protein_coding", "1/1",
                      "c.3T>A", "p.Ter1Lysext", "3", "3", "1", ".", ""), collapse = "|")

lines <- c(
  "##fileformat=VCFv4.2",
  "##FORMAT=<ID=GT,Number=1,Type=String,Description=\"Genotype\">",
  "#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\tSRR15604639\tSRR15604640\tSRR15604641",
  paste("1", 100, ".", "A", "T", 60, "PASS", paste0("ANN=", ann_high), "GT:DP", "1/1:20", "0/0:20", "0/0:20", sep="\t"),
  paste("1", 200, ".", "G", "C", 60, "PASS", paste0("ANN=", ann_missense), "GT:DP", "0/0:20", "1/1:20", "0/0:20", sep="\t"),
  paste("1", 300, ".", "T", "A", 60, "PASS", paste0("ANN=", ann_shared), "GT:DP", "1/1:20", "1/1:20", "1/1:20", sep="\t")
)
writeLines(lines, vcf)

run <- function(script, ...) {
  status <- system2("Rscript", c(script, ...))
  if (!identical(status, 0L)) stop("Script failed: ", script, " (exit ", status, ")")
}

run("scripts/01_parse_snpeff_vcf.R", out1, vcf)
run("scripts/02_pokkali_genotype_comparison.R", vcf, out2)

candidate <- fread(file.path(out1, "Candidate_genes.csv"))
stopifnot(all(c("Os01g0000100", "Os01g0000200", "Os01g0000300") %in% candidate$GeneID))

pokkali_specific <- fread(file.path(out2, "Pokkali_specific_variants.tsv"))
stopifnot(nrow(pokkali_specific) == 1L, pokkali_specific$POS[[1]] == 100L)

high_pokkali <- fread(file.path(out2, "HIGH_Pokkali.csv"))
stopifnot(nrow(high_pokkali) == 1L, high_pokkali$GeneID[[1]] == "Os01g0000100")

ism_specific <- fread(file.path(out2, "ISM_specific_variants.tsv"))
stopifnot(nrow(ism_specific) == 1L, ism_specific$POS[[1]] == 200L)

shared <- fread(file.path(out2, "Shared_all3_variants.tsv"))
stopifnot(nrow(shared) == 1L, shared$POS[[1]] == 300L)

cat("PASS: synthetic VCF parser and genotype-comparison regression tests.\n")
