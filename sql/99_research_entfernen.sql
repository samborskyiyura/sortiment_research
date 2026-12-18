/* Entfernt alle Objekte des Sortiment-Audits aus FFELD_TECDOC (Schema research). */
USE FFELD_TECDOC;
DECLARE @sql nvarchar(max) = N'';
SELECT @sql += N'DROP VIEW research.' + QUOTENAME(name) + N';' FROM sys.views WHERE schema_id = SCHEMA_ID('research');
SELECT @sql += N'DROP PROCEDURE research.' + QUOTENAME(name) + N';' FROM sys.procedures WHERE schema_id = SCHEMA_ID('research');
SELECT @sql += N'DROP TABLE research.' + QUOTENAME(name) + N';' FROM sys.tables WHERE schema_id = SCHEMA_ID('research');
EXEC (@sql);
IF SCHEMA_ID('research') IS NOT NULL DROP SCHEMA research;
