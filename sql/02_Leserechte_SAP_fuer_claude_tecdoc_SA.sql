/* Als sa (oder db_owner von FFELD) ausführen. Nur LESErechte, keine Schreibrechte.
   Zweck: Sortiment-Audit kann Verkäufe der letzten 24 Monate, SAP-OE/XREF und Artikelnamen
   direkt auf dem Server aggregieren (nichts verlässt den Server, keine Kopie von Kundendaten nötig). */
USE FFELD;
GRANT SELECT ON ai_mcp.vw_SAPARInvoicePricingLines_RO    TO claude_tecdoc;  -- Rechnungspositionen (OINV/INV1)
GRANT SELECT ON ai_mcp.vw_SAPARCreditMemoPricingLines_RO TO claude_tecdoc;  -- Gutschriften (ORIN/RIN1), zum Abziehen
GRANT SELECT ON ai_mcp.vw_SAPArticleReferences_RO        TO claude_tecdoc;  -- OE1–OE20 + XREF aus SAP
GRANT SELECT ON ai_mcp.vw_SAPArticleImportSource_RO      TO claude_tecdoc;  -- Artikelname, GenArt, aktiv
GRANT SELECT ON dbo.vw_AT_Artikel_Stamm_PP               TO claude_tecdoc;  -- WG, Fahrzeug, Fahrzeuganwendung, VK, Bestand
GRANT SELECT ON ai_mcp.vw_SAPBusinessPartners_RO         TO claude_tecdoc;  -- Kundengruppe/Land (für Kundensegmente)

/* Rücknahme nach dem Audit:
USE FFELD;
REVOKE SELECT ON ai_mcp.vw_SAPARInvoicePricingLines_RO    FROM claude_tecdoc;
REVOKE SELECT ON ai_mcp.vw_SAPARCreditMemoPricingLines_RO FROM claude_tecdoc;
REVOKE SELECT ON ai_mcp.vw_SAPArticleReferences_RO        FROM claude_tecdoc;
REVOKE SELECT ON ai_mcp.vw_SAPArticleImportSource_RO      FROM claude_tecdoc;
REVOKE SELECT ON dbo.vw_AT_Artikel_Stamm_PP               FROM claude_tecdoc;
REVOKE SELECT ON ai_mcp.vw_SAPBusinessPartners_RO         FROM claude_tecdoc;
*/
