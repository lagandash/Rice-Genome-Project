#!/usr/bin/env Rscript
# Compare Pokkali, ISM, and IET genotypes in a multi-sample SnpEff-annotated VCF.
# Expected VCF sample columns: Pokkali, SRR15604640 (ISM), SRR15604641 (IET).
# Usage: Rscript scripts/02_pokkali_genotype_comparison.R PASS_snps.ann.vcf results/pokkali
suppressPackageStartupMessages(library(data.table))
args <- commandArgs(trailingOnly=TRUE)
if(length(args)<1L) stop("Usage: Rscript <annotated_multi_sample_vcf> [output_dir]")
vcf_path <- args[[1]]
out_dir <- if(length(args)>=2L) args[[2]] else "results/pokkali"
dir.create(out_dir,recursive=TRUE,showWarnings=FALSE)
vcf <- fread(vcf_path,sep="\t",header=TRUE,skip="#CHROM",quote="",fill=TRUE,data.table=TRUE)
samples <- c("Pokkali","SRR15604640","SRR15604641")
missing <- setdiff(samples,names(vcf))
if(length(missing)) stop("Missing genotype columns: ",paste(missing,collapse=", "))
required <- c("#CHROM","POS","REF","ALT","INFO")
if(length(setdiff(required,names(vcf)))) stop("VCF lacks required fixed fields.")
get_gt <- function(x) sub(":.*$","",as.character(x))
for(s in samples) vcf[,(paste0("GT_",s)):=get_gt(get(s))]
has_alt <- function(x) !is.na(x) & grepl("^([0-9]+[/|])([0-9]+)$",x) & grepl("[1-9]",x)
is_ref <- function(x) !is.na(x) & x %in% c("0/0","0|0")
p <- vcf[["GT_Pokkali"]]; ism <- vcf[["GT_SRR15604640"]]; iet <- vcf[["GT_SRR15604641"]]
pokkali <- vcf[has_alt(p)&is_ref(ism)&is_ref(iet)]
ism_only <- vcf[has_alt(ism)&is_ref(p)&is_ref(iet)]
iet_only <- vcf[has_alt(iet)&is_ref(p)&is_ref(ism)]
shared <- vcf[has_alt(p)&has_alt(ism)&has_alt(iet)]
fwrite(pokkali,file.path(out_dir,"Pokkali_specific_variants.tsv"),sep="\t")
fwrite(ism_only,file.path(out_dir,"ISM_specific_variants.tsv"),sep="\t")
fwrite(iet_only,file.path(out_dir,"IET_specific_variants.tsv"),sep="\t")
fwrite(shared,file.path(out_dir,"Shared_all3_variants.tsv"),sep="\t")
parse_ann <- function(d) {
 if(!nrow(d)) return(data.table())
 z <- data.table(CHROM=as.character(d[["#CHROM"]]),POS=d[["POS"]],
                 REF=d[["REF"]],ALT=d[["ALT"]],
                 ANN=vapply(strsplit(d[["INFO"]],";",fixed=TRUE),function(y){
                   h<-y[startsWith(y,"ANN=")]
                   if(length(h)) sub("^ANN=","",h[[1]]) else NA_character_
                 },character(1)))
 z <- z[!is.na(ANN)&nzchar(ANN)]
 if(!nrow(z)) return(data.table())
 z[,ANN:=strsplit(ANN,",",fixed=TRUE)]
 z <- z[,.(ANN=unlist(ANN)),by=.(CHROM,POS,REF,ALT)]
 f <- tstrsplit(z[["ANN"]],"|",fixed=TRUE,fill=NA_character_)
 nm <- c("Allele","Effect","Impact","GeneName","GeneID","FeatureType","Transcript",
         "BioType","Rank","HGVS_c","HGVS_p","cDNA_pos","CDS_pos","Protein_pos","Distance","Errors")
 for(i in seq_along(nm)) z[,(nm[[i]]):=if(length(f)>=i) f[[i]] else NA_character_]
 z[!is.na(GeneID)&nzchar(GeneID)]
}
p_ann <- parse_ann(pokkali)
high <- p_ann[Impact=="HIGH"]
stop <- p_ann[Effect=="stop_gained"]
missense <- p_ann[Effect=="missense_variant"]
fwrite(p_ann,file.path(out_dir,"Pokkali_specific_annotations.tsv"),sep="\t")
fwrite(high,file.path(out_dir,"HIGH_Pokkali.csv"))
fwrite(stop,file.path(out_dir,"STOP_GAINED_Pokkali.csv"))
fwrite(missense,file.path(out_dir,"MISSENSE_Pokkali.csv"))
fwrite(unique(high[,.(GeneID,GeneName)]),file.path(out_dir,"HIGH_Pokkali_genes.csv"))
fwrite(unique(stop[,.(GeneID,GeneName)]),file.path(out_dir,"STOP_GAINED_Pokkali_genes.csv"))
fwrite(unique(missense[,.(GeneID,GeneName)]),file.path(out_dir,"MISSENSE_Pokkali_genes.csv"))
summary <- data.table(
 comparison=c("Pokkali-specific","ISM-specific","IET-specific","Shared across all three",
              "Pokkali-specific HIGH annotations","Pokkali-specific STOP_GAINED annotations",
              "Pokkali-specific MISSENSE annotations"),
 records=c(nrow(pokkali),nrow(ism_only),nrow(iet_only),nrow(shared),
           nrow(high),nrow(stop),nrow(missense)))
fwrite(summary,file.path(out_dir,"genotype_comparison_summary.csv"))
print(summary)
