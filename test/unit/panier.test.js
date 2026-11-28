// const { expect } = require("chai");
// const { calculerTotal } = require("../../src/panier");

// // Exemple du cours (slide « Premier test unitaire ArtiShop »).
// // Activité 4 : ajoutez un it par ligne de votre tableau de cas de test,
// // et placez le panier commun dans un beforeEach.
// describe("Panier – calculerTotal", () => {
//   it("applique RAMADAN20 (−20 %)", () => {
//     // Arrange : 2 tajines de Safi à 250 MAD
//     const tajines = { price: 250, quantity: 2 };
//     // Act
//     const total = calculerTotal([tajines], { ville: "Rabat", codes: ["RAMADAN20"] });
//     // Assert : 500 × 0,8 + 35
//     expect(total).to.equal(435);
//   });
// });

const { expect } = require("chai");
const { verifierQuantite, calculerTotal } = require("../../src/panier");

// Tests des quantités
describe("Panier – verifierQuantite", () => {

  const stock = 12;

  it("TC01 - refuse une quantité de 0", () => {
    expect(() => verifierQuantite(0, stock))
      .to.throw(RangeError, "La quantité doit être un entier positif");
  });

  it("TC02 - accepte une quantité de 1", () => {
    expect(() => verifierQuantite(1, stock))
      .to.not.throw();
  });

  it("TC03 - accepte une quantité de 12", () => {
    expect(() => verifierQuantite(12, stock))
      .to.not.throw();
  });

  it("TC04 - refuse une quantité de 13", () => {
    expect(() => verifierQuantite(13, stock))
      .to.throw(RangeError, "Stock insuffisant");
  });

});

// Tests du montant total
describe("Panier – calculerTotal", () => {

  let tajines;

  beforeEach(() => {
    tajines = { price: 250, quantity: 2 };
  });

  it("applique RAMADAN20 (−20 %)", () => {
    const total = calculerTotal([tajines], {
      ville: "Rabat",
      codes: ["RAMADAN20"]
    });

    expect(total).to.equal(435);
  });

  it("TC05 - livraison payante sous 1000 MAD", () => {
    const total = calculerTotal([tajines], {
      ville: "Rabat"
    });

    expect(total).to.equal(535);
  });

  it("TC06 - livraison offerte dès 1000 MAD", () => {
    tajines.quantity = 4;

    const total = calculerTotal([tajines], {
      ville: "Rabat"
    });

    expect(total).to.equal(1000);
  });

});
