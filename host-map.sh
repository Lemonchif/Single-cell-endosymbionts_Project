#!/bin/bash
# Скрипт для создания  референса Trichoplax H2 + симбионтов картирования
# Создаем  папку и переходим в нее
mkdir -p SC_RNA
cd SC_RNA


mkdir -p trichoplax_host_ref
cd trichoplax_host_ref
wget -q https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/003/344/405/GCA_003344405.1_TrispH2_1.0/GCA_003344405.1_TrispH2_1.0_genomic.fna.gz
wget -q https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/003/344/405/GCA_003344405.1_TrispH2_1.0/GCA_003344405.1_TrispH2_1.0_genomic.gtf.gz
gunzip -f *.gz

echo "Проверьте, что у вас есть cellranger! Нужна регистрация на сайте."
# 2. Создаем индекс Cell Ranger
cellranger mkref \
  --genome=TrH2_host_only \
  --fasta=GCA_003344405.1_TrispH2_1.0_genomic.fna \
  --genes=GCA_003344405.1_TrispH2_1.0_genomic.gtf \
  --nthreads=8

cd ..

mkdir -p FASTQ

# Проверяем, установлен ли fasterq-dump
if ! command -v fasterq-dump &> /dev/null; then
    echo "Ошибка: fasterq-dump не найден! Установите sra-tools"
    echo "conda install -c bioconda sra-tools"
    exit 1
fi

echo "Скачивание SRR24886422, SRR24886421, SRR24886420..."
fasterq-dump --split-files --threads 8 --outdir FASTQ SRR24886422 SRR24886421 SRR24886420
echo "FASTQ файлы загружены"

# Cell Ranger ожидает формат: <SampleName>_S1_L001_R1_001.fastq
for SRR in SRR24886422 SRR24886421 SRR24886420; do
    echo "Переименование файлов для $SRR..."
    mv FASTQ/${SRR}_1.fastq FASTQ/${SRR}_S1_L001_R1_001.fastq
    mv FASTQ/${SRR}_2.fastq FASTQ/${SRR}_S1_L001_R2_001.fastq
done

echo "Запуск Cell Ranger для хозяина"
# Список образцов для обработки
SAMPLES=(SRR24886422 SRR24886421 SRR24886420)

for SRR in "${SAMPLES[@]}"; do
    echo ""
    echo ">>> Обработка образца: $SRR"
    mkdir -p FASTQ_${SRR}
    cp FASTQ/${SRR}_S1_L001_R1_001.fastq FASTQ_${SRR}/
    cp FASTQ/${SRR}_S1_L001_R2_001.fastq FASTQ_${SRR}/
    
    # Запускаем cellranger count на отдельных батчах. --create-bam=true d vjtq dthcbb (11) - обязательный флаг
    cellranger count \
      --id=TrH2_${SRR} \
      --transcriptome="$(pwd)/trichoplax_host_ref/TrH2_host_only" \
      --fastqs="$(pwd)/FASTQ_${SRR}" \
      --sample=${SRR} \
      --create-bam=true \
      --force-cells=20000 \
      --localcores=8 \
      --localmem=14
    
    echo "Образец $SRR обработан. Результаты в: TrH2_${SRR}/outs/"
done

