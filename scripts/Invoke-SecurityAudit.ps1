# ============================================
# Invoke-SecurityAudit.ps1
# Audit de sécurité Windows complet
# Auteur : Riki Kamgang
# ============================================

param(
    [string]$OutputHtml = "..\reports\security-audit.html"
)

Write-Host "=== Audit de sécurité Windows ===" -ForegroundColor Cyan
Write-Host "Démarrage de l'audit..." -ForegroundColor Yellow

# ── 1. COMPTES LOCAUX ──
Write-Host "`n[1/6] Analyse des comptes locaux..." -ForegroundColor Cyan
$comptes = Get-LocalUser | ForEach-Object {
    [PSCustomObject]@{
        Nom         = $_.Name
        Actif       = $_.Enabled
        Derniere    = if ($_.LastLogon) { $_.LastLogon.ToString("yyyy-MM-dd") } else { "Jamais" }
        Admin       = (Get-LocalGroupMember -Group "Administrators" -ErrorAction SilentlyContinue | Where-Object { $_.Name -like "*$($_.Name)" }) -ne $null
        MdpExpire   = $_.PasswordExpires
    }
}
Write-Host "   ✅ $($comptes.Count) compte(s) trouvé(s)" -ForegroundColor Green

# ── 2. POLITIQUE MOTS DE PASSE ──
Write-Host "[2/6] Analyse de la politique de mots de passe..." -ForegroundColor Cyan
$mdp = net accounts 2>&1
Write-Host "   ✅ Politique récupérée" -ForegroundColor Green

# ── 3. PORTS OUVERTS ──
Write-Host "[3/6] Analyse des ports ouverts..." -ForegroundColor Cyan
$ports = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | 
    Select-Object LocalPort, OwningProcess |
    Sort-Object LocalPort -Unique |
    ForEach-Object {
        $proc = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
        [PSCustomObject]@{
            Port      = $_.LocalPort
            Processus = if ($proc) { $proc.Name } else { "Inconnu" }
            PID       = $_.OwningProcess
            Risque    = if ($_.LocalPort -in @(23,21,137,138,139,445,1433,3389)) { "⚠️ Attention" } else { "✅ Normal" }
        }
    }
Write-Host "   ✅ $($ports.Count) port(s) en écoute" -ForegroundColor Green

# ── 4. WINDOWS DEFENDER ──
Write-Host "[4/6] Vérification de Windows Defender..." -ForegroundColor Cyan
try {
    $defender = Get-MpComputerStatus -ErrorAction Stop
    $defenderStatus = [PSCustomObject]@{
        Protection    = if ($defender.RealTimeProtectionEnabled) { "✅ Activée" } else { "❌ Désactivée" }
        Antivirus     = if ($defender.AntivirusEnabled) { "✅ Activé" } else { "❌ Désactivé" }
        DerniereMAJ   = $defender.AntivirusSignatureLastUpdated.ToString("yyyy-MM-dd HH:mm")
        DernierScan   = $defender.QuickScanStartTime.ToString("yyyy-MM-dd HH:mm")
    }
} catch {
    $defenderStatus = [PSCustomObject]@{
        Protection  = "⚠️ Non disponible"
        Antivirus   = "⚠️ Non disponible"
        DerniereMAJ = "N/A"
        DernierScan = "N/A"
    }
}
Write-Host "   ✅ Statut Defender récupéré" -ForegroundColor Green

# ── 5. MISES À JOUR MANQUANTES ──
Write-Host "[5/6] Vérification des mises à jour..." -ForegroundColor Cyan
try {
    $updateSession = New-Object -ComObject Microsoft.Update.Session
    $updateSearcher = $updateSession.CreateUpdateSearcher()
    $updates = $updateSearcher.Search("IsInstalled=0 and Type='Software'")
    $nbUpdates = $updates.Updates.Count
} catch {
    $nbUpdates = "Non disponible"
}
Write-Host "   ✅ $nbUpdates mise(s) à jour manquante(s)" -ForegroundColor Green

# ── 6. SERVICES SUSPECTS ──
Write-Host "[6/6] Analyse des services..." -ForegroundColor Cyan
$servicesActifs = Get-Service | Where-Object { $_.Status -eq "Running" } | 
    Select-Object Name, DisplayName, Status |
    Sort-Object DisplayName
Write-Host "   ✅ $($servicesActifs.Count) service(s) actif(s)" -ForegroundColor Green

# ── GÉNÉRATION HTML ──
Write-Host "`nGénération du rapport HTML..." -ForegroundColor Yellow

$dateGeneration = Get-Date -Format "dd/MM/yyyy à HH:mm"
$hostname = $env:COMPUTERNAME
$os = (Get-CimInstance Win32_OperatingSystem).Caption

# Comptes
$rowsComptes = ""
foreach ($c in $comptes) {
    $actifBadge = if ($c.Actif) { "<span class='badge green'>Actif</span>" } else { "<span class='badge gray'>Inactif</span>" }
    $adminBadge = if ($c.Admin) { "<span class='badge red'>Admin</span>" } else { "<span class='badge blue'>Standard</span>" }
    $rowsComptes += "<tr><td><strong>$($c.Nom)</strong></td><td>$actifBadge</td><td>$adminBadge</td><td>$($c.Derniere)</td></tr>"
}

# Ports
$rowsPorts = ""
foreach ($p in $ports) {
    $risqueCss = if ($p.Risque -like "*Attention*") { "style='background:#fff3cd'" } else { "" }
    $rowsPorts += "<tr $risqueCss><td><strong>$($p.Port)</strong></td><td>$($p.Processus)</td><td>$($p.PID)</td><td>$($p.Risque)</td></tr>"
}

