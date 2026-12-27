#!/usr/bin/env Rscript
# Reproduce gene-level summaries from one or more SnpEff-annotated VCFs.
# Usage:
# Rscript scripts/01_parse_snpeff_vcf.R results data/variants/PASS_snps.ann.vcf data/variants/PASS_indels.ann.vcf

suppressPackageStartupMessages(library(data.table))
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L) {
  stop("Usage: Rscript scripts/01_parse_snpeff_vcf.R <output_dir> <annotated_vcf> [more_vcfs...]")
}
out_dir <- args[[1]]
vcf_paths <- args[-1]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

read_snpeff_vcf <- function(path) {
  if (!file.exists(path)) stop("VCF not found: ", path)
  v <- fread(path, sep = "\t", header = TRUE, skip = "#CHROM",
             quote = "", fill = TRUE, data.table = TRUE)
  required <- c("#CHROM", "POS", "REF", "ALT", "INFO")
  missing <- setdiff(required, names(v))
  if (length(missing)) stop("Missing VCF fields in ", path, ": ", paste(missing, collapse = ", "))

  info <- v[["INFO"]]
  has_ann <- grepl("(^|;)ANN=", info)
  if (!any(has_ann)) {
    warning("No ANN= annotations found in ", path)
    return(NULL)
  }

  x <- data.table(
    CHROM = as.character(v[["#CHROM"]][has_ann]),
    POS = as.integer(v[["POS"]][has_ann]),
    REF = as.character(v[["REF"]][has_ann]),
    ALT = as.character(v[["ALT"]][has_ann]),
    INFO = info[has_ann]
  )
  x[, ANN := vapply(strsplit(INFO, ";", fixed = TRUE), function(z) {
    hit <- z[startsWith(z, "ANN=")]
    if (length(hit)) sub("^ANN=", "", hit[[1]]) else NA_character_
  }, character(1))]
  x <- x[!is.na(ANN) & nzchar(ANN)]
  x[, ANN := strsplit(ANN, ",", fixed = TRUE)]
  x <- x[, .(ANN = unlist(ANN)), by = .(CHROM, POS, REF, ALT)]
  if (!nrow(x)) return(NULL)

  fields <- tstrsplit(x[["ANN"]], "|", fixed = TRUE, fill = NA_character_)
  nm <- c("Allele", "Effect", "Impact", "GeneName", "GeneID",
          "FeatureType", "Transcript", "BioType", "Rank", "HGVS_c",
          "HGVS_p", "cDNA_pos", "CDS_pos", "Protein_pos", "Distance", "Errors")
  for (i in seq_along(nm)) {
    x[, (nm[[i]]) := if (length(fields) >= i) fields[[i]] else NA_character_]
  }
  x[, SourceVCF := basename(path)]
  x[, GeneID := trimws(as.character(GeneID))]
  x <- x[!is.na(GeneID) & nzchar(GeneID)]
  x
}

annotation_list <- lapply(vcf_paths, read_snpeff_vcf)
ann <- rbindlist(annotation_list, use.names = TRUE, fill = TRUE)
if (!nrow(ann)) stop("No usable SnpEff gene annotations found.")
fwrite(ann, file.path(out_dir, "annotated_variants_long.tsv"), sep = "\t")

# Count unique genomic variant + gene combinations, avoiding transcript duplicates.
variant_gene <- unique(ann, by = c("CHROM", "POS", "REF", "ALT", "GeneID", "Effect", "Impact"))
high <- variant_gene[Impact == "HIGH"]
stop_gained <- variant_gene[Effect == "stop_gained"]
missense <- variant_gene[Effect == "missense_variant"]

high_gene <- high[, .(HIGH = uniqueN(paste(CHROM, POS, REF, ALT))), by = GeneID]
stop_gene <- stop_gained[, .(STOP_GAINED = uniqueN(paste(CHROM, POS, REF, ALT))), by = GeneID]
missense_gene <- missense[, .(MISSENSE = uniqueN(paste(CHROM, POS, REF, ALT))), by = GeneID]

candidate_genes <- Reduce(function(a, b) merge(a, b, by = "GeneID", all = TRUE),
                          list(high_gene, stop_gene, missense_gene))
for (col in c("HIGH", "STOP_GAINED", "MISSENSE")) {
  set(candidate_genes, which(is.na(candidate_genes[[col]])), col, 0L)
}
setorder(candidate_genes, -STOP_GAINED, -HIGH, -MISSENSE, GeneID)

fwrite(high, file.path(out_dir, "HIGH_variants.csv"))
fwrite(high_gene[order(-HIGH, GeneID)], file.path(out_dir, "HIGH_gene_summary.csv"))
fwrite(stop_gained, file.path(out_dir, "STOP_GAINED.csv"))
fwrite(stop_gene[order(-STOP_GAINED, GeneID)], file.path(out_dir, "STOP_GAINED_gene_summary.csv"))
fwrite(missense, file.path(out_dir, "MISSENSE.csv"))
fwrite(missense_gene[order(-MISSENSE, GeneID)], file.path(out_dir, "MISSENSE_gene_summary.csv"))
fwrite(candidate_genes, file.path(out_dir, "Candidate_genes.csv"))

message("Annotation records: ", nrow(ann))
message("Unique variant-gene-effect records: ", nrow(variant_gene))
message("HIGH variant-gene records: ", nrow(high))
message("STOP_GAINED variant-gene records: ", nrow(stop_gained))
message("MISSENSE variant-gene records: ", nrow(missense))
message("Candidate genes: ", nrow(candidate_genes))
