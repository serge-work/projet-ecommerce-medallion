/* ============================================================================
   Script  : 00_init_db_schemas.sql
   Projet  : DB_ECOMMERCE_BI (Architecture Médaillon - FakeStore API)
   Objet   : Création de la base de données et des schémas (bronze, silver, gold, audit)
   SGBD    : SQL Server / SSMS
   ============================================================================ */

USE master;
GO

IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = N'DB_ECOMMERCE_BI')
BEGIN
    CREATE DATABASE DB_ECOMMERCE_BI;
END
GO

USE DB_ECOMMERCE_BI;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'bronze')
    EXEC(N'CREATE SCHEMA bronze');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'silver')
    EXEC(N'CREATE SCHEMA silver');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'gold')
    EXEC(N'CREATE SCHEMA gold');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'audit')
    EXEC(N'CREATE SCHEMA audit');
GO
