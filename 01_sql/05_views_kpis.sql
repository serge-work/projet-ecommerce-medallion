/* ============================================================================
   Script  : 05_views_kpis.sql
   Projet  : DB_ECOMMERCE_BI (Architecture Médaillon - FakeStore API)
   Objet   : Création de la vue analytique gold.VW_KPIS_VENTES
   SGBD    : SQL Server / SSMS
   ============================================================================ */

USE DB_ECOMMERCE_BI;
GO

CREATE OR ALTER VIEW gold.VW_KPIS_VENTES
AS
SELECT
    fv.annee,
    fv.mois,
    dp.category                                                          AS categorie_produit,
    dc.city                                                              AS ville_client,
    COUNT(DISTINCT fv.cart_id)                                           AS nb_paniers,
    COUNT(DISTINCT fv.client_sk)                                         AS nb_clients_uniques,
    COUNT(DISTINCT fv.produit_sk)                                        AS nb_produits_vendus,
    SUM(fv.quantite)                                                     AS quantite_totale,
    SUM(fv.montant_ligne)                                                AS chiffre_affaires,
    CAST(
        SUM(fv.montant_ligne) / NULLIF(COUNT(DISTINCT fv.cart_id), 0)
        AS DECIMAL(18,2)
    )                                                                    AS panier_moyen,
    CAST(AVG(fv.prix_unitaire) AS DECIMAL(12,2))                         AS prix_unitaire_moyen
FROM gold.FAIT_VENTES fv
INNER JOIN gold.DIM_PRODUIT dp
    ON dp.produit_sk = fv.produit_sk
INNER JOIN gold.DIM_CLIENT dc
    ON dc.client_sk = fv.client_sk
GROUP BY
    fv.annee,
    fv.mois,
    dp.category,
    dc.city;
GO
