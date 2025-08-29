Converta vídeos .webm → .mp4 (H.264/AAC) usando apenas sh (POSIX).
Funciona Ubuntu (e afins) com ffmpeg instalado.

## ✨ O que o script faz

- Converte .webm (arquivo único ou todos da pasta) para .mp4 compatível (H.264 + AAC, yuv420p, +faststart).

- Mantém proporção e só reduz se a largura for maior que a definida (--width, padrão 1280).

- Força FPS (padrão 30) para melhor compatibilidade.

- Não sobrescreve: se video.mp4 existir, cria video_1.mp4, video_2.mp4…

- Não corta por padrão. Corta somente se você pedir (--status ou --maxdur).

## 📦 Requisitos

```sudo apt update && sudo apt install -y ffmpeg```

## 📥 Instalação

Coloque o script no projeto (ou numa pasta do seu PATH), dê permissão de execução:

- se ainda não existir o arquivo, crie (cole seu conteúdo) e então

 ``chmod +x cconvert2wa.sh``

Execute com sh (POSIX) ou diretamente se o arquivo estiver executável:

``sh cconvert2wa.sh --help``

- ou

``./cconvert2wa.sh --help``

## ▶️ Uso rápido

- Converter um arquivo (vídeo completo):

``sh cconvert2wa.sh "/caminho/para/seu_video.webm"``

- Converter todos os .webm de uma pasta (não recursivo):
``sh cconvert2wa.sh "/caminho/para/SuaPasta"``

- Status/Stories (corte automático para 30s):
``sh cconvert2wa.sh "/caminho/para/seu_video.webm" --status``

- Cortar duração máxima customizada. Ex.: renderizar 60s a partir de 10s

``sh cconvert2wa.sh "/caminho/para/seu_video.webm" --start 00:00:10 --maxdur 60``

Focar em tamanho menor (reduzir resolução + aumentar compressão). Máx. 1280px de largura + CRF 26 (mais compressão = arquivo menor)

``sh cconvert2wa.sh "/caminho/para/seu_video.webm" --width 1280 --crf 26``

## 🔧 Opções
Opção Descrição Padrão
--status Atalho que corta para 30s (ideal para Status/Stories) desativado
--maxdur SEG Define a duração máxima em segundos (ex.: 60) —
--start HH:MM:SS Inicia a partir de um tempo específico (ex.: 00:00:10) —
--crf N Qualidade H.264 (maior = mais compressão/menor arquivo) 23
--width W Largura máxima; mantém proporção (ex.: 1280, 854 ≈ 480p) 1280
--fps N Frames por segundo 30
--out DIR Diretório de saída (por padrão, mesmo do arquivo de entrada) —
-h, --help Mostra ajuda —

## 💡 Dicas de --width:
• 1920 ≈ 1080p • 1280 ≈ 720p • 854 ≈ 480p • 640 ≈ 360p

## 📁 Como o script decide o que processar

Se você passar uma pasta, ele converte todos os *.webm dessa pasta (não recursivo).

Se você passar um arquivo, ele converte só aquele arquivo.

## 🧪 Exemplos práticos

Pasta inteira → 720p, mais compacto

``sh cconvert2wa.sh "/Videos/Gravacoes" --width 1280 --crf 26``

Arquivo único → Status de 30s a partir de 5s

``sh cconvert2wa.sh "/Videos/captura.webm" --start 00:00:05 --status``

Arquivo único → sem cortes, 480p

``sh cconvert2wa.sh "/Videos/captura.webm" --width 854``

## 🩺 Solução de problemas

“O vídeo saiu com ~29–30s”
Você provavelmente usou --status (corta para 30s) ou --maxdur. Rode sem essas opções para exportar o vídeo completo.

“Diz que ffmpeg não foi encontrado”
Instale:

``sudo apt update && sudo apt install -y ffmpeg``

“Execução falhou com Permission denied”
Dê permissão de execução:

``chmod +x cconvert2wa.sh``

“O vídeo não abre no WhatsApp”
Garanta que você converteu para .mp4 (H.264/AAC). O script já força yuv420p e +faststart para compatibilidade.

“Caminho tem espaços e quebrou”
Envolva caminhos entre aspas:

``sh cconvert2wa.sh "/caminho/com espaço/arquivo.webm"``

📜 Licença

Uso livre. Inclua este README quando redistribuir o script.
