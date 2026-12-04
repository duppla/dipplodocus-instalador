# Para computadores donde la persona no puede aprobar permisos de administrador (winget falla con Google Cloud o Node).
# Deja Google Cloud y Node en la carpeta de la persona, sin pedir permisos, y sigue con la línea normal de Dipplo:
#   irm https://raw.githubusercontent.com/duppla/dipplodocus-instalador/main/sin-permisos.ps1 | iex
# Si ya están instalados no los toca. Se puede pegar las veces que haga falta. Nunca hace exit (cerraría la ventana).
& {
  $ProgressPreference = 'SilentlyContinue'  # con la barra de avance, PowerShell 5.1 baja 10 veces más lento
  function Bajar($nombre, $url, $dir, $bin, $exe) {
    if (Get-Command $exe -ErrorAction SilentlyContinue) { return $true }
    if (-not (Test-Path "$bin\$exe")) {
      Write-Host "Bajando $nombre sin pedir permisos (unos minutos)..."
      $z = Join-Path $env:TEMP "$nombre.zip"
      Invoke-WebRequest $url -OutFile $z -UseBasicParsing
      New-Item -ItemType Directory -Force $dir | Out-Null
      tar -xf $z -C $dir 2>$null  # Google trae 6 accesos directos de documentación que Windows no deja crear: no importan
    }
    if (-not (Test-Path "$bin\$exe")) { Write-Host "No se pudo bajar $nombre. Mándale un pantallazo de esto a quien te mandó la línea." -ForegroundColor Red; return $false }
    $u = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ("$u" -notlike "*$bin*") { [Environment]::SetEnvironmentVariable('Path', "$u;$bin", 'User') }
    $env:Path += ";$bin"
    return $true
  }
  $g = "$env:LOCALAPPDATA\Google"; $n = "$env:LOCALAPPDATA\node"
  # shortcut: Node fijo en 26.14.0 (LTS de hoy); subirlo cuando el instalador de Dipplo pida otro
  if ((Bajar 'Google Cloud' 'https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-windows-x86_64-bundled-python.zip' $g "$g\google-cloud-sdk\bin" 'gcloud.cmd') -and
      (Bajar 'Node' 'https://nodejs.org/dist/v26.14.0/node-v26.14.0-win-x64.zip' $n "$n\node-v26.14.0-win-x64" 'node.exe')) {
    irm https://raw.githubusercontent.com/duppla/dipplodocus-instalador/main/dipplo.ps1 | iex
  }
}
