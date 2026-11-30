# Crea (o actualiza) la tarea de Windows que trae los respaldos del servidor cada dia a las 9:00.
# Si el PC estaba apagado a esa hora, la tarea corre apenas se encienda. Quitarla: Unregister-ScheduledTask FumiplagasRespaldos
$script = Join-Path $PSScriptRoot 'traer-respaldos.ps1'
$accion = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`""
$cuando = New-ScheduledTaskTrigger -Daily -At 9:00
$ajustes = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName 'FumiplagasRespaldos' -Action $accion -Trigger $cuando -Settings $ajustes `
  -Description 'Copia los respaldos de Fumiplagas desde el servidor a este PC' -Force | Out-Null
Write-Host 'Tarea FumiplagasRespaldos programada (diaria 9:00).'
