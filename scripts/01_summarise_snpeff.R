#!/usr/bin/env Rscript

# Summarise SnpEff-annotated rice variants.
# Input must be an annotation-expanded CSV with at least:
# GeneID, Impact, Effect
# Optional original variant columns are preserved in filtered outputs.

suppressPackageStartupMessages({
  library(data.table)
})

args <- commandArgs(trailingOnly = TRUE)
input_file <- if (length(args) >= 1) args[[1]] else "data/annotated_variants.csv"
output_dir <- if (length(args) >= 2) args[[2]] else "results"

if (!file.exists(input_file)) {
  stop(
    "Input file not found: ", input_file,
    "\nProvide an annotation-expanded CSV, e.g.:\n",
    "Rscript scripts/01_summarise_snpeff.R data/annotated_variants.csv results"
  )
}

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

variants <- fread(input_file, na.strings = c("", "NA", "."))
required <- c("GeneID", "Impact", "Effect")
missing_cols <- setdiff(required, names(variants))
if (length(missing_cols)) {
  stop("Missing required columns: ", paste(missing_cols, collapse = ", "))
}

variants[, GeneID := trimws(as.character(GeneID))]
variants[, Impact := toupper(trimws(as.character(Impact)))]
variants[, Effect := tolower(trimws(as.character(Effect)))]

variants <- variants[!is.na(GeneID) & nzchar(GeneID)]

# HIGH-impact rows and gene-level counts.
high_variants <- variants[Impact == "HIGH"]
high_gene_summary <- high_variants[
  , .(HIGH_variants = .N), by = GeneID
][order(-HIGH_variants, GeneID)]

# STOP_GAINED rows and gene-level counts.
stop_variants <- variants[Effect == "stop_gained"]
stop_gene_summary <- stop_variants[
  , .(STOP_variants = .N), by = GeneID
][order(-STOP_variants, GeneID)]

# Gene-level counts for the three annotation classes used in the project.
class_counts <- variants[
  Impact == "HIGH" | Effect %chin% c("stop_gained", "missense_variant"),
  .(
    HIGH = sum(Impact == "HIGH"),
    STOP_GAINED = sum(Effect == "stop_gained"),
    MISSENSE = sum(Effect == "missense_variant")
  ),
  by = GeneID
][order(-HIGH, -STOP_GAINED, -MISSENSE, GeneID)]

fwrite(high_variants, file.path(output_dir, "HIGH_variants.csv"))
fwrite(high_gene_summary, file.path(output_dir, "HIGH_gene_summary.csv"))
fwrite(stop_variants, file.path(output_dir, "STOP_GAINED.csv"))
fwrite(stop_gene_summary, file.path(output_dir, "STOP_GAINED_gene_summary.csv"))
fwrite(class_counts, file.path(output_dir, "Candidate_genes.csv"))

message("Analysis complete.")
message("Input rows with a GeneID: ", nrow(variants))
message("HIGH-impact annotation rows: ", nrow(high_variants))
message("STOP_GAINED annotation rows: ", nrow(stop_variants))
message("Genes in candidate summary: ", nrow(class_counts))
message("Outputs written to: ", normalizePath(output_dir))
