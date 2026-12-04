# Corre sin-permisos.ps1 cambiando el paso final (la línea de Dipplo) por una revisión de lo instalado
$s = (Get-Content -Raw -Encoding UTF8 sin-permisos.ps1) -replace 'irm https://raw\.githubusercontent\.com/duppla/dipplodocus-instalador/main/dipplo\.ps1 \| iex', 'gcloud.cmd --version; node --version; Write-Host FIN-OK'
if ($s -notmatch 'FIN-OK') { throw 'no se pudo cambiar el paso final' }
& ([scriptblock]::Create($s))
