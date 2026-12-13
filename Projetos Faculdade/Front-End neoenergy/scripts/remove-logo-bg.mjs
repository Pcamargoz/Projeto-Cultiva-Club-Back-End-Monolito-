// Remove o fundo navy do logo via flood-fill a partir dos 4 cantos.
// Mantém o emblema intacto (regiões internas não acessíveis pelos cantos).
// Saída: public/logo.png (transparente) — substitui o anterior.
// Mantém backup em public/logo-original.png.

import sharp from 'sharp';
import { copyFileSync, existsSync } from 'node:fs';

const ORIGINAL = 'public/logo-original.png';
const OUTPUT = 'public/logo.png';
// Threshold dual:
// - distância <= HARD: claramente fundo → alpha = 0 (totalmente transparente)
// - HARD < distância <= SOFT: borda anti-aliased → alpha proporcional
// - distância > SOFT: pertence ao logo → alpha = 255 (não toca)
const HARD = 22;
const SOFT = 55;

if (!existsSync(ORIGINAL)) {
  console.error(`Backup ${ORIGINAL} não encontrado. Aborte e copie o original primeiro.`);
  process.exit(1);
}

const img = sharp(ORIGINAL);
const { data, info } = await img
  .ensureAlpha()
  .raw()
  .toBuffer({ resolveWithObject: true });

const { width, height, channels } = info;
console.log(`Imagem: ${width}x${height}, ${channels} canais`);

// Amostra cor de fundo da média dos 4 cantos
const corners = [
  [0, 0],
  [width - 1, 0],
  [0, height - 1],
  [width - 1, height - 1],
];

let br = 0, bg = 0, bb = 0;
for (const [x, y] of corners) {
  const i = (y * width + x) * channels;
  br += data[i];
  bg += data[i + 1];
  bb += data[i + 2];
}
br = Math.round(br / 4);
bg = Math.round(bg / 4);
bb = Math.round(bb / 4);
console.log(`Cor de fundo detectada: rgb(${br}, ${bg}, ${bb})`);

// Flood-fill iterativo a partir dos cantos
const visited = new Uint8Array(width * height);
const queue = new Int32Array(width * height * 4); // x,y pares
let qTail = 0;

function enqueue(x, y) {
  if (x < 0 || x >= width || y < 0 || y >= height) return;
  const idx = y * width + x;
  if (visited[idx]) return;
  visited[idx] = 1;
  queue[qTail++] = idx;
}

for (const [x, y] of corners) enqueue(x, y);

let qHead = 0;
let fullyTransparent = 0;
let partialAlpha = 0;
while (qHead < qTail) {
  const idx = queue[qHead++];
  const x = idx % width;
  const y = Math.floor(idx / width);
  const i = idx * channels;

  const dr = data[i] - br;
  const dgg = data[i + 1] - bg;
  const db = data[i + 2] - bb;
  const dist = Math.sqrt(dr * dr + dgg * dgg + db * db);

  if (dist <= HARD) {
    // Claramente fundo: zera alpha e continua propagando
    data[i + 3] = 0;
    fullyTransparent++;
    enqueue(x + 1, y);
    enqueue(x - 1, y);
    enqueue(x, y + 1);
    enqueue(x, y - 1);
  } else if (dist <= SOFT) {
    // Borda anti-aliased: alpha proporcional (suave). Não propaga
    // para não morder o miolo do logo.
    const t = (dist - HARD) / (SOFT - HARD); // 0..1
    data[i + 3] = Math.round(255 * t);
    partialAlpha++;
  }
  // dist > SOFT: deixa o pixel como está (faz parte do logo)
}

const total = width * height;
console.log(`Totalmente transparentes: ${fullyTransparent} (${((fullyTransparent / total) * 100).toFixed(1)}%)`);
console.log(`Alpha parcial (borda):    ${partialAlpha} (${((partialAlpha / total) * 100).toFixed(1)}%)`);

await sharp(data, { raw: { width, height, channels } })
  .png({ compressionLevel: 9 })
  .toFile(OUTPUT);

console.log(`PNG transparente salvo em ${OUTPUT}`);
