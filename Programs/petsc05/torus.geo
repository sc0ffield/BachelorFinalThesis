SetFactory("OpenCASCADE");
Geometry.OCCBoundsUseStl = 1;

Mesh.ScalingFactor = 0.1;
Mesh.MeshSizeMin = 0.25;
Mesh.MeshSizeMax = 0.75;

R = 12; // radi principal del tor
r = 6;  // radi del tub del tor

Torus(1) = {0, 0, 0, R, r};

// Es parteix el volum del tor amb una caixa que ocupa tot el semiespai
// z <= 0, de manera que el tor queda dividit en dues meitats (z > 0 i
// z <= 0) que comparteixen una cara plana interna a z = 0.
d = R + r + 1;
Box(2) = {-d, -d, -d, 2*d, 2*d, d};
BooleanFragments{ Volume{1}; Delete; }{ Volume{2}; Delete; }

// Es descarta el tros sobrant de la caixa (fora del tor) quedant-nos
// només amb els dos volums que formen el tor original.
vol() = Volume In BoundingBox{-(R+r+0.5), -(R+r+0.5), -(R+r+0.5),
                                 R+r+0.5,    R+r+0.5,    R+r+0.5};

// S'elimina de manera recursiva el tros sobrant de la caixa (i tots els
// punts, corbes i superfícies que només pertanyien a ell), perquè no
// quedin entitats dins del model que no formin part del tor. Sense
// aquest pas, en obrir torus.geo amb la interfície grafica del gmsh es
// veurien els vuit punts de les cantonades de la caixa de tall.
allvol() = Volume In BoundingBox{-1000, -1000, -1000, 1000, 1000, 1000};
leftover() = {};
For i In {0:#allvol()-1}
  keep = 0;
  For j In {0:#vol()-1}
    If (allvol(i) == vol(j))
      keep = 1;
    EndIf
  EndFor
  If (!keep)
    leftover() += {allvol(i)};
  EndIf
EndFor
Recursive Delete { Volume{leftover()}; }

// De la frontera de cada volum es descarta la cara plana interna
// (z = 0, de gruix nul) i es classifica la cara corba restant segons
// si pertany a la part superior (z > 0) o inferior (z <= 0) del tor.
superior() = {};
inferior() = {};
For i In {0:#vol()-1}
  frontera[] = Boundary{ Volume{vol(i)}; };
  For j In {0:#frontera()-1}
    s = Fabs(frontera(j));
    bb[] = BoundingBox Surface{s};
    If (bb[5] - bb[2] > 1e-6)
      If (bb[2] >= -1e-6)
        superior() += {s};
      Else
        inferior() += {s};
      EndIf
    EndIf
  EndFor
EndFor

Physical Volume("Interior") = vol();
Physical Surface("FronteraSuperior") = superior();
Physical Surface("FronteraInferior") = inferior();
