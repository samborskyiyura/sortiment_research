<#
  Exportiert die Audit-Ergebnisse aus FFELD_TECDOC.research nach CSV (UTF-8) in diesen Ordner.
  Login: claude_tecdoc (DPAPI, nur Lesen). Aufruf:
  powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\ClaudeMCP\Research\Export-Audit.ps1"
#>
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$cred = Import-Clixml -LiteralPath (Join-Path $env:LOCALAPPDATA 'ClaudeMCP\Secrets\claude-tecdoc.credential.xml')
$b = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
$b['Data Source'] = '10.1.4.10\SAP'; $b['Initial Catalog'] = 'FFELD_TECDOC'
$b['User ID'] = $cred.UserName; $b['Password'] = $cred.GetNetworkCredential().Password
$b['TrustServerCertificate'] = $true; $b['Application Name'] = 'claude_research_export'
$conn = New-Object System.Data.SqlClient.SqlConnection $b.ConnectionString
$conn.Open()
function Export-View([string]$sql, [string]$file) {
    $cmd = $conn.CreateCommand(); $cmd.CommandText = $sql; $cmd.CommandTimeout = 600
    $da = New-Object System.Data.SqlClient.SqlDataAdapter $cmd
    $dt = New-Object System.Data.DataTable; [void]$da.Fill($dt)
    $path = Join-Path $Here $file
    $dt | Select-Object * -ExcludeProperty RowError, RowState, Table, ItemArray, HasErrors |
        Export-Csv -LiteralPath $path -NoTypeInformation -Encoding UTF8
    Write-Host "$file : $($dt.Rows.Count) Zeilen"
}
try {
    Export-View 'SELECT * FROM research.vw_Export_Artikel' 'audit_artikel.csv'
    Export-View 'SELECT * FROM research.vw_Export_Gruppen' 'audit_gruppen.csv'
    Write-Host 'Fertig.' -ForegroundColor Green
} finally { $conn.Close() }
