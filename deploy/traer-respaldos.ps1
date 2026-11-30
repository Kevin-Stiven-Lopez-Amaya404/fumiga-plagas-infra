# Copia los respaldos del servidor a este PC (copia FUERA del servidor, ver respaldo.sh). Guarda 30 dias.
# Programado con:  deploy\programar-traer-respaldos.ps1  (tarea de Windows diaria; si el PC estaba apagado, corre al encender)
param(
  [string]$Servidor = 'fumiga@57.156.61.143',
  [string]$Llave = "$HOME\.ssh\fumiga-prod",
  [string]$Destino = 'S:\Respaldos-Fumiplagas'
)
$ErrorActionPreference = 'Stop'
# ssh/scp de Git: el de Windows rechaza la llave si el archivo tiene permisos heredados
$scp = 'C:\Program Files\Git\usr\bin\scp.exe'
New-Item -ItemType Directory -Force $Destino | Out-Null
$log = Join-Path $Destino 'traer-respaldos.log'
try {
  & $scp -q -B -o StrictHostKeyChecking=accept-new -i $Llave "${Servidor}:fumiga/fumiga-plagas-infra/deploy/respaldos/*" $Destino
  if ($LASTEXITCODE -ne 0) { throw "scp termino con codigo $LASTEXITCODE" }
  Get-ChildItem $Destino -File | Where-Object { $_.Name -ne 'traer-respaldos.log' -and $_.LastWriteTime -lt (Get-Date).AddDays(-30) } | Remove-Item
  $n = (Get-ChildItem $Destino -Filter 'fumiga-*.dump').Count
  Add-Content $log "$(Get-Date -Format s) OK ($n respaldos de base en $Destino)"
} catch {
  Add-Content $log "$(Get-Date -Format s) ERROR $_"
  exit 1
}
