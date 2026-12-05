"""
Pelle-panier pour regard (Ø 30 cm, 2 m d'eau) - version CadQuery.

Reconstruction du fichier OpenSCAD ../Source_OpenSCAD/pelle_panier_regard.scad
avec les mêmes paramètres, pour exporter un STEP à vraies surfaces (plans et
cylindres exacts), importable et modifiable dans Onshape, Fusion, FreeCAD...

Usage :  python pelle_panier_regard.py [sortie.step]
Unités : mm
"""
import math
import sys

import cadquery as cq

# ---------------- Paramètres (identiques au .scad) ----------------
# Panier
largeur = 145.8
profondeur = 116.64
hauteur = 54.675
haut_avant = 18.225
paroi = 3
fond_ep = 4
lame_long = 18.225
lame_bout = 2
# Drainage (motif "fentes")
fente_l = 8
nervure = 5
traverse = 6
marge = 10
# Douille de perche
perche_d = 22
jeu = 0.6
douille_long = 65
douille_ep = 4
angle_perche = 75
douille_vers_avant = True
vis_d = 5.5
# Contrôle
diam_regard = 300

# ---------------- Valeurs dérivées ----------------
R_out = perche_d / 2 + jeu / 2 + douille_ep
tilt = 90 - angle_perche
rot = tilt if douille_vers_avant else -tilt  # rotation autour de X (sens OpenSCAD)
t = math.radians(tilt)
if douille_vers_avant:
    socket_y = profondeur - paroi + R_out / math.cos(t) + hauteur * math.tan(t)
else:
    socket_y = profondeur - paroi + R_out - 1


def boite(x, y, z, dx, dy, dz):
    return cq.Workplane("XY").box(dx, dy, dz, centered=False).translate((x, y, z))


def profil_yz(points, ep, x0=0.0):
    """Polygone dans le plan (Y, Z), extrudé de ep le long de X à partir de x0."""
    return (cq.Workplane("YZ", origin=(x0, 0, 0)).polyline(points).close().extrude(ep))


def axe_douille(shape):
    """Place un objet construit le long de +Z dans le repère incliné de la douille."""
    return shape.rotate((0, 0, 0), (1, 0, 0), rot).translate((largeur / 2, socket_y, 0))


def pelle():
    # Fond avec biseau de lame (dessous plat)
    fond = boite(0, 0, 0, largeur, profondeur, fond_ep)
    biseau = profil_yz([(-1, lame_bout), (lame_long, fond_ep), (lame_long, fond_ep + 5), (-1, fond_ep + 5)],
                       largeur + 2, -1)
    corps = fond.cut(biseau)

    # Flancs et paroi arrière
    flanc_pts = [(0, 0), (profondeur, 0), (profondeur, hauteur), (lame_long, haut_avant), (0, fond_ep)]
    corps = corps.union(profil_yz(flanc_pts, paroi, 0))
    corps = corps.union(profil_yz(flanc_pts, paroi, largeur - paroi))
    corps = corps.union(boite(0, profondeur - paroi, 0, largeur, paroi, hauteur))

    # Douille (cylindre exact)
    douille = axe_douille(cq.Workplane("XY").circle(R_out).extrude(douille_long))
    corps = corps.union(douille)

    # Bloc plein entre la douille et la paroi arrière (équivalent du hull() OpenSCAD) :
    # section dans le plan (Y, Z) entre la paroi et l'axe de la douille, sur la largeur de la douille.
    s, c = math.sin(math.radians(rot)), math.cos(math.radians(rot))
    haut_axe = (socket_y - douille_long * s, douille_long * c)  # sommet de l'axe
    bloc_pts = [(profondeur - paroi, 0), (socket_y, 0), haut_axe, (profondeur - paroi, hauteur)]
    bloc = profil_yz(bloc_pts, 2 * R_out, largeur / 2 - R_out)
    corps = corps.union(bloc)

    # Fentes du fond
    y0 = lame_long + marge
    y1 = profondeur - paroi - marge
    ym = (y0 + y1) / 2
    pas = fente_l + nervure
    x = paroi + marge
    while x <= largeur - paroi - marge - fente_l + 1e-9:
        for a, b in [(y0, ym - traverse / 2), (ym + traverse / 2, y1)]:
            corps = corps.cut(boite(x, a, -1, fente_l, b - a, fond_ep + 2))
        x += pas

    # Fentes de la paroi arrière : même nombre de chaque côté de la douille, réparties régulièrement
    a = paroi + marge
    b = largeur / 2 - R_out - 4
    w = b - a
    n = math.floor((w + nervure) / (fente_l + nervure))
    ecart = (w - n * fente_l) / (n - 1) if n > 1 else 0
    for i in range(n):
        x = a + i * (fente_l + ecart) if n > 1 else a + (w - fente_l) / 2
        for xx in (x, largeur - x - fente_l):
            corps = corps.cut(boite(xx, profondeur - paroi - 1, fond_ep + marge,
                                    fente_l, paroi + 2, hauteur - fond_ep - 2 * marge))

    # Alésage de la douille et trous de boulons
    alesage = cq.Workplane("XY", origin=(0, 0, fond_ep)).circle((perche_d + jeu) / 2).extrude(douille_long)
    corps = corps.cut(axe_douille(alesage))
    for z in (douille_long * 0.4, douille_long * 0.8):
        trou = (cq.Workplane("YZ", origin=(-1.5 * R_out, 0, z)).circle(vis_d / 2).extrude(3 * R_out))
        corps = corps.cut(axe_douille(trou))

    # Rien sous z = 0
    corps = corps.cut(boite(-largeur, -profondeur, -100, 3 * largeur, 3 * profondeur, 100))
    return corps


if __name__ == "__main__":
    piece = pelle()
    bb = piece.val().BoundingBox()
    diag = math.hypot(largeur, bb.ymax)
    print(f"Volume {piece.val().Volume() / 1000:.1f} cm3, encombrement "
          f"{bb.xlen:.1f} x {bb.ylen:.1f} x {bb.zlen:.1f} mm, diagonale {diag:.1f} mm")
    assert diag < diam_regard - 10, "La pelle ne passe pas dans le regard"
    sortie = sys.argv[1] if len(sys.argv) > 1 else "pelle_panier_regard.step"
    cq.exporters.export(piece, sortie)
    print("STEP écrit :", sortie)
