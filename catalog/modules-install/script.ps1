$ErrorActionPreference = 'Stop'
$modules = @('PSDesiredStateConfiguration','Az')
foreach ($m in $modules) {
  if (Get-Module -ListAvailable -Name $m) {
    Write-Host "[module] $m already present"
    continue
  }

  for ($attempt = 1; $attempt -le 3; $attempt++) {
    try {
      Write-Host "[module] installing $m (attempt $attempt/3)"
      Install-Module -Name $m -Force -Scope CurrentUser -ErrorAction Stop
      if (-not (Get-Module -ListAvailable -Name $m)) {
        throw "$m is still missing after Install-Module returned."
      }
      break
    } catch {
      if ($attempt -eq 3) { throw }
      $delay = 5 * $attempt
      Write-Warning "[module] $m install failed: $($_.Exception.Message) Retrying in $delay seconds."
      Start-Sleep -Seconds $delay
    }
  }
}
