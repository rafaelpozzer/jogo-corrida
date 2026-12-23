"""Prepara o Milano 95 para o jogo. Uso: tools/preparar_carro.sh

Tira placas e emblemas, junta as peças por material, gira a frente para -Z no Godot,
põe a origem no chão entre os dois eixos e salva o .glb e as texturas.
"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

ORIGEM, DESTINO = sys.argv[sys.argv.index("--") + 1:][:2]
os.makedirs(DESTINO, exist_ok=True)

# Trecho do nome da peça -> (objeto final, material). O primeiro que combinar vale.
PECAS = [
    ("Numberplates", None),
    ("Badges", None),
    ("WheelStock_FL", ("Roda", "roda")),
    ("WheelStock", None),  # a mesma roda serve nas quatro posições
    ("Steering_Wheel", ("Volante", "interior")),
    ("Hood_", ("Carroceria", "capo")),
    ("Milano95_Bodymat", ("Carroceria", "pintura")),
    ("UCB_BOTTOM", ("Carroceria", "plastico")),
    ("interior", ("Carroceria", "interior")),
    ("Headlights_Glass", ("Lentes", "lente_dianteira")),
    ("Taillights_Glass", ("Lentes", "lente_traseira")),
    ("Brakelights", ("Luzes", "luz_freio")),
    ("Headlights", ("Luzes", "luz_farol")),
    ("Blinkers", ("Luzes", "luzes")),
    ("Reverse", ("Luzes", "luzes")),
    ("Glass", ("Vidros", "vidro")),
    ("Windshield", ("Vidros", "vidro")),
]
# Imagem original -> (arquivo, tamanho)
TEXTURAS = {
    0: ("plastico_cor", 1024), 1: ("plastico_orm", 1024), 3: ("interior_cor", 1024), 4: ("interior_orm", 1024),
    7: ("luzes_cor", 2048), 8: ("roda_cor", 1024), 9: ("roda_orm", 1024),
}
GIRO = Matrix.Rotation(math.pi / 2, 4, "Z")  # frente de +X para +Y (que vira -Z no Godot)


def destino_de(nome):
    for trecho, destino in PECAS:
        if trecho in nome:
            return destino
    raise SystemExit(f"Peça sem destino: {nome}")


def ler(objeto, m):
    """Triângulos com posição, normal e UV já no lugar final; corrige peças espelhadas."""
    malha = objeto.data
    malha.calc_loop_triangles()
    v = np.array([m @ p.co for p in malha.vertices], np.float64)
    nm = np.array(m.to_3x3().inverted().transposed())
    n = np.empty(len(malha.loops) * 3)
    malha.corner_normals.foreach_get("vector", n)
    n = n.reshape(-1, 3) @ nm.T
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    uv = np.empty(len(malha.loops) * 2)
    malha.uv_layers[0].uv.foreach_get("vector", uv)
    uv = uv.reshape(-1, 2)
    cantos = np.array([t.loops for t in malha.loop_triangles])
    vert = np.array([t.vertices for t in malha.loop_triangles])
    if m.to_3x3().determinant() < 0:
        cantos, vert = cantos[:, ::-1], vert[:, ::-1]
    return v, vert, n[cantos.ravel()], uv[cantos.ravel()]


def montar(nome, partes, m=Matrix.Identity(4)):
    """Junta as partes [(material, dados)] em um objeto; m leva do carro para o espaço do objeto."""
    vs, fs, ns, us, mats, indices, base = [], [], [], [], [], [], 0
    for material, (v, f, n, u) in partes:
        if material not in mats:
            mats.append(material)
        vs.append(v)
        fs.append(f + base)
        ns.append(n)
        us.append(u)
        indices += [mats.index(material)] * len(f)
        base += len(v)
    r = np.array(m.to_3x3())
    v = np.concatenate(vs) @ r.T + np.array(m.translation)
    malha = bpy.data.meshes.new(nome)
    malha.from_pydata(v.tolist(), [], np.concatenate(fs).tolist())
    malha.uv_layers.new(name="UVMap").uv.foreach_set("vector", np.concatenate(us).ravel())
    malha.polygons.foreach_set("material_index", indices)
    for x in mats:
        malha.materials.append(bpy.data.materials.get("_" + x) or bpy.data.materials.new("_" + x))
    malha.normals_split_custom_set((np.concatenate(ns) @ r.T).tolist())
    objeto = bpy.data.objects.new(nome, malha)
    objeto.matrix_world = m.inverted()
    bpy.context.scene.collection.objects.link(objeto)
    print(f"PECA {nome}: {len(malha.polygons)} triangulos, materiais {mats}")
    return objeto


def alisar_pneu(a):
    """Apaga as letras em relevo da lateral: cada anel do pneu recebe a mediana da própria cor."""
    lado = a.shape[0]
    y, x = np.mgrid[0:lado, 0:lado] / lado
    raio = np.hypot(x - 0.4055, y - 0.411)
    for r in np.arange(0.272, 0.385, 1.0 / lado):
        anel = (raio >= r) & (raio < r + 1.0 / lado)
        a[anel] = np.median(a[anel], axis=0)


def salvar_texturas(imagens):
    for i, (nome, lado) in TEXTURAS.items():
        im = imagens[i]
        im.colorspace_settings.name = "Non-Color"  # copia os números sem converter
        if im.size[0] != lado:
            im.scale(lado, lado)
        a = np.empty(lado * lado * 4, np.float32)
        im.pixels.foreach_get(a)
        a = a.reshape(lado, lado, 4)
        a[..., 3] = 1.0
        if nome.startswith("roda"):
            alisar_pneu(a)
        nova = bpy.data.images.new(nome, lado, lado, alpha=False)
        nova.colorspace_settings.name = "Non-Color"
        nova.pixels.foreach_set(a.ravel())
        nova.file_format = "PNG"
        nova.filepath_raw = f"{DESTINO}/{nome}.png"
        nova.save()


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=ORIGEM)
originais = [o for o in bpy.data.objects if o.type == "MESH"]
nos = list(bpy.data.objects)
imagens = sorted((i for i in bpy.data.images if i.size[0]), key=lambda i: int(i.name.split("_")[1].split(".")[0]))
assert len(imagens) == 13, [i.name for i in imagens]


def centro(objeto):
    p = np.array([objeto.matrix_world @ v.co for v in objeto.data.vertices])
    return (p.min(0) + p.max(0)) / 2


rodas = {s: centro(next(o for o in originais if "WheelStock_" + s in o.name)) for s in ("FL", "FR", "RL", "RR")}
meio = sum(rodas.values()) / 4
para_jogo = GIRO @ Matrix.Translation((-meio[0], -meio[1], 0))
print("MEDIDAS entre-eixos %.3f bitola %.3f altura do eixo %.3f" % (
    rodas["FL"][0] - rodas["RL"][0], rodas["FL"][1] - rodas["FR"][1], meio[2]))

grupos = {}
for o in originais:
    d = destino_de(o.name)
    if d:
        grupos.setdefault(d[0], []).append((d[1], ler(o, para_jogo @ o.matrix_world)))

finais = []
for nome, partes in grupos.items():
    m = Matrix.Identity(4)
    if nome == "Roda":
        m = Matrix.Translation(-(para_jogo @ Vector(rodas["FL"])))
    elif nome == "Volante":
        # Z local = eixo da coluna, apontando para o motorista.
        v = partes[0][1][0]
        c = (v.min(0) + v.max(0)) / 2
        eixo = Vector(np.linalg.svd(v - v.mean(0), full_matrices=False)[2][2])
        if eixo.y > 0:
            eixo = -eixo
        m = (Matrix.Translation(c) @ eixo.to_track_quat("Z", "Y").to_matrix().to_4x4()).inverted()
        print("VOLANTE centro", c.round(3), "eixo", tuple(round(k, 3) for k in eixo))
    finais.append(montar(nome, partes, m))

salvar_texturas(imagens)
for o in nos:
    bpy.data.objects.remove(o)
for m in list(bpy.data.materials):
    if m.name.startswith("_"):
        m.name = m.name[1:]
    else:
        bpy.data.materials.remove(m)
bpy.ops.export_scene.gltf(filepath=f"{DESTINO}/milano95.glb", export_format="GLB", export_image_format="NONE",
    export_animations=False, export_yup=True)
print("PRONTO", sum(len(o.data.polygons) for o in finais), "triangulos (uma roda)")
