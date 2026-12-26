/* ============================================================================
   Script  : 04_ddl_audit.sql
   Projet  : DB_ECOMMERCE_BI (Architecture Médaillon - FakeStore API)
   Objet   : Création de la table de suivi et d'audit des exécutions ETL
   SGBD    : SQL Server / SSMS
   ============================================================================ */

USE DB_ECOMMERCE_BI;
GO

IF OBJECT_ID(N'audit.etl_run_log', N'U') IS NULL
BEGIN
    CREATE TABLE audit.etl_run_log (
        log_id          BIGINT IDENTITY(1,1) NOT NULL,
        batch_id        NVARCHAR(64)         NOT NULL,
        job_name        NVARCHAR(150)        NOT NULL,
        layer_name      NVARCHAR(20)         NOT NULL,
        table_name      NVARCHAR(150)        NULL,
        status          NVARCHAR(20)         NOT NULL,
        rows_read       INT                  NOT NULL CONSTRAINT DF_etl_run_log_rows_read DEFAULT 0,
        rows_inserted   INT                  NOT NULL CONSTRAINT DF_etl_run_log_rows_inserted DEFAULT 0,
        rows_rejected   INT                  NOT NULL CONSTRAINT DF_etl_run_log_rows_rejected DEFAULT 0,
        start_time      DATETIME2(3)         NOT NULL CONSTRAINT DF_etl_run_log_start_time DEFAULT SYSUTCDATETIME(),
        end_time        DATETIME2(3)         NULL,
        error_message   NVARCHAR(MAX)        NULL,
        CONSTRAINT PK_audit_etl_run_log PRIMARY KEY CLUSTERED (log_id),
        CONSTRAINT CK_audit_etl_run_log_layer CHECK (layer_name IN (N'BRONZE', N'SILVER', N'GOLD', N'ORCHESTRATION')),
        CONSTRAINT CK_audit_etl_run_log_status CHECK (status IN (N'RUNNING', N'SUCCESS', N'WARNING', N'FAILED'))
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_etl_run_log_batch_id' AND object_id = OBJECT_ID(N'audit.etl_run_log'))
    CREATE NONCLUSTERED INDEX IX_etl_run_log_batch_id
        ON audit.etl_run_log (batch_id, start_time DESC);
GO
