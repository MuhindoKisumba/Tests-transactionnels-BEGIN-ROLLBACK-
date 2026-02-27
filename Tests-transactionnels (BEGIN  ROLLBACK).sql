/* =========================================================
    TESTS TRANSACTIONNELS STOCK & VENTE
   Compatible avec les triggers précédemment créés
========================================================= */

-----------------------------------------------------------
-- 1 INITIALISATION DES DONNÉES DE TEST
-----------------------------------------------------------
BEGIN;

INSERT INTO article (nom, prix, stock)
VALUES ('ORDINATEUR HP', 800, 10);

COMMIT;


-----------------------------------------------------------
-- 2 TEST VENTE VALIDE (DOIT PASSER)
-----------------------------------------------------------
BEGIN;

INSERT INTO vente (id_article, quantite)
VALUES (1, 2);

-- Vérification
SELECT id_article, stock FROM article WHERE id_article = 1;
SELECT * FROM stock_historique WHERE id_article = 1;

COMMIT;


-----------------------------------------------------------
-- 3 TEST VENTE AVEC STOCK INSUFFISANT (DOIT ÉCHOUER)
-----------------------------------------------------------
BEGIN;

INSERT INTO vente (id_article, quantite)
VALUES (1, 100);  -- Dépasse le stock

-- Si exception levée → transaction bloquée
ROLLBACK;

-- Vérification après rollback
SELECT id_article, stock FROM article WHERE id_article = 1;


-----------------------------------------------------------
-- 4 TEST ANNULATION DE VENTE (ROLLBACK MANUEL)
-----------------------------------------------------------
BEGIN;

INSERT INTO vente (id_article, quantite)
VALUES (1, 1);

-- Vérifier baisse stock
SELECT stock FROM article WHERE id_article = 1;

-- Annulation
ROLLBACK;

-- Vérifier que le stock revient à l’état initial
SELECT stock FROM article WHERE id_article = 1;


-----------------------------------------------------------
-- 5 TEST ENTRÉE STOCK + ANNULATION
-----------------------------------------------------------
BEGIN;

INSERT INTO entree_stock (id_article, quantite, fournisseur)
VALUES (1, 5, 'FOURNISSEUR TEST');

SELECT stock FROM article WHERE id_article = 1;

ROLLBACK;

-- Le stock ne doit pas changer
SELECT stock FROM article WHERE id_article = 1;


-----------------------------------------------------------
-- 6 TEST CORRECTION MANUELLE + ROLLBACK
-----------------------------------------------------------
BEGIN;

UPDATE article
SET stock = 50
WHERE id_article = 1;

SELECT stock FROM article WHERE id_article = 1;

ROLLBACK;

SELECT stock FROM article WHERE id_article = 1;


-----------------------------------------------------------
-- 7 AUDIT FINAL
-----------------------------------------------------------
SELECT * 
FROM stock_historique
ORDER BY date_mouvement DESC;

