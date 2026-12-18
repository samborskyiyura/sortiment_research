<#
  Laedt den Miessler-Gesamtbestand (CSV aus dem Repo sortiment_research, data/miessler/_gesamt)
  in FFELD_TECDOC.research.Mi* per SqlBulkCopy.
  Login: claude_tecdoc (gleiche DPAPI-Datei wie der MCP-Server ffeld-tecdoc). Schreibt NUR in Schema research.
  Aufruf:  powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\ClaudeMCP\Research\Load-Miessler.ps1"
#>
$ErrorActionPreference = 'Stop'
$Server   = '10.1.4.10\SAP'
$Database = 'FFELD_TECDOC'
$Here     = Split-Path -Parent $MyInvocation.MyCommand.Path
$credPath = Join-Path $env:LOCALAPPDATA 'ClaudeMCP\Secrets\claude-tecdoc.credential.xml'
$cred = Import-Clixml -LiteralPath $credPath
$b = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
$b['Data Source'] = $Server; $b['Initial Catalog'] = $Database
$b['User ID'] = $cred.UserName; $b['Password'] = $cred.GetNetworkCredential().Password
$b['TrustServerCertificate'] = $true; $b['Application Name'] = 'claude_research_loader'
$conn = New-Object System.Data.SqlClient.SqlConnection $b.ConnectionString
$conn.Open()

function Load-Csv([string]$file, [string]$table) {
    $path = Join-Path $Here $file
    Write-Host "Lese $file ..." -NoNewline
    $rows = Import-Csv -LiteralPath $path -Encoding UTF8
    $dt = New-Object System.Data.DataTable
    $cols = $rows[0].PSObject.Properties.Name
    foreach ($c in $cols) { [void]$dt.Columns.Add($c, [string]) }
    foreach ($r in $rows) {
        $dr = $dt.NewRow()
        foreach ($c in $cols) { $v = $r.$c; if ($v -eq '') { $dr[$c] = [DBNull]::Value } else { $dr[$c] = $v } }
        $dt.Rows.Add($dr)
    }
    $cmd = $conn.CreateCommand(); $cmd.CommandText = "TRUNCATE TABLE $table"; [void]$cmd.ExecuteNonQuery()
    $bc = New-Object System.Data.SqlClient.SqlBulkCopy($conn)
    $bc.DestinationTableName = $table; $bc.BatchSize = 5000; $bc.BulkCopyTimeout = 600
    foreach ($c in $cols) { [void]$bc.ColumnMappings.Add($c, $c) }
    $bc.WriteToServer($dt)
    $cmd.CommandText = "INSERT research.LoadLog (TableName, RowsLoaded, Note) VALUES (@t, @n, @f)"
    [void]$cmd.Parameters.AddWithValue('@t', $table); [void]$cmd.Parameters.AddWithValue('@n', $dt.Rows.Count); [void]$cmd.Parameters.AddWithValue('@f', $file)
    [void]$cmd.ExecuteNonQuery()
    Write-Host " $($dt.Rows.Count) Zeilen -> $table"
}

try {
    Load-Csv 'article.csv'           'research.MiArticle'
    Load-Csv 'article_reference.csv' 'research.MiReference'
    Load-Csv 'article_linkage.csv'   'research.MiLinkage'
    Load-Csv 'article_criterion.csv' 'research.MiCriterion'
    Write-Host "Fertig." -ForegroundColor Green
} finally { $conn.Close() }
