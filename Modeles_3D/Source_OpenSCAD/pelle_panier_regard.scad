// ============================================================
// Pelle-panier pour vider le fond d'un regard (Ø 30 cm, 2 m d'eau)
// A visser au bout d'une perche (manche à balai, tube alu, PVC...)
// Tout est paramétrique : modifiez les valeurs ci-dessous.
// Unités : mm
// ============================================================

/* [Panier] */
// Version réduite trois fois de 10 % (29/11, 04/12 et 05/12/2026), soit -27,1 % par rapport à l'original.
// Avant-dernière taille : largeur 162, profondeur 129.6, hauteur 60.75, haut_avant 20.25, lame_long 20.25.
// Taille d'origine : largeur 200, profondeur 160, hauteur 75, haut_avant 25, lame_long 25.
// Taille précédente : largeur 180, profondeur 144, hauteur 67.5, haut_avant 22.5, lame_long 22.5.
largeur      = 145.8;   // largeur (axe X) - limitée par le plateau d'impression
profondeur   = 116.64; // de la lame au fond du panier (axe Y)
hauteur      = 54.675; // hauteur de la paroi arrière
haut_avant   = 18.225; // hauteur des flancs côté lame
paroi        = 3;     // épaisseur des parois
fond_ep      = 4;     // épaisseur du fond
lame_long    = 18.225; // longueur du biseau de la lame avant
lame_bout    = 2;     // épaisseur au bout de la lame (ne pas descendre < 1.6)

/* [Drainage] */
motif        = "fentes"; // "fentes" (rapide à imprimer) ou "trous" (version 1)
fente_l      = 8;     // largeur des fentes (= plus petit morceau retenu)
nervure      = 5;     // largeur de matière entre deux fentes
traverse     = 6;     // barre transversale au milieu du fond (rigidité)
trou_d       = 8;     // diamètre des trous (plus petit que les morceaux à récupérer)
trou_pas     = 14;    // entraxe des trous
marge        = 10;    // bande pleine le long des parois

/* [Douille de perche] */
perche_d     = 22;    // diamètre extérieur du manche (mesuré : 22 mm). Ancienne valeur : 25
jeu          = 0.6;   // jeu d'emmanchement
douille_long = 65;
douille_ep   = 4;
angle_perche = 75;    // angle perche / fond (90 = perche verticale)
douille_vers_avant = true; // true : le haut de la douille penche au-dessus du panier, donc quand on tient
                           // la perche verticale, la lame se relève et le panier bascule vers l'arrière.
                           // false : ancienne version (la lame pique vers le bas).
vis_d        = 5.5;   // trous traversants pour vis/boulon M5 inox
eye_d        = 8;     // anneau pour une corde de sécurité
anneau       = false; // true = ajoute l'anneau de corde en haut de la paroi arrière (retiré le 05/12/2026)

/* [Contrôle] */
diam_regard  = 300;   // ouverture du regard

$fn = 48;

R_out = perche_d/2 + jeu/2 + douille_ep;
tilt  = 90 - angle_perche;
rot   = douille_vers_avant ? tilt : -tilt;   // rotation autour de X appliquée à la douille
// axe de la douille au pied, derrière la paroi arrière.
// Vers l'avant : on recule le pied pour que la douille ne déborde pas dans le panier sous le haut de la paroi.
socket_y = douille_vers_avant
  ? profondeur - paroi + R_out/cos(tilt) + hauteur*tan(tilt)
  : profondeur - paroi + R_out - 1;

// extrusion d'un profil (Y,Z) le long de X
module yz(h) rotate([90,0,90]) linear_extrude(h) children();

module flanc() yz(paroi) polygon([[0,0],[profondeur,0],[profondeur,hauteur],[lame_long,haut_avant],[0,fond_ep]]);

module douille_pleine() {
  translate([largeur/2, socket_y, 0]) rotate([rot,0,0]) cylinder(r=R_out, h=douille_long);
  // bloc plein qui relie la douille à la paroi arrière, sans déborder dans le panier
  intersection() {
    hull() {
      translate([largeur/2, socket_y, 0]) rotate([rot,0,0]) cylinder(r=R_out, h=douille_long);
      translate([largeur/2 - R_out, profondeur-paroi, 0]) cube([2*R_out, paroi, hauteur]);
    }
    translate([0, profondeur-paroi, 0]) cube([largeur, 3*R_out + douille_long, 2*douille_long]);
  }
}
module douille_creuse() {
  translate([largeur/2, socket_y, 0]) rotate([rot,0,0]) {
    translate([0,0,fond_ep]) cylinder(d=perche_d+jeu, h=douille_long);
    for (z=[douille_long*0.4, douille_long*0.8])
      translate([0,0,z]) rotate([0,90,0]) cylinder(d=vis_d, h=3*R_out, center=true);
  }
}
module renfort() {   // goussets entre douille et paroi arrière
  for (dx=[-1,1]) hull() {
    translate([largeur/2 + dx*(R_out-2) - 2, profondeur-paroi, 0]) cube([4, 1, hauteur*0.9]);
    translate([largeur/2 + dx*(R_out-2), socket_y, 0]) rotate([rot,0,0]) cylinder(d=4, h=douille_long*0.7);
  }
}

