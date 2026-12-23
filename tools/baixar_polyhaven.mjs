// Baixa do Poly Haven (CC0) os originais usados na pista, conferindo o tamanho e o MD5.
// Uso: node tools/baixar_polyhaven.mjs. Vai para arte/polyhaven/, que fica fora do git por ser grande.
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve, sep } from "node:path";

const TEXTURAS = ["asphalt_track", "leafy_grass"];
const MODELOS = ["fir_sapling_medium", "tree_small_02"];
const RAIZ = resolve("arte/polyhaven");
const opcoes = { headers: { "User-Agent": "asset-check/1.0" } };
const md5 = (b) => createHash("md5").update(b).digest("hex");

async function salvar(item, nome, arquivo) {
  const destino = resolve(RAIZ, item, nome);
  if (!destino.startsWith(RAIZ + sep)) throw Error("caminho estranho: " + nome);
  if (new URL(arquivo.url).hostname !== "dl.polyhaven.org") throw Error("endereço estranho: " + arquivo.url);
  if (existsSync(destino) && md5(readFileSync(destino)) === arquivo.md5) return;
  const dados = Buffer.from(await (await fetch(arquivo.url, opcoes)).arrayBuffer());
  if (md5(dados) !== arquivo.md5) throw Error("arquivo corrompido: " + nome);
  mkdirSync(dirname(destino), { recursive: true });
  writeFileSync(destino, dados);
  console.log(join(item, nome), (dados.length / 1e6).toFixed(1) + " MB");
}

const tarefas = [];
for (const item of [...TEXTURAS, ...MODELOS]) {
  const f = await (await fetch("https://api.polyhaven.com/files/" + item, opcoes)).json();
  if (TEXTURAS.includes(item)) {
    for (const mapa of ["Diffuse", "nor_gl", "Rough"]) {
      const a = f[mapa]["1k"].jpg;
      tarefas.push(salvar(item, a.url.split("/").pop(), a));
    }
  } else {
    const a = f.gltf["1k"].gltf;
    tarefas.push(salvar(item, a.url.split("/").pop(), a));
    for (const [nome, i] of Object.entries(a.include)) tarefas.push(salvar(item, nome, i));
  }
}
await Promise.all(tarefas);
