# Pelle-panier pour regard Ø 30 cm

Pelle-panier imprimable en 3D, montée sur une perche, pour retirer les déchets solides (blocs de savon durcis, etc.) au fond d'un regard de 2 m de profondeur rempli d'eau, avec une ouverture de 30 cm de diamètre.

![Aperçu](Apercus/apercu_rapide.png)

## Contenu du dossier
```
README.md
Apercus/apercu_rapide.png                         aperçu du modèle
Documentation/resume_projet_outil_regard.pdf      résumé du projet
Modeles_3D/Source_OpenSCAD/pelle_panier_regard.scad   source paramétrique OpenSCAD
Modeles_3D/STL_a_imprimer/pelle_panier_regard_rapide.stl  fichier à imprimer
Modeles_3D/Source_CadQuery/pelle_panier_regard.py         même pièce en CadQuery (génère le STEP)
Modeles_3D/STEP/pelle_panier_regard.step                  STEP à surfaces exactes (Onshape, Fusion, FreeCAD...)
```

## La pièce
- Panier ouvert à l'avant, lame biseautée (2 mm au bout), dessous plat qui glisse sur le fond.
- Fond et paroi arrière ajourés de fentes de 8 mm pour le drainage, avec une traverse centrale pour la rigidité.
- Douille pour manche Ø 22 mm (alésage 22,6 mm, soit 0,6 mm de jeu), inclinée à 75° par rapport au fond et penchée vers l'avant, au-dessus du panier : quand on tient la perche verticale, la lame se relève et le panier bascule vers l'arrière (paramètre `douille_vers_avant`). 2 trous pour boulons M5 inox.
- Pas d'anneau de corde de sécurité (retiré ; remettre `anneau = true` dans le .scad pour le rajouter). La corde peut passer dans une fente de la paroi arrière ou autour de la douille.

## Dimensions
- Panier 145,8 × 116,6 × 54,7 mm, parois 3 mm, fond 4 mm (trois réductions de 10 % par rapport au modèle d'origine de 200 × 160 × 75 mm, soit −27 %).
- Emprise au sol 145,8 × 160 mm (diagonale 216 mm, passe dans une ouverture de 300 mm).

## Temps d'impression estimés (PrusaSlicer, profil approchant une X1C, PETG, 4 périmètres)
| Couche 0.20 | Couche 0.28 | PETG |
|---|---|---|
| ~4 h | ~3 h | ~110 cm³ (~140 g) |

Valeurs extrapolées à partir de la version précédente (volume de la pièce −14 % à chaque réduction), pas encore recalculées dans un slicer. Elles seront différentes dans Bambu Studio.

## Avant d'imprimer, à mesurer / ajuster dans le fichier .scad
- `perche_d` : diamètre réel du manche (actuellement 22 mm). `jeu` (0,6 mm) règle le serrage.
- `angle_perche` : si le regard fait 30 cm sur toute la hauteur, la perche sera presque verticale (essayer 80-85).
- `fente_l` : largeur des fentes, doit rester plus petite que les plus petits morceaux à récupérer.
- Plateau d'imprimante : il faut au moins ~150 × 160 mm. Sinon réduire `largeur`.

Le fichier vérifie automatiquement que la pièce passe dans l'ouverture.

## Impression (suggestions, non testées)
- PETG (ou ASA). Éviter le PLA (fragile, vieillit mal dans l'eau).
- Fond sur le plateau, pas de support nécessaire en principe (douille à 15° de la verticale).
- 4-5 périmètres, 5 couches dessus/dessous, remplissage 40 % gyroïde ou plus.
- Attention : un remplissage fermé emprisonne de l'air et la pièce peut flotter. Soit remplissage 100 %, soit lester (plomb/boulons), soit accepter de la pousser au fond avec la perche.
- Fixer la perche avec des boulons M5 inox + écrous nylstop, et attacher la corde de sécurité dans une fente arrière ou autour de la douille.

## Fichier STEP (Onshape, Fusion, FreeCAD...)
`Modeles_3D/STEP/pelle_panier_regard.step` est généré par le script CadQuery, qui reprend les mêmes paramètres que le .scad (`python pelle_panier_regard.py sortie.step`, nécessite `pip install cadquery`). Plans et cylindres sont exacts. À l'import dans Onshape, on obtient un solide sans historique : modifiable en modélisation directe (déplacer/décaler des faces, congés), mais pas paramétrique.

Attention : le .scad et le script CadQuery sont deux sources séparées. Toute modification de paramètre doit être faite dans les deux, sinon le STL et le STEP ne correspondront plus.
