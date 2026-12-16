# Single-cell-endosymbionts_Project

Для анализа выбрать Trichoplax sp. H2 GSM7471618  GSM7471619   GSM7471620   (из Series GSE234601 https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE234601 ), у которого есть 2 типа эндосимбионтов:
Candidatus Grellia incantans (относится к порядку Rickettsiales): Обитает исключительно внутри волокнистых клеток (fibre cells) трихоплакса. Более того, она находится не просто в цитоплазме, а встроена в мембраны шероховатого эндоплазматического ретикулума (rER) хозяина 
Candidatus Ruthmannia eludens (относится к Margulisbacteria): Обитает исключительно внутри вентральных эпителиальных клеток (ventral epithelial cells), где находится в цитоплазматических вакуолях хозяина. https://pmc.ncbi.nlm.nih.gov/articles/PMC6784892/ 


Риды сырые картированы на геном  Trichoplax sp. H2  GCA_003344405.1_TrispH2_1.0 из статьи https://www.cell.com/cell/fulltext/S0092-8674(23)00917-0?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS0092867423009170%3Fshowall%3Dtrue . Не-картировавшиеся риды сохранены и те, которые картировались на геном Grellia incantans , сохранены. После они сопоставлены с основным набором картированных ридов по баркоду, то есть в этих клетках, возможно, есть эндосимбионт-бактерия, есть её мРНК.
Далее проанализировали  сам полученый датасет: сделали QC, удалили дуплеты, нормализовали, заскейлили, отобрали высоковариабельные гены, сделали PCA (PC=40), UMAP (n_pcs=33),  убрали батч-эффект Harmony (я вижу недокоррекию), Leiden и UMAP  построили, аннотация label transfer.

Показано обилие Candidatus Grellia incantans  UMI в клетках на кластерах
