# SeqVerify paper data (Smela et al., Stem Cell Reports 2024)

Local workspace for the public data from:

> Smela MP, Pepe V, Lubbe S, Kiskinis E, Church GM. SeqVerify: An accessible analysis tool for cell line genomic integrity, contamination, and gene editing outcomes. *Stem Cell Reports*. 2024. doi:[10.1016/j.stemcr.2024.08.004](https://doi.org/10.1016/j.stemcr.2024.08.004)

## What is public

| Resource | Location | Notes |
|---|---|---|
| Raw WGS (PGP1-derived lines only) | NCBI SRA [PRJNA1019637](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1019637) | 4 runs, ~30–37 Gbp each |
| Code | [github.com/mpiersonsmela/seqverify](https://github.com/mpiersonsmela/seqverify) | Also this fork |
| Supplements (Files S1–S6) | Europe PMC API / article SI | Usage guide, Kraken reports, example SeqVerify output, plasmids, oligos, gels |
| HEK293 validation WGS | [SRR18054575](https://www.ncbi.nlm.nih.gov/sra/?term=SRR18054575) | Adenovirus + *Mesomycoplasma* demo in paper |

Other edited hiPSC lines from the paper are **not** public (donor privacy).

## Public SRA runs

| Run | Cell line | Karyotype (metadata) | Size |
|---|---|---|---|
| SRR26182329 | PGP1 (parental; Mycoplasma+) | 46XY dup(12p) | ~32.5 Gbp |
| SRR26182328 | PGP1_DDX4-tdTomato | 46XY | ~30.3 Gbp |
| SRR26182327 | PGP1_DDX4-tdTomato_REC8-mGreenLantern | 46XY | ~37.0 Gbp |
| SRR26182326 | PGP1_DDX4-tdTomato_SYCP3-mGreenLantern | 46XY | ~33.9 Gbp |

See `runs_summary.tsv` / `runs_summary.json`.

## Layout

```
paper_data/
  README.md
  runs_summary.tsv
  supplements/          # Files S1–S6 from Europe PMC
  plasmids_fasta/       # GenBank plasmids converted to FASTA for SeqVerify --untargeted
  sra/                  # prefetch output (large; not for git)
  scripts/download_sra.sh
  EXPLORATION.md        # findings from exploring SI + metadata
```

## Download SRA

Requires ~45 GB for all four `.sra` files (much more as FASTQ).

```bash
export PATH="/workspace/conda/sra/bin:$PATH"   # or: conda activate with sra-tools
bash paper_data/scripts/download_sra.sh
```

Convert one run to FASTQ (needs substantial disk):

```bash
fasterq-dump SRR26182328 -O paper_data/fastq -e 8 --split-files
pigz paper_data/fastq/SRR26182328_*.fastq
```

## Re-run SeqVerify on a paper sample

Example for the DDX4 knock-in line (after FASTQ conversion and `seqverify --download_defaults`):

```bash
seqverify \
  --output PGP1_DDX4 \
  --reads_1 paper_data/fastq/SRR26182328_1.fastq.gz \
  --reads_2 paper_data/fastq/SRR26182328_2.fastq.gz \
  --untargeted paper_data/plasmids_fasta/all_paper_plasmids.fa \
  --variant_calling seqverify_defaults/clinvar.vcf \
  --chain_file seqverify_defaults/chm13v2.0ToHg38.over.chain.gz \
  --kraken --database seqverify_defaults/k2_pluspfp_8gb \
  --threads 16 --use_mem2 --max_mem 32G
```
