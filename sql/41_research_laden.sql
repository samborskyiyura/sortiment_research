/* CSV eines Scans laden. ENTWURF. Pfad anpassen (Ordner muss für den SQL-Server-Dienst lesbar sein).
   CSV: UTF-8, Komma, Kopfzeile, Felder in Anführungszeichen bei Bedarf -> FORMAT='CSV', CODEPAGE='65001'. */
SET XACT_ABORT ON;
DECLARE @dir nvarchar(400) = N'\\SERVER\Share\sortiment_research\data\miessler\2026-12-17_kompressor\';
DECLARE @scan nvarchar(60) = N'2026-12-17_kompressor';
DECLARE @sql nvarchar(max);

BEGIN TRAN;
DELETE research.ArticleCriterion WHERE ScanId = @scan;
DELETE research.ArticleLinkage   WHERE ScanId = @scan;
DELETE research.ArticleReference WHERE ScanId = @scan;
DELETE research.Article          WHERE ScanId = @scan;
DELETE research.Scan             WHERE ScanId = @scan;

SET @sql = N'BULK INSERT research.Scan FROM ''' + @dir + N'scan.csv'' WITH (FORMAT=''CSV'', CODEPAGE=''65001'', FIRSTROW=2, KEEPNULLS);'; -- Spalte LoadedAt hat Default
-- Für Tabellen mit berechneter/zusätzlicher Spalte über Staging laden:
IF OBJECT_ID('tempdb..#ref') IS NOT NULL DROP TABLE #ref;
CREATE TABLE #ref (ReferenceId nvarchar(40), Source nvarchar(20), ArticleNo nvarchar(40), RefClass nvarchar(7), Number nvarchar(60),
                   NumberNorm nvarchar(60), SortNo int, RefSource nvarchar(30), ScanId nvarchar(60));
SET @sql = N'BULK INSERT #ref FROM ''' + @dir + N'article_reference.csv'' WITH (FORMAT=''CSV'', CODEPAGE=''65001'', FIRSTROW=2);';
EXEC (@sql);
INSERT research.ArticleReference (ReferenceId, Source, ArticleNo, RefClass, Number, NumberNormCsv, SortNo, RefSource, ScanId)
SELECT ReferenceId, Source, ArticleNo, NULLIF(RefClass, N''), Number, NumberNorm, SortNo, RefSource, ScanId FROM #ref;

SET @sql = N'BULK INSERT research.Article FROM ''' + @dir + N'article.csv'' WITH (FORMAT=''CSV'', CODEPAGE=''65001'', FIRSTROW=2);'; EXEC (@sql);
SET @sql = N'BULK INSERT research.ArticleLinkage FROM ''' + @dir + N'article_linkage.csv'' WITH (FORMAT=''CSV'', CODEPAGE=''65001'', FIRSTROW=2);'; EXEC (@sql);
SET @sql = N'BULK INSERT research.ArticleCriterion FROM ''' + @dir + N'article_criterion.csv'' WITH (FORMAT=''CSV'', CODEPAGE=''65001'', FIRSTROW=2);'; EXEC (@sql);
INSERT research.Scan (ScanId, Source, ScanAt, ExportAt, Filter, Articles, [References], Linkages, NewInShop, RawFile)
SELECT @scan, N'MIESSLER', NULL, NULL, NULL, (SELECT COUNT(*) FROM research.Article WHERE ScanId=@scan),
       (SELECT COUNT(*) FROM research.ArticleReference WHERE ScanId=@scan), (SELECT COUNT(*) FROM research.ArticleLinkage WHERE ScanId=@scan),
       (SELECT SUM(IsNewInShop) FROM research.Article WHERE ScanId=@scan), NULL;
COMMIT;
