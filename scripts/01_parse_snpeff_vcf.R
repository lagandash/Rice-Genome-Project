#!/usr/bin/env Rscript
# Parse SnpEff ANN annotations from a VCF and recreate gene summaries.
# Usage: Rscript scripts/01_parse_snpeff_vcf.R data/annotated.vcf results/
suppressPackageStartupMessages(library(data.table))
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1L) stop("Usage: Rscript <annotated.vcf> [output_dir]")
vcf_path <- args[[1]]
out_dir <- if (length(args) >= 2L) args[[2]] else "results"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
vcf <- fread(vcf_path, sep = "\t", header = TRUE, skip = "#CHROM",
             quote = "", fill = TRUE, data.table = TRUE)
required <- c("#CHROM", "POS", "REF", "ALT", "INFO")
missing <- setdiff(required, names(vcf))
if (length(missing)) stop("Missing VCF columns: ", paste(missing, collapse = ", "))
has_ann <- grepl("(^|;)ANN=", vcf[["INFO"]])
if (!any(has_ann)) stop("No SnpEff ANN= annotations found in INFO.")
ann_info <- data.table(CHROM = vcf[["#CHROM"]][has_ann],
                       POS = vcf[["POS"]][has_ann],
                       REF = vcf[["REF"]][has_ann],
                       ALT = vcf[["ALT"]][has_ann],
                       INFO = vcf[["INFO"]][has_ann])
ann_info[, ANN := vapply(strsplit(INFO, ";", fixed = TRUE), function(x) {\n  hit <- x[startsWith(x, "ANN=")]\n  if (length(hit)) sub("^ANN=", "", hit[[1]]) else NA_character_\n}, character(1))]
ann_long <- ann_info[, .(ANN = unlist(strsplit(ANN, ",", fixed = TRUE))),
                     by = .(CHROM, POS, REF, ALT)]
fields <- tstrsplit(ann_long[["ANN"]], "|", fixed = TRUE)
field_names <- c("Allele", "Effect", "Impact", "GeneName", "GeneID",
                 "FeatureType", "Transcript", "BioType", "Rank", "HGVS_c",
                 "HGVS_p", "cDNA_pos", "CDS_pos", "Protein_pos", "Distance", "Errors")
for (i in seq_along(field_names)) {
  ann_long[, (field_names[[i]]) := if (length(fields) >= i) fields[[i]] else NA_character_]
}
ann_long[, POS := as.integer(POS)]
ann_long <- ann_long[!is.na(GeneID) & nzchar(GeneID)]
fwrite(ann_long, file.path(out_dir, "annotated_variants.tsv"), sep = "\t")
gene_counts <- ann_long[, .(
  HIGH = sum(Impact == "HIGH", na.rm = TRUE),
  STOP_GAINED = sum(Effect == "stop_gained", na.rm = TRUE),
  MISSENSE = sum(Effect == "missense_variant", na.rm = TRUE)
), by = GeneID]
gene_counts <- gene_counts[HIGH > 0 | STOP_GAINED > 0 | MISSENSE > 0]
setorder(gene_counts, -HIGH, -STOP_GAINED, -MISSENSE, GeneID)
fwrite(gene_counts, file.path(out_dir, "Candidate_genes.csv"))
high_summary <- ann_long[Impact == "HIGH",
                         .(HIGH_variants = .N), by = GeneID][order(-HIGH_variants, GeneID)]
fwrite(high_summary, file.path(out_dir, "HIGH_gene_summary.csv"))
stop_gained <- ann_long[Effect == "stop_gained" & Impact == "HIGH"]
fwrite(stop_gained, file.path(out_dir, "STOP_GAINED.csv"))
stop_summary <- stop_gained[, .(STOP_variants = .N), by = GeneID][order(-STOP_variants, GeneID)]
fwrite(stop_summary, file.path(out_dir, "STOP_GAINED_gene_summary.csv"))
message("Annotation rows: ", nrow(ann_long))
message("Genes in candidate summary: ", nrow(gene_counts))
message("STOP_GAINED rows: ", nrow(stop_gained))
message("STOP_GAINED genes: ", nrow(stop_summary))
