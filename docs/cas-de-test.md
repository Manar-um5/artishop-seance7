
# Cas de test · Panier ArtiShop

Règles de Nadia (PO) : quantité de 1 au stock (tajine de Safi : 250 MAD, stock 12) ; livraison selon la ville (Rabat 35 MAD), offerte dès 1 000 MAD après remise ; RAMADAN20 retire 20 %.

| ID | Objectif / Description | Données | Résultat attendu |
| --- | --- | --- | --- |
| TC01 | Quantité, limite basse invalide | Quantité = 0, stock = 12 | Erreur : La quantité doit être un entier positif |
| TC02 | Quantité, limite basse valide | Quantité = 1, stock = 12 | Accepté |
| TC03 | Quantité, limite haute valide | Quantité = 12, stock = 12 | Accepté |
| TC04 | Quantité, limite haute invalide | Quantité = 13, stock = 12 | Erreur : Stock insuffisant |
| TC05 | Livraison payante sous 1 000 MAD | 2 tajines à 250 MAD, Rabat | 535 MAD |
| TC06 | Livraison offerte dès 1 000 MAD | 4 tajines à 250 MAD, Rabat | 1 000 MAD |
| TC07 | RAMADAN20 appliqué une seule fois | 2 tajines à 250 MAD, Rabat, RAMADAN20 × 2 | 435 MAD |
