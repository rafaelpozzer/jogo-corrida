"""Transforma as árvores pesadas em fotos leves. Uso: tools/preparar_arvores.sh

Cada árvore é fotografada de dois lados, sem perspectiva: uma foto com a cor (e o recorte no alfa)
e outra com o relevo. As 8 fotos vão para um atlas de 4 colunas por 2 linhas.
"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

ORIGEM, DESTINO = sys.argv[sys.argv.index("--") + 1:][:2]
os.makedirs(DESTINO, exist_ok=True)
MODELOS = ["fir_sapling_medium", "tree_small_02"]
L, A = 512, 1024  # tamanho de cada foto; a altura da árvore ocupa a altura inteira
FOTO = os.path.join(bpy.app.tempdir, "foto.exr")


def material(relevo):
    """Troca o acabamento de todos os materiais por luz própria: cor com sombra de contato, ou relevo."""
    for m in bpy.data.materials:
        if not m.use_nodes:
            continue
        nos, fios = m.node_tree.nodes, m.node_tree.links
        saida = next((n for n in nos if n.type == "OUTPUT_MATERIAL"), None)
        base = next((n for n in nos if n.type == "BSDF_PRINCIPLED"), None)
        if saida is None or base is None:
            continue
        luz = nos.new("ShaderNodeEmission")
        if relevo:
            geo = nos.new("ShaderNodeNewGeometry")
            conta = nos.new("ShaderNodeVectorTransform")
            conta.vector_type, conta.convert_from, conta.convert_to = "NORMAL", "WORLD", "CAMERA"
            meio = nos.new("ShaderNodeVectorMath")
            meio.operation = "MULTIPLY_ADD"
            # No espaço da câmera do Blender o Z entra na tela; o relevo precisa dele saindo.
            meio.inputs[1].default_value = (0.5, 0.5, -0.5)
            meio.inputs[2].default_value = (0.5, 0.5, 0.5)
            fios.new(geo.outputs["Normal"], conta.inputs[0])
            fios.new(conta.outputs[0], meio.inputs[0])
            fios.new(meio.outputs[0], luz.inputs["Color"])
        else:
            sombra = nos.new("ShaderNodeAmbientOcclusion")
            sombra.inputs["Distance"].default_value = 0.9
            sombra.samples = 4
            clarear = nos.new("ShaderNodeMath")
            clarear.operation = "MULTIPLY_ADD"
            clarear.inputs[1].default_value, clarear.inputs[2].default_value = 0.75, 0.25
            fios.new(sombra.outputs["AO"], clarear.inputs[0])
            fios.new(clarear.outputs[0], luz.inputs["Strength"])
            if base.inputs["Base Color"].links:
                fios.new(base.inputs["Base Color"].links[0].from_socket, luz.inputs["Color"])
            else:
                luz.inputs["Color"].default_value = base.inputs["Base Color"].default_value
        fios.new(luz.outputs[0], saida.inputs["Surface"])


def fotografar():
    bpy.context.scene.render.filepath = FOTO
    bpy.ops.render.render(write_still=True)
    imagem = bpy.data.images.load(FOTO, check_existing=False)
    p = np.empty(L * A * 4, np.float32)
    imagem.pixels.foreach_get(p)
    bpy.data.images.remove(imagem)
    return p.reshape(A, L, 4)


def preencher(cor, alfa):
    """Espalha a cor das folhas para fora do recorte, para não aparecer borda escura."""
    niveis = [(cor * alfa[..., None], alfa)]
    while min(niveis[-1][1].shape) > 1:
        c, a = niveis[-1]
        h, l = a.shape
        niveis.append((c.reshape(h // 2, 2, l // 2, 2, 3).mean((1, 3)), a.reshape(h // 2, 2, l // 2, 2).mean((1, 3))))
    c, a = niveis[-1]
    acima = c / np.maximum(a[..., None], 1e-6)
    for c, a in reversed(niveis[:-1]):
        acima = acima.repeat(2, 0).repeat(2, 1)
        media = c / np.maximum(a[..., None], 1e-6)
        peso = np.clip(a * 4.0, 0, 1)[..., None]
        acima = media * peso + acima * (1 - peso)
    return acima


def salvar(nome, pixels):
    h, l, _ = pixels.shape
    imagem = bpy.data.images.new(nome, l, h, alpha=True)
    imagem.alpha_mode = "CHANNEL_PACKED"
    imagem.colorspace_settings.name = "Non-Color"
    imagem.pixels.foreach_set(np.clip(pixels, 0, 1).astype(np.float32).ravel())
    imagem.filepath_raw, imagem.file_format = os.path.join(DESTINO, nome + ".png"), "PNG"
    imagem.save()


def srgb(x):
    x = np.clip(x, 0, 1)
    return np.where(x <= 0.0031308, x * 12.92, 1.055 * x ** (1 / 2.4) - 0.055)


cores = np.zeros((A * 2, L * 4, 4), np.float32)
relevos = np.zeros((A * 2, L * 4, 4), np.float32)
coluna = 0
for modelo in MODELOS:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ORIGEM, modelo, modelo + "_1k.gltf"))
    cena = bpy.context.scene
    cena.render.engine = "CYCLES"
    cena.cycles.samples = 24
    cena.cycles.use_denoising = False
    cena.cycles.max_bounces = 0
    cena.render.use_persistent_data = True
    cena.render.film_transparent = True
    cena.render.resolution_x, cena.render.resolution_y = L, A
    cena.render.image_settings.file_format = "OPEN_EXR"
    cena.render.image_settings.color_mode = "RGBA"
    cena.view_settings.view_transform = "Raw"
    camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    camera.data.type = "ORTHO"
    camera.data.sensor_fit = "VERTICAL"
    cena.collection.objects.link(camera)
    cena.camera = camera
    arvores = sorted((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: o.name)
    medidas = {}
    for arvore in arvores:
        cantos = [arvore.matrix_world @ Vector(c) for c in arvore.bound_box]
        base = arvore.matrix_world.translation
        altura = max(c.z for c in cantos)
        raio = max(max(abs(c.x - base.x), abs(c.y - base.y)) for c in cantos)
        # Quem é mais larga que alta/2 define a escala pela largura.
        medidas[arvore] = (base.copy(), max(altura, raio * 4.0), altura)
    fotos = {}
    for relevo in (False, True):
        material(relevo)
        for arvore in arvores:
            for outra in arvores:
                outra.hide_render = outra is not arvore
            base, escala, _ = medidas[arvore]
            for lado in (0, 1):
                giro = Matrix.Rotation(math.radians(110) * lado, 4, "Z")
                camera.data.ortho_scale = escala
                camera.matrix_world = Matrix.Translation(base) @ giro @ Matrix.Translation((0, -30, escala / 2)) \
                    @ Matrix.Rotation(math.pi / 2, 4, "X")
                fotos[arvore, lado, relevo] = fotografar()
    for arvore in arvores:
        _, escala, altura = medidas[arvore]
        for lado in (0, 1):
            foto, rel = fotos[arvore, lado, False], fotos[arvore, lado, True]
            alfa = foto[..., 3]
            cor = preencher(foto[..., :3] / np.maximum(alfa[..., None], 1e-4), alfa)
            n = preencher(rel[..., :3] / np.maximum(rel[..., 3:], 1e-4), rel[..., 3]) * 2 - 1
            # Mistura com um volume arredondado: copa macia em vez de folhas cintilando.
            y, x = np.mgrid[0:A, 0:L]
            bola = np.stack([(x + 0.5) / L * 2 - 1, (y + 0.5) / A * 1.2 - 0.3, np.full((A, L), 0.75)], -1)
            n = n * 0.45 + bola * 0.8
            n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)
            fatia = (slice(lado * A, (lado + 1) * A), slice(coluna * L, (coluna + 1) * L))
            cores[fatia] = np.concatenate([srgb(cor), alfa[..., None]], -1)
            relevos[fatia] = np.concatenate([n * 0.5 + 0.5, np.ones((A, L, 1))], -1)
        print(f"ARVORE coluna {coluna} {arvore.name} quadro {escala:.2f} m, altura {altura:.2f} m")
        coluna += 1
salvar("arvores_cor", cores)
salvar("arvores_relevo", relevos)
print("PRONTO", DESTINO)
