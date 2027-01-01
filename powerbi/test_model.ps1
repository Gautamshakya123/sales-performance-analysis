# Checks the Power BI model against docs/expected_kpi_values.md.
# Open powerbi/sales_performance.pbip in Power BI Desktop first, then run:
#   powershell -ExecutionPolicy Bypass -File powerbi/test_model.ps1
# Exit code 0 = every check passed, 1 = a check failed or no model is open.
# Add -Refresh to reload the CSVs into the open model first (same as Home > Refresh).
param([switch]$Refresh)
$ErrorActionPreference = 'Stop'

$portFile = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\Power BI Desktop\AnalysisServicesWorkspaces\*\Data\msmdsrv.port.txt" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
$pbi = Get-Process PBIDesktop -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $portFile -or -not $pbi) { Write-Host "FAIL: no running Power BI model - open sales_performance.pbip first"; exit 1 }

# The ADOMD client ships with Power BI Desktop, so nothing extra has to be installed.
[void][Reflection.Assembly]::LoadFrom((Join-Path (Split-Path $pbi.Path) "Microsoft.PowerBI.AdomdClient.dll"))
$port = (Get-Content $portFile.FullName -Raw) -replace '\D', ''  # the file is UTF-16
$conn = New-Object Microsoft.AnalysisServices.AdomdClient.AdomdConnection "Data Source=localhost:$port"
$conn.Open()

if ($Refresh) {
    $cmd = $conn.CreateCommand(); $cmd.CommandText = 'SELECT [CATALOG_NAME] FROM $SYSTEM.DBSCHEMA_CATALOGS'
    $reader = $cmd.ExecuteReader(); [void]$reader.Read(); $db = $reader.GetValue(0); $reader.Close()
    $cmd.CommandText = '{"refresh":{"type":"full","objects":[{"database":"' + $db + '"}]}}'
    [void]$cmd.ExecuteNonQuery(); Write-Host "Refreshed model $db"
}

function Invoke-Dax([string]$query) {
    $cmd = $conn.CreateCommand(); $cmd.CommandText = $query
    $reader = $cmd.ExecuteReader(); $rows = @()
    while ($reader.Read()) { $row = @(); for ($i = 0; $i -lt $reader.FieldCount; $i++) { $row += , $reader.GetValue($i) }; $rows += , $row }
    $reader.Close(); , $rows
}

$script:failed = 0
function Check([string]$name, $actual, $expected, [double]$tolerance = 0.005) {
    $ok = if ($null -eq $expected) { $actual -is [DBNull] -or $null -eq $actual }
          elseif ($actual -is [DBNull] -or $null -eq $actual) { $false }
          else { [math]::Abs([double]$actual - [double]$expected) -le $tolerance }
    if ($ok) { Write-Host "PASS  $name = $actual" } else { Write-Host "FAIL  $name = $actual (expected $expected)"; $script:failed++ }
}

$t = (Invoke-Dax 'EVALUATE ROW("s",[Total Sales],"p",[Total Profit],"o",[Total Orders],"q",[Total Quantity])')[0]
Check "Total Sales" $t[0] 2297200.86
Check "Total Profit" $t[1] 286397.02
Check "Total Orders" $t[2] 5009
Check "Total Quantity" $t[3] 37873

$years = @{}
foreach ($r in (Invoke-Dax 'EVALUATE SUMMARIZECOLUMNS(DimDate[Year], "s", [Total Sales], "o", [Total Orders], "y", [Sales YoY %])')) { $years[[int]$r[0]] = $r }
Check "Sales 2014" $years[2014][1] 484247.50
Check "Sales 2015" $years[2015][1] 470532.51
Check "Sales 2016" $years[2016][1] 609205.60
Check "Sales 2017" $years[2017][1] 733215.26
Check "Orders 2017" $years[2017][2] 1687
Check "Sales YoY % 2014 (blank)" $years[2014][3] $null
Check "Sales YoY % 2015" $years[2015][3] -0.0283 0.0001
Check "Sales YoY % 2016" $years[2016][3] 0.2947 0.0001
Check "Sales YoY % 2017" $years[2017][3] 0.2036 0.0001

Check "Sales YTD 2017-06-30" (Invoke-Dax 'EVALUATE ROW("v", CALCULATE([Sales YTD], DimDate[Date] = DATE(2017, 6, 30)))')[0][0] 256909.23

$g = (Invoke-Dax 'EVALUATE ROW("o", SUMX(VALUES(DimGeography[Region]), [Total Orders]), "c", CALCULATE([Total Sales], DimGeography[Region] = "Central"))')[0]
Check "Orders summed over regions" $g[0] 5009
Check "Central sales" $g[1] 501239.89

Check "Postal code 05408 kept as text" (Invoke-Dax 'EVALUATE ROW("v", COUNTROWS(FILTER(DimGeography, DimGeography[Postal Code] = "05408")))')[0][0] 1

$c = (Invoke-Dax 'EVALUATE ROW("f", COUNTROWS(FactSales), "d", COUNTROWS(DimDate), "c", COUNTROWS(DimCustomer), "p", COUNTROWS(DimProduct), "g", COUNTROWS(DimGeography), "t", COUNTROWS(FactSalesTarget))')[0]
Check "Rows FactSales" $c[0] 9994
Check "Rows DimDate" $c[1] 1826
Check "Rows DimCustomer" $c[2] 793
Check "Rows DimProduct" $c[3] 1894
Check "Rows DimGeography" $c[4] 632
Check "Rows FactSalesTarget" $c[5] 108

Check "Target Attainment % 2017 Furniture" (Invoke-Dax 'EVALUATE ROW("v", CALCULATE([Target Attainment %], DimDate[Year] = 2017, DimProduct[Category] = "Furniture"))')[0][0] 0.984 0.001

$s = (Invoke-Dax 'EVALUATE ROW("all", [Executive Summary], "y2017", CALCULATE([Executive Summary], DimDate[Year] = 2017))')[0]
function CheckText([string]$name, [bool]$ok, $actual) {
    if ($ok) { Write-Host "PASS  $name" } else { Write-Host "FAIL  $name = $actual"; $script:failed++ }
}
CheckText "Summary (all years) has no year-over-year part" (-not ($s[0] -like "*vs last year*")) $s[0]
CheckText "Summary (2017) says +20.4% vs last year" ($s[1] -like "*Sales +20.4% vs last year") $s[1]

$conn.Close()
if ($script:failed) { Write-Host "$script:failed check(s) FAILED"; exit 1 }
Write-Host "All checks passed"; exit 0
