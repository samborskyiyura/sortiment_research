/* Sortiment-Research: Wettbewerberdaten neben FFELD_TECDOC ablegen.
   ENTWURF – noch nicht ausgeführt. Nur nach Freigabe ausführen (eigenes Schema, keine Änderung an ref/dmm/compat).
   Aufbau spiegelt dmm.Article / dmm.ArticleReference / dmm.Linkage / dmm.ArticleCriterion,
   damit der Abgleich direkt über NumberNorm läuft. Quelle = Wettbewerber (z. B. MIESSLER). */
SET XACT_ABORT ON;
BEGIN TRAN;

IF SCHEMA_ID(N'research') IS NULL EXEC (N'CREATE SCHEMA research AUTHORIZATION dbo');

IF OBJECT_ID(N'research.Scan', N'U') IS NULL
CREATE TABLE research.Scan (
    ScanId nvarchar(60) NOT NULL CONSTRAINT PK_research_Scan PRIMARY KEY,
    Source nvarchar(20) NOT NULL, ScanAt nvarchar(20) NULL, ExportAt nvarchar(20) NULL,
    Filter nvarchar(200) NULL, Articles int NULL, [References] int NULL, Linkages int NULL,
    NewInShop int NULL, RawFile nvarchar(200) NULL, LoadedAt datetime2(0) NOT NULL DEFAULT SYSDATETIME()
);

IF OBJECT_ID(N'research.Article', N'U') IS NULL
CREATE TABLE research.Article (
    Source nvarchar(20) NOT NULL, ArticleNo nvarchar(40) NOT NULL, ShopId int NULL,
    Title nvarchar(400) NULL, ProductTypeText nvarchar(100) NULL, CategoryText nvarchar(200) NULL,
    CategoryPath nvarchar(400) NULL, VehicleMake nvarchar(60) NULL, VehicleModel nvarchar(100) NULL, VehicleSeries nvarchar(200) NULL,
    ConditionText nvarchar(60) NULL, IsRemanufactured tinyint NULL,
    Manufacturer nvarchar(200) NULL, Origin nvarchar(200) NULL,
    Price decimal(12,2) NULL, PriceFromTo nvarchar(40) NULL, Currency nvarchar(3) NULL,
    Availability nvarchar(300) NULL, DeliveryTime nvarchar(100) NULL,
    IsNewInShop tinyint NULL, ScanStatus nvarchar(30) NULL,
    FirstSeen nvarchar(20) NULL, SitemapLastmod nvarchar(20) NULL, DetailsLoaded nvarchar(20) NULL,
    RefCount int NULL, VehicleCount int NULL, Url nvarchar(500) NULL, ScanId nvarchar(60) NOT NULL,
    CONSTRAINT PK_research_Article PRIMARY KEY (Source, ArticleNo, ScanId)
);

IF OBJECT_ID(N'research.ArticleReference', N'U') IS NULL
CREATE TABLE research.ArticleReference (
    ReferenceId nvarchar(40) NOT NULL, Source nvarchar(20) NOT NULL, ArticleNo nvarchar(40) NOT NULL,
    RefClass nvarchar(7) NULL,                 -- Miessler trennt OE/Cross nicht -> leer
    Number nvarchar(60) NULL,
    NumberNormCsv nvarchar(60) NULL,           -- aus CSV (gleiche Regel wie dmm.ArticleReference.NumberNorm)
    NumberNorm AS CAST(UPPER(REPLACE(REPLACE(REPLACE(REPLACE(Number, N' ', N''), N'-', N''), N'.', N''), N'/', N'')) AS nvarchar(60)) PERSISTED,
    SortNo int NULL, RefSource nvarchar(30) NULL, ScanId nvarchar(60) NOT NULL,
    CONSTRAINT PK_research_ArticleReference PRIMARY KEY (ReferenceId, ScanId)
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_research_ArticleReference_Norm')
    CREATE INDEX IX_research_ArticleReference_Norm ON research.ArticleReference (NumberNorm) INCLUDE (Source, ArticleNo, ScanId);

IF OBJECT_ID(N'research.ArticleLinkage', N'U') IS NULL
CREATE TABLE research.ArticleLinkage (
    Source nvarchar(20) NOT NULL, ArticleNo nvarchar(40) NOT NULL, SequenceNo int NOT NULL,
    VehicleText nvarchar(400) NULL, MakeGuess nvarchar(60) NULL, YearFromText nvarchar(10) NULL, YearToText nvarchar(10) NULL,
    LinkSource nvarchar(30) NULL, ScanId nvarchar(60) NOT NULL,
    CONSTRAINT PK_research_ArticleLinkage PRIMARY KEY (Source, ArticleNo, SequenceNo, ScanId)
);

IF OBJECT_ID(N'research.ArticleCriterion', N'U') IS NULL
CREATE TABLE research.ArticleCriterion (
    Source nvarchar(20) NOT NULL, ArticleNo nvarchar(40) NOT NULL, SortNo int NOT NULL,
    CriterionText nvarchar(100) NULL, ValueText nvarchar(2000) NULL, ScanId nvarchar(60) NOT NULL,
    CONSTRAINT PK_research_ArticleCriterion PRIMARY KEY (Source, ArticleNo, SortNo, ScanId)
);

COMMIT;
