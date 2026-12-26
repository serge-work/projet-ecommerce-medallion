/* ============================================================================
   Script  : 02_ddl_silver.sql
   Projet  : DB_ECOMMERCE_BI (Architecture Médaillon - FakeStore API)
   Objet   : Création des tables nettoyées et typées de la couche SILVER
   RGPD    : Le champ 'password' des utilisateurs est strictement exclu dès SILVER
   SGBD    : SQL Server / SSMS
   ============================================================================ */

USE DB_ECOMMERCE_BI;
GO

/* ----------------------------------------------------------------------------
   Table : silver.products
   ---------------------------------------------------------------------------- */
IF OBJECT_ID(N'silver.products', N'U') IS NULL
BEGIN
    CREATE TABLE silver.products (
        product_id      INT            NOT NULL,
        title           NVARCHAR(300)  NOT NULL,
        price           DECIMAL(12,2)  NOT NULL,
        description     NVARCHAR(MAX)  NULL,
        category        NVARCHAR(100)  NOT NULL,
        image_url       NVARCHAR(500)  NULL,
        rating_rate     DECIMAL(3,2)   NULL,
        rating_count    INT            NULL,
        batch_id        NVARCHAR(64)   NOT NULL,
        loaded_at       DATETIME2(3)   NOT NULL
            CONSTRAINT DF_silver_products_loaded_at DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_silver_products PRIMARY KEY CLUSTERED (product_id),
        CONSTRAINT CK_silver_products_price CHECK (price >= 0),
        CONSTRAINT CK_silver_products_rating_rate CHECK (rating_rate IS NULL OR (rating_rate >= 0 AND rating_rate <= 5)),
        CONSTRAINT CK_silver_products_rating_count CHECK (rating_count IS NULL OR rating_count >= 0)
    );
END
GO

/* ----------------------------------------------------------------------------
   Table : silver.users (sans colonne password - conformité RGPD)
   ---------------------------------------------------------------------------- */
IF OBJECT_ID(N'silver.users', N'U') IS NULL
BEGIN
    CREATE TABLE silver.users (
        user_id         INT            NOT NULL,
        email           NVARCHAR(255)  NOT NULL,
        username        NVARCHAR(100)  NOT NULL,
        first_name      NVARCHAR(100)  NULL,
        last_name       NVARCHAR(100)  NULL,
        phone           NVARCHAR(50)   NULL,
        city            NVARCHAR(120)  NULL,
        street          NVARCHAR(200)  NULL,
        street_number   NVARCHAR(30)   NULL,
        zipcode         NVARCHAR(30)   NULL,
        geo_lat         DECIMAL(9,6)   NULL,
        geo_long        DECIMAL(9,6)   NULL,
        batch_id        NVARCHAR(64)   NOT NULL,
        loaded_at       DATETIME2(3)   NOT NULL
            CONSTRAINT DF_silver_users_loaded_at DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_silver_users PRIMARY KEY CLUSTERED (user_id),
        CONSTRAINT UQ_silver_users_email UNIQUE (email),
        CONSTRAINT CK_silver_users_email CHECK (email LIKE N'%_@__%.__%')
    );
END
GO

/* ----------------------------------------------------------------------------
   Table : silver.cart_items
   ---------------------------------------------------------------------------- */
IF OBJECT_ID(N'silver.cart_items', N'U') IS NULL
BEGIN
    CREATE TABLE silver.cart_items (
        cart_id         INT            NOT NULL,
        user_id         INT            NOT NULL,
        product_id      INT            NOT NULL,
        cart_date       DATETIME2(0)   NOT NULL,
        quantity        INT            NOT NULL,
        batch_id        NVARCHAR(64)   NOT NULL,
        loaded_at       DATETIME2(3)   NOT NULL
            CONSTRAINT DF_silver_cart_items_loaded_at DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_silver_cart_items PRIMARY KEY CLUSTERED (cart_id, product_id),
        CONSTRAINT FK_silver_cart_items_user FOREIGN KEY (user_id)
            REFERENCES silver.users (user_id),
        CONSTRAINT FK_silver_cart_items_product FOREIGN KEY (product_id)
            REFERENCES silver.products (product_id),
        CONSTRAINT CK_silver_cart_items_quantity CHECK (quantity > 0)
    );
END
GO
