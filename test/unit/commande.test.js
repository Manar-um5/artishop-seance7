// const { expect } = require("chai");
// const sinon = require("sinon");
// const { passerCommande } = require("../../src/commande");

// // Activité 4, étape 3 : deux tests de passerCommande avec un stub Sinon
// //   1. paiement accepté → statut "PAYEE", débit du bon montant
// //   2. paiement refusé  → statut "REFUSEE"
// // Signature : passerCommande(lignes, { ville, codes }, paiement)
// describe("Commande – paiement simulé (stub)", () => {
//   // À vous !
// });

const { expect } = require("chai");
const sinon = require("sinon");
const { passerCommande } = require("../../src/commande");

describe("Commande – paiement simulé (stub)", () => {

  it("paiement accepté : statut PAYEE et débit du bon montant", async () => {

    // Arrange
    const lignes = [{ price: 250, quantity: 2 }];
    const options = { ville: "Rabat", codes: [] };

    const paiement = {
      debiter: sinon.stub().resolves({
        ok: true,
        id: "TX123"
      })
    };

    // Act
    const resultat = await passerCommande(lignes, options, paiement);

    // Assert
    expect(resultat.statut).to.equal("PAYEE");
    expect(resultat.total).to.equal(535);
    expect(resultat.transaction).to.equal("TX123");

    sinon.assert.calledOnceWithExactly(paiement.debiter, 535);
  });

  it("paiement refusé : statut REFUSEE", async () => {

    // Arrange
    const lignes = [{ price: 250, quantity: 2 }];
    const options = { ville: "Rabat", codes: [] };

    const paiement = {
      debiter: sinon.stub().resolves({
        ok: false
      })
    };

    // Act
    const resultat = await passerCommande(lignes, options, paiement);

    // Assert
    expect(resultat.statut).to.equal("REFUSEE");
    expect(resultat.total).to.equal(535);

    sinon.assert.calledOnceWithExactly(paiement.debiter, 535);
  });

});
