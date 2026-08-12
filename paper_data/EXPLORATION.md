# Exploration notes — SeqVerify paper data

Quick findings from the public supplements + SRA metadata (PRJNA1019637).

## 1. Example SeqVerify output (File S3) — sample `publish_PGP1_D4TR8G_redo`

This is the paper’s worked example (PGP1 with DDX4 + REC8-style reporters).

### Insertion sites
Strongest hit: **chr5:56,647,658** — `pHDR2_backbone`, 19 supporting reads, confidence **0.995**.

That matches the paper’s report of **HDR plasmid backbone integrated at the DDX4 target site** (DDX4 is on chr5). Other plasmid markers (`pX330-U6-Cas9`, `pCAGGSS-Dre`) appear only as singleton/low-count sites (likely noise).

### Contamination (Kraken)
Clean PGP1-like example kreport: overwhelmingly human; bacterial counts negligible.

File S2 contrasts:
| Sample | Finding |
|---|---|
| PGP1 (clean) | ~1 Mycoplasmataceae read — negative |
| PGP1_mycoplasma | **23,891 reads** *Mycoplasmopsis arginini* — matches paper |
| HEK293 (SRR18054575) | Heavy *Mesomycoplasma hyorhinis* + adenovirus signal |

### CNVs
Example output lists 12 duplications / 69 deletions at 100 kb bins. The **dup(12p)** phenotype is annotated on **SRR26182329** (parental Mycoplasma+ PGP1) in SRA metadata; the File S3 example sample is the edited D4TR8G line (not that parental).

### Variants
`seqverify_*_variants.tsv`: **26,972** rows (transcript-expanded), **1,628 HIGH** / **25,344 MODERATE**. Many HIGH calls are multi-transcript annotations of the same genomic site — filter by unique `CHR:COORD` before biological interpretation.

## 2. Plasmids (File S4 → `plasmids_fasta/`)

Converted GenBank → FASTA for SeqVerify `--untargeted`:

| Plasmid | Length |
|---|---|
| Knockin-DDX4-T2A-tdTomato-Rox-PGK-PuroTK-Rox | 11,010 bp |
| Knockin-REC8-T2A-mGreenLantern-Rox-PGK-PuroTK-Rox | 9,080 bp |
| Knockin-NANOS3-T2A-mVenus-PuroTK | 8,781 bp |
| Knockin-mGreenLantern-T2A-SYCP3 | 5,900 bp |
| DDX4 / REC8 / SYCP3 / NANOS3 sgRNA (pX330-style) | 8,487 bp each |

Combined file: `plasmids_fasta/all_paper_plasmids.fa`.

## 3. Oligos (File S5)

Genotyping primers for DDX4, REC8, SYCP3, NANOS3, NPM2 (see `supplements/File_S5_oligos/oligos.csv`).

## 4. Recommended exploration path

1. **Already done here:** browse File S3 outputs + Kraken contrasts + plasmid FASTAs.
2. **Download SRA** (`scripts/download_sra.sh`) — start with `SRR26182329` (Mycoplasma + 12p) or `SRR26182328` (DDX4 KI).
3. **Convert subset or full FASTQ** with `fasterq-dump`.
4. **Run SeqVerify** using paper plasmids as `--untargeted`.

Full WGS re-analysis needs tens of CPU-hours and >100 GB disk per sample (temp files).

## 5. Raw WGS spot-check (SRR26182329)

Downloaded SRA: **9.9 GB** (`paper_data/sra/SRR26182329/SRR26182329.sra`).

Sampled first **100,000** paired spots with `fastq-dump -X 100000 --split-files`:
- Illumina NovaSeq 6000, **150 bp × 2**
- Spot count (full run metadata): **108,370,398** (~32.5 Gbp)
- Instrument header example: `A00261:549:HN2LNDSX3:...`

Remaining runs continue downloading via background `prefetch` (SRR26182328 → 27 → 26).