module trous_fond() {
  for (x=[paroi+marge : trou_pas : largeur-paroi-marge])
    for (y=[lame_long+marge : trou_pas : profondeur-paroi-marge])
      translate([x,y,-1]) cylinder(d=trou_d, h=fond_ep+2);
}
module trous_arriere() {
  for (x=[paroi+marge : trou_pas : largeur-paroi-marge])
    for (z=[fond_ep+marge : trou_pas : hauteur-marge])
      if (abs(x-largeur/2) > R_out+trou_d)   // pas de trous derrière la douille
        translate([x,profondeur+1,z]) rotate([90,0,0]) cylinder(d=trou_d, h=paroi+2);
}

// Fentes : de longues lignes droites s'impriment bien plus vite que des dizaines de petits trous ronds
module fentes_fond() {
  y0 = lame_long + marge;  y1 = profondeur - paroi - marge;  ym = (y0+y1)/2;
  pas = fente_l + nervure;
  for (x=[paroi+marge : pas : largeur-paroi-marge-fente_l])
    for (seg=[[y0, ym-traverse/2], [ym+traverse/2, y1]])
      translate([x, seg[0], -1]) cube([fente_l, seg[1]-seg[0], fond_ep+2]);
}
// Fentes de la paroi arrière : même nombre de chaque côté de la douille, réparties régulièrement
// sur toute la largeur disponible (symétrie par rapport au milieu).
module fentes_arriere() {
  a = paroi + marge;                  // début de la zone à gauche
  b = largeur/2 - R_out - 4;          // fin de la zone à gauche (avant la douille)
  w = b - a;
  n = floor((w + nervure) / (fente_l + nervure));   // nombre de fentes par côté, nervure mini respectée
  ecart = n > 1 ? (w - n*fente_l) / (n-1) : 0;       // nervure réelle, identique entre toutes les fentes
  if (n >= 1)
    for (i=[0:n-1]) {
      x = n > 1 ? a + i*(fente_l + ecart) : a + (w - fente_l)/2;
      for (xx=[x, largeur - x - fente_l])          // côté gauche et son miroir à droite
        translate([xx, profondeur-paroi-1, fond_ep+marge]) cube([fente_l, paroi+2, hauteur-fond_ep-2*marge]);
    }
}

module pelle() {
  difference() {
    union() {
      difference() {
        cube([largeur, profondeur, fond_ep]);
        // biseau sur le dessus : dessous plat qui glisse sur le sol, la lame passe sous les blocs
        translate([-1,0,0]) yz(largeur+2) polygon([[-1,lame_bout],[lame_long,fond_ep],[lame_long,fond_ep+5],[-1,fond_ep+5]]);
      }
      flanc();
      translate([largeur-paroi,0,0]) flanc();
      translate([0,profondeur-paroi,0]) cube([largeur,paroi,hauteur]);
      douille_pleine();
      renfort();
      // anneau de corde de sécurité, coin arrière gauche (désactivable avec le paramètre anneau)
      if (anneau) translate([paroi+eye_d, profondeur-paroi/2, hauteur]) rotate([90,0,0])
        difference(){ hull(){ cylinder(d=eye_d+8, h=paroi, center=true); translate([0,-eye_d,0]) cylinder(d=eye_d+8,h=paroi,center=true);} cylinder(d=eye_d,h=paroi+2,center=true); }
    }
    if (motif == "trous") { trous_fond(); trous_arriere(); }
    else { fentes_fond(); fentes_arriere(); }
    douille_creuse();
    translate([0,0,-50]) cube([largeur*3, profondeur*3, 100], center=true); // rien sous z=0
  }
}

pelle();

// Contrôle d'encombrement : diagonale de l'empreinte au sol vs ouverture
emprise_y = douille_vers_avant
  ? socket_y + R_out/cos(tilt)                                  // le pied de la douille est le point le plus en arrière
  : socket_y + R_out*cos(tilt) + douille_long*sin(tilt);      // le haut de la douille penche vers l'arrière
diag = sqrt(largeur*largeur + emprise_y*emprise_y);  // majorant prudent (la douille est etroite)
echo(str("Empreinte ", largeur, " x ", emprise_y, " mm, diagonale ", diag, " mm, ouverture ", diam_regard, " mm"));
assert(diag < diam_regard - 10, "La pelle ne passe pas dans le regard : réduire largeur ou profondeur");
