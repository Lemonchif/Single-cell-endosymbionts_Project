#!/bin/bash
set -e


# Candidatus Grellia incantans (Assembly: GCA_009690945.1) Риккетсиям близка 	Candidatus Midichloriaceae 
wget -q https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/009/690/945/GCF_009690945.1_h2es_1.0/GCF_009690945.1_h2es_1.0_genomic.fna.gz
# wget -q https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/009/690/945/GCF_009690945.1_h2es_1.0/GCF_009690945.1_h2es_1.0_genomic.gff.gz
gunzip -f GCF_009690945.1_h2es_1.0_genomic.fna.gz
mv GCF_009690945.1_h2es_1.0_genomic.fna grellia.fa
# индексы для bowtie2
mkdir -p grellia_index
bowtie2-build --threads 4 grellia.fa grellia_index/grellia
echo "Загружены файлы генома Candidatus Grellia incantans. Индексация проведена."

SAMPLES=(SRR24886422 SRR24886421 SRR24886420)

for SRR in "${SAMPLES[@]}"; do
    echo "Картирование $SRR на Grellia (без промежуточных FASTQ)..."
    
    BAM_FILE="TrH2_${SRR}/outs/per_sample_outs/TrH2_${SRR}/sample_alignments.bam"
    OUT_DIR="TrH2_${SRR}/outs/per_sample_outs/TrH2_${SRR}"
    # -f 4: только unmapped риды
    # -T CB,UB: сохраняем теги баркода и UMI в заголовке
    # 2 рида
    
    bowtie2 \
        -x grellia_index/grellia \
        -1 <(samtools fastq -1 - -T CB,UB -f 4 "$BAM_FILE") \
        -2 <(samtools fastq -2 - -T CB,UB -f 4 "$BAM_FILE") \
        -S "${OUT_DIR}/grellia_aligned.sam" \
        --local \
        --very-sensitive \
        --no-unal \
        --threads 4
    
    # Конвертируем SAM в BAM и сортируем (только mapped риды)
    samtools view -b -F 4 "${OUT_DIR}/grellia_aligned.sam" | \
        samtools sort -o "${OUT_DIR}/grellia_mapped_sorted.bam" -
    
    echo "Выровнено ридов на Grellia:"
    samtools view -c "${OUT_DIR}/grellia_mapped_sorted.bam"
    
    # Удаляем SAM (он больше не нужен)
    rm -f "${OUT_DIR}/grellia_aligned.sam"
done

echo "Завершено"
