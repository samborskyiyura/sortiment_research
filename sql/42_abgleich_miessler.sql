/* Abgleich Miessler <-> FFELD_TECDOC (nur lesend). ENTWURF.
   Idee: Ein Miessler-Artikel ist bei uns "abgedeckt", wenn mindestens eine seiner Referenznummern
   (NumberNorm) in dmm.ArticleReference bei einem UNSERER Artikel vorkommt (OE oder Cross).
   @Supplier = eigene TecDoc-Datenlieferantennummer: 5362 (PROD); 276 = TEST. dmm.* enthält nur eigene Artikel. */
DECLARE @scan nvarchar(60) = N'_gesamt';
DECLARE @Supplier TABLE (SupplierNo int PRIMARY KEY);
INSERT @Supplier VALUES (5362);

WITH treffer AS (
    SELECT r.ArticleNo AS MiesslerArticleNo, r.NumberNorm,
           d.SupplierNo, d.ArticleNo AS UnserArticleNo, d.RefClass
    FROM research.ArticleReference r
    JOIN dmm.ArticleReference d ON d.NumberNorm = r.NumberNorm
    WHERE r.ScanId = @scan
      AND (NOT EXISTS (SELECT 1 FROM @Supplier) OR d.SupplierNo IN (SELECT SupplierNo FROM @Supplier))
)
SELECT a.ArticleNo, a.Title, a.ProductTypeText, a.VehicleMake, a.VehicleSeries, a.Price, a.IsNewInShop, a.RefCount,
       COUNT(DISTINCT t.NumberNorm)      AS RefsMitTreffer,
       COUNT(DISTINCT t.UnserArticleNo)  AS UnsereArtikel,
       STRING_AGG(CAST(t.UnserArticleNo AS nvarchar(max)), N', ') WITHIN GROUP (ORDER BY t.UnserArticleNo) AS UnsereArtikelNr,
       CASE WHEN COUNT(t.UnserArticleNo) = 0 THEN N'LÜCKE – Kandidat' ELSE N'abgedeckt' END AS Ergebnis,
       a.Url
FROM research.Article a
LEFT JOIN (SELECT DISTINCT MiesslerArticleNo, NumberNorm, UnserArticleNo FROM treffer) t ON t.MiesslerArticleNo = a.ArticleNo
WHERE a.ScanId = @scan
GROUP BY a.ArticleNo, a.Title, a.ProductTypeText, a.VehicleMake, a.VehicleSeries, a.Price, a.IsNewInShop, a.RefCount, a.Url
ORDER BY CASE WHEN COUNT(t.UnserArticleNo) = 0 THEN 0 ELSE 1 END, a.ProductTypeText, a.VehicleMake, a.Title;
