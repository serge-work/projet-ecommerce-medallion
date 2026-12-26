/* ============================================================================
   Script  : 03_ddl_gold.sql
   Projet  : DB_ECOMMERCE_BI (Architecture Médaillon - FakeStore API)
   Objet   : Création du schéma en étoile de la couche GOLD + index de performance
   SGBD    : SQL Server / SSMS
   ============================================================================ */

USE DB_ECOMMERCE_BI;
GO

/* ----------------------------------------------------------------------------
   Dimension : gold.DIM_PRODUIT
   ---------------------------------------------------------------------------- */
IF OBJECT_ID(N'gold.DIM_PRODUIT', N'U') IS NULL
BEGIN
    CREATE TABLE gold.DIM_PRODUIT (
        produit_sk      INT IDENTITY(1,1) NOT NULL,
        product_id      INT               NOT NULL,
        title           NVARCHAR(300)     NOT NULL,
        category        NVARCHAR(100)     NOT NULL,
        unit_price      DECIMAL(12,2)     NOT NULL,
        rating_rate     DECIMAL(3,2)      NULL,
        rating_count    INT               NULL,
        image_url       NVARCHAR(500)     NULL,
        batch_id        NVARCHAR(64)      NOT NULL,
        updated_at      DATETIME2(3)      NOT NULL
            CONSTRAINT DF_DIM_PRODUIT_updated_at DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_gold_DIM_PRODUIT PRIMARY KEY CLUSTERED (produit_sk),
        CONSTRAINT UQ_gold_DIM_PRODUIT_product_id UNIQUE (product_id),
        CONSTRAINT CK_gold_DIM_PRODUIT_price CHECK (unit_price >= 0)
    );
END
GO

/* ----------------------------------------------------------------------------
   Dimension : gold.DIM_CLIENT (sans password - conformité RGPD)
   ---------------------------------------------------------------------------- */
IF OBJECT_ID(N'gold.DIM_CLIENT', N'U') IS NULL
BEGIN
    CREATE TABLE gold.DIM_CLIENT (
        client_sk       INT IDENTITY(1,1) NOT NULL,
        user_id         INT               NOT NULL,
        full_name       NVARCHAR(201)     NULL,
        email           NVARCHAR(255)     NOT NULL,
        city            NVARCHAR(120)     NULL,
        zipcode         NVARCHAR(30)      NULL,
        batch_id        NVARCHAR(64)      NOT NULL,
        updated_at      DATETIME2(3)      NOT NULL
            CONSTRAINT DF_DIM_CLIENT_updated_at DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_gold_DIM_CLIENT PRIMARY KEY CLUSTERED (client_sk),
        CONSTRAINT UQ_gold_DIM_CLIENT_user_id UNIQUE (user_id)
    );
END
GO

/* ----------------------------------------------------------------------------
   Table de faits : gold.FAIT_VENTES
   ---------------------------------------------------------------------------- */
IF OBJECT_ID(N'gold.FAIT_VENTES', N'U') IS NULL
BEGIN
    CREATE TABLE gold.FAIT_VENTES (
        vente_sk        BIGINT IDENTITY(1,1) NOT NULL,
        cart_id         INT                  NOT NULL,
        produit_sk      INT                  NOT NULL,
        client_sk       INT                  NOT NULL,
        date_vente      DATE                 NOT NULL,
        annee           SMALLINT             NOT NULL,
        mois            TINYINT              NOT NULL,
        quantite        INT                  NOT NULL,
        prix_unitaire   DECIMAL(12,2)        NOT NULL,
        montant_ligne   AS (CONVERT(DECIMAL(18,2), quantite * prix_unitaire)) PERSISTED,
        batch_id        NVARCHAR(64)         NOT NULL,
        loaded_at       DATETIME2(3)         NOT NULL
            CONSTRAINT DF_FAIT_VENTES_loaded_at DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_gold_FAIT_VENTES PRIMARY KEY CLUSTERED (vente_sk),
        CONSTRAINT UQ_gold_FAIT_VENTES_cart_produit UNIQUE (cart_id, produit_sk),
        CONSTRAINT FK_gold_FAIT_VENTES_produit FOREIGN KEY (produit_sk)
            REFERENCES gold.DIM_PRODUIT (produit_sk),
        CONSTRAINT FK_gold_FAIT_VENTES_client FOREIGN KEY (client_sk)
            REFERENCES gold.DIM_CLIENT (client_sk),
        CONSTRAINT CK_gold_FAIT_VENTES_quantite CHECK (quantite > 0),
        CONSTRAINT CK_gold_FAIT_VENTES_prix CHECK (prix_unitaire >= 0),
        CONSTRAINT CK_gold_FAIT_VENTES_mois CHECK (mois BETWEEN 1 AND 12)
    );
END
GO

/* ----------------------------------------------------------------------------
   Index de performance
   ---------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_DIM_PRODUIT_category' AND object_id = OBJECT_ID(N'gold.DIM_PRODUIT'))
    CREATE NONCLUSTERED INDEX IX_DIM_PRODUIT_category
        ON gold.DIM_PRODUIT (category)
        INCLUDE (title, unit_price);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_DIM_CLIENT_city' AND object_id = OBJECT_ID(N'gold.DIM_CLIENT'))
    CREATE NONCLUSTERED INDEX IX_DIM_CLIENT_city
        ON gold.DIM_CLIENT (city);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_FAIT_VENTES_date_vente' AND object_id = OBJECT_ID(N'gold.FAIT_VENTES'))
    CREATE NONCLUSTERED INDEX IX_FAIT_VENTES_date_vente
        ON gold.FAIT_VENTES (date_vente)
        INCLUDE (produit_sk, client_sk, quantite, montant_ligne);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_FAIT_VENTES_produit_sk' AND object_id = OBJECT_ID(N'gold.FAIT_VENTES'))
    CREATE NONCLUSTERED INDEX IX_FAIT_VENTES_produit_sk
        ON gold.FAIT_VENTES (produit_sk)
        INCLUDE (date_vente, quantite, montant_ligne);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_FAIT_VENTES_client_sk' AND object_id = OBJECT_ID(N'gold.FAIT_VENTES'))
    CREATE NONCLUSTERED INDEX IX_FAIT_VENTES_client_sk
        ON gold.FAIT_VENTES (client_sk)
        INCLUDE (date_vente, quantite, montant_ligne);
GO