# Services (top 15)
$rowsServices = ""
foreach ($s in ($servicesActifs | Select-Object -First 15)) {
    $rowsServices += "<tr><td>$($s.Name)</td><td>$($s.DisplayName)</td><td><span class='badge green'>En cours</span></td></tr>"
}

$html = @"
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Security Audit — $hostname</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Segoe UI, sans-serif; background: #f0f2f5; color: #1a1a2e; }
        .header { background: linear-gradient(135deg, #1a237e, #0d47a1); color: white; padding: 30px 40px; }
        .header h1 { font-size: 28px; margin-bottom: 8px; }
        .header p { opacity: 0.8; font-size: 14px; }
        .container { max-width: 1100px; margin: 30px auto; padding: 0 20px; }
        .cards { display: flex; gap: 15px; margin-bottom: 30px; flex-wrap: wrap; }
        .card { background: white; border-radius: 10px; padding: 20px 25px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); flex: 1; min-width: 150px; border-top: 4px solid #0d47a1; }
        .card h2 { font-size: 32px; color: #0d47a1; margin-bottom: 5px; }
        .card p { font-size: 13px; color: #666; }
        .card.red { border-top-color: #d32f2f; } .card.red h2 { color: #d32f2f; }
        .card.green { border-top-color: #388e3c; } .card.green h2 { color: #388e3c; }
        .card.orange { border-top-color: #f57c00; } .card.orange h2 { color: #f57c00; }
        .section { background: white; border-radius: 10px; padding: 25px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); margin-bottom: 25px; }
        .section h2 { font-size: 16px; color: #0d47a1; margin-bottom: 15px; padding-bottom: 10px; border-bottom: 2px solid #e3f2fd; text-transform: uppercase; letter-spacing: 1px; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #0d47a1; color: white; padding: 10px 14px; text-align: left; font-size: 13px; }
        td { padding: 9px 14px; border-bottom: 1px solid #f0f0f0; font-size: 13px; }
        tr:hover { background: #f5f8ff; }
        .badge { padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: bold; color: white; display: inline-block; }
        .badge.green { background: #388e3c; }
        .badge.red { background: #d32f2f; }
        .badge.blue { background: #0d47a1; }
        .badge.gray { background: #757575; }
        .badge.orange { background: #f57c00; }
        .defender-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }
        .defender-item { background: #f8f9fa; border-radius: 8px; padding: 15px; }
        .defender-item label { font-size: 12px; color: #666; display: block; margin-bottom: 5px; }
        .defender-item span { font-size: 15px; font-weight: bold; }
        .footer { text-align: center; color: #999; font-size: 12px; padding: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🛡️ Rapport d'Audit de Sécurité Windows</h1>
        <p>Machine : <strong>$hostname</strong>  |  OS : $os  |  Généré le $dateGeneration</p>
    </div>

    <div class="container">
        <div class="cards">
            <div class="card"><h2>$($comptes.Count)</h2><p>Comptes locaux</p></div>
            <div class="card green"><h2>$(($comptes | Where-Object { $_.Actif }).Count)</h2><p>Comptes actifs</p></div>
            <div class="card red"><h2>$(($comptes | Where-Object { $_.Admin }).Count)</h2><p>Administrateurs</p></div>
            <div class="card orange"><h2>$($ports.Count)</h2><p>Ports ouverts</p></div>
            <div class="card red"><h2>$(($ports | Where-Object { $_.Risque -like "*Attention*" }).Count)</h2><p>Ports à risque</p></div>
            <div class="card"><h2>$($servicesActifs.Count)</h2><p>Services actifs</p></div>
            <div class="card orange"><h2>$nbUpdates</h2><p>MAJ manquantes</p></div>
        </div>

        <div class="section">
            <h2>👤 Comptes locaux</h2>
            <table><tr><th>Nom</th><th>Statut</th><th>Rôle</th><th>Dernière connexion</th></tr>
            $rowsComptes</table>
        </div>

        <div class="section">
            <h2>🛡️ Windows Defender</h2>
            <div class="defender-grid">
                <div class="defender-item"><label>Protection temps réel</label><span>$($defenderStatus.Protection)</span></div>
                <div class="defender-item"><label>Antivirus</label><span>$($defenderStatus.Antivirus)</span></div>
                <div class="defender-item"><label>Dernière mise à jour signatures</label><span>$($defenderStatus.DerniereMAJ)</span></div>
                <div class="defender-item"><label>Dernier scan rapide</label><span>$($defenderStatus.DernierScan)</span></div>
            </div>
        </div>

        <div class="section">
            <h2>🌐 Ports en écoute</h2>
            <table><tr><th>Port</th><th>Processus</th><th>PID</th><th>Risque</th></tr>
            $rowsPorts</table>
        </div>

        <div class="section">
            <h2>⚙️ Services actifs (Top 15)</h2>
            <table><tr><th>Nom</th><th>Description</th><th>Statut</th></tr>
            $rowsServices</table>
        </div>

        <p class="footer">Windows-Security-Audit — Riki Kamgang | github.com/kamgangriki | linkedin.com/in/rikikamgang</p>
    </div>
</body>
</html>
"@

if (-not (Test-Path (Split-Path $OutputHtml))) { New-Item -ItemType Directory -Path (Split-Path $OutputHtml) | Out-Null }
$html | Out-File -FilePath $OutputHtml -Encoding UTF8
Write-Host "✅ Rapport généré : $OutputHtml" -ForegroundColor Green
Start-Process $OutputHtml
Write-Host "`n=== Audit terminé ! ===" -ForegroundColor Cyan
