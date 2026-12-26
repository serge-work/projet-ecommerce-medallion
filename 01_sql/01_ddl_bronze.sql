/* ============================================================================
   Script  : 01_ddl_bronze.sql
   Projet  : DB_ECOMMERCE_BI (Architecture Médaillon - FakeStore API)
   Objet   : Création des tables brutes JSON de la couche BRONZE
   SGBD    : SQL Server / SSMS
   ============================================================================ */

USE DB_ECOMMERCE_BI;
GO

IF OBJECT_ID(N'bronze.raw_products', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.raw_products (
        raw_id          BIGINT IDENTITY(1,1) NOT NULL,
        batch_id        NVARCHAR(64)         NOT NULL,
        source_url      NVARCHAR(500)        NOT NULL,
        payload_json    NVARCHAR(MAX)        NOT NULL,
        ingestion_date  DATETIME2(3)         NOT NULL
            CONSTRAINT DF_raw_products_ingestion_date DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_bronze_raw_products PRIMARY KEY CLUSTERED (raw_id),
        CONSTRAINT CK_raw_products_json CHECK (ISJSON(payload_json) = 1)
    );
END
GO

IF OBJECT_ID(N'bronze.raw_users', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.raw_users (
        raw_id          BIGINT IDENTITY(1,1) NOT NULL,
        batch_id        NVARCHAR(64)         NOT NULL,
        source_url      NVARCHAR(500)        NOT NULL,
        payload_json    NVARCHAR(MAX)        NOT NULL,
        ingestion_date  DATETIME2(3)         NOT NULL
            CONSTRAINT DF_raw_users_ingestion_date DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_bronze_raw_users PRIMARY KEY CLUSTERED (raw_id),
        CONSTRAINT CK_raw_users_json CHECK (ISJSON(payload_json) = 1)
    );
END
GO

IF OBJECT_ID(N'bronze.raw_carts', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.raw_carts (
        raw_id          BIGINT IDENTITY(1,1) NOT NULL,
        batch_id        NVARCHAR(64)         NOT NULL,
        source_url      NVARCHAR(500)        NOT NULL,
        payload_json    NVARCHAR(MAX)        NOT NULL,
        ingestion_date  DATETIME2(3)         NOT NULL
            CONSTRAINT DF_raw_carts_ingestion_date DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_bronze_raw_carts PRIMARY KEY CLUSTERED (raw_id),
        CONSTRAINT CK_raw_carts_json CHECK (ISJSON(payload_json) = 1)
    );
END
GO
