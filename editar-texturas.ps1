# Pack Universidad de Chile para GTA VI - editar texturas
# Creado por Matiasdelbulla. Saca las texturas instaladas como PNG y vuelve a meter las que hayas cambiado.
param([ValidateSet('','sacar','poner')][string]$Que='',[string]$Vodka,[string]$Juego,[string]$Vicerpf,[string]$Mods)
$ErrorActionPreference='Stop'
$aqui=$PSScriptRoot; $dir=Join-Path $aqui 'mis-texturas'; $lista=Join-Path $dir 'originales.json'
$env:VICERPF_NAMES=Join-Path $aqui 'sin-lista.txt'; $env:VICERPF_PLUGINS=Join-Path $aqui 'sin-plugins'
$tex=[ordered]@{
 'Jason - Polera'='d7486fc3fec21059'
 'Jason - Poleron'='a2b928be94be81c1'
 'Jason - Chaqueta'='b4499ed3a734b991'
 'Jason - Pantalon ajustado'='948fb93e2f14bb6d'
 'Jason - Short'='f01cc1532b01b899'
 'Jason y Lucia - Pantalon completo'='8ac1e521a8f88455'
 'Lucia - Polera corta'='7143fc7b2235b63d'
 'Lucia - Polera larga'='c143532a909a6fed'
 'Lucia - Poleron'='d798ec6957ee103d'
 'Lucia - Chaqueta'='2ee0092486f6e175'
 'Lucia - Pantalon ajustado'='9462ec5bb3475eed'
 'Lucia - Short'='4acdf9ab11d72ba9'
 'Lucia - Bikini arriba'='5f840584c7b98209'
 'Lucia - Bikini abajo'='10f0e99d351cee99'
}
function Parar($t){ throw "PARADO: $t" }
function Huella($f){ (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash }
function Correr($exe,[string[]]$a){
  $i=New-Object Diagnostics.ProcessStartInfo; $i.FileName=$exe; $i.Arguments=(($a|ForEach-Object{'"'+$_.TrimEnd('\')+'"'}) -join ' ')
  $i.UseShellExecute=$false; $i.RedirectStandardOutput=$true; $i.RedirectStandardError=$true; $i.CreateNoWindow=$true
  $p=[Diagnostics.Process]::Start($i); $e=$p.StandardError.ReadToEndAsync(); $null=$p.StandardOutput.ReadToEnd(); $p.WaitForExit()
  if($p.ExitCode -ne 0){ Parar "vicerpf ha fallado: $($e.Result.Trim())" }
}
# ancho y alto de un PNG, leidos de su cabecera
function Medida($f){
  $s=[IO.File]::OpenRead($f); try{ $b=New-Object byte[] 24; $n=$s.Read($b,0,24) } finally { $s.Close() }
  if($n -lt 24 -or $b[0] -ne 137 -or $b[1] -ne 80 -or $b[2] -ne 78 -or $b[3] -ne 71){ return '' }
  "$($b[16]*16777216+$b[17]*65536+$b[18]*256+$b[19])x$($b[20]*16777216+$b[21]*65536+$b[22]*256+$b[23])"
}
try {
  Write-Host "`n=== Editar texturas - Pack Universidad de Chile ===" -ForegroundColor Cyan
  Write-Host "    Creado por Matiasdelbulla`n"
  $cfg=$null; if($env:APPDATA){ $cf=Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'; if(Test-Path -LiteralPath $cf){ try{ $cfg=(Get-Content -LiteralPath $cf -Raw -Encoding UTF8|ConvertFrom-Json).paths }catch{} } }
  if(-not $Vodka -and $cfg -and $cfg.larpExe){ $Vodka=Split-Path $cfg.larpExe }
  if(-not $Vodka){ $Vodka=([string](Read-Host 'Arrastra aqui la carpeta de VODKA y pulsa Enter')).Trim().Trim('"',"'") }
  if(-not $Juego -and $cfg){ $Juego=$cfg.gameDir }
  if(-not $Juego){ $Juego=([string](Read-Host 'Arrastra aqui la carpeta que contiene game_scarlett_master.exe y pulsa Enter')).Trim().Trim('"',"'") }
  if(-not $Mods){ $Mods=Join-Path $Vodka 'mods'; if($cfg -and $cfg.modsDir -and $cfg.larpExe -and ((Split-Path $cfg.larpExe) -eq $Vodka)){ $Mods=$cfg.modsDir } }
  if(-not $Vicerpf){ $Vicerpf=Join-Path $aqui 'herramienta\vicerpf-0.9.8.exe' }
  $exe=Join-Path $Juego 'game_scarlett_master.exe'; $rpf=Join-Path $Mods 'rpf'; $rel='data\ttdb\peds\decorations_1_3.ttpf'; $td=Join-Path $rpf $rel
  $estadoF=Join-Path $Mods 'camisetas-futbol-mixmad\estado.json'
  if(-not (Test-Path -LiteralPath $exe)){ Parar "No encuentro game_scarlett_master.exe en $Juego" }
  if(-not (Test-Path -LiteralPath $estadoF) -or -not (Test-Path -LiteralPath $td)){ Parar 'El pack no esta instalado. Abre antes Instalar-Install.bat.' }
  if(-not (Test-Path -LiteralPath $Vicerpf)){ Parar 'Falta herramienta\vicerpf-0.9.8.exe. Abre antes Instalar-Install.bat desde esta misma carpeta: lo descarga.' }
  $e=Get-Content -LiteralPath $estadoF -Raw|ConvertFrom-Json
  if([int]$e.version -lt 14){ Parar 'Tienes instalada una version anterior del pack. Abre antes Instalar-Install.bat de esta carpeta.' }
  if((Huella $td) -ne $e.tienda){ Parar 'Otro programa ha cambiado las texturas instaladas. Vuelve a instalar el pack.' }
  if(-not $Que){
    Write-Host '  1 = Sacar las texturas a la carpeta mis-texturas'
    Write-Host '  2 = Poner en el juego las que haya cambiado'
    $r=([string](Read-Host "`nEscribe 1 o 2 y pulsa Enter")).Trim(); if($r -eq '1'){ $Que='sacar' } elseif($r -eq '2'){ $Que='poner' } else { Parar 'No has elegido 1 ni 2.' }
  }
  $tmp=Join-Path $Mods ('texturas-tmp-'+[Guid]::NewGuid().ToString('N').Substring(0,8)); New-Item -ItemType Directory -Force $tmp|Out-Null
  try {
    if($Que -eq 'sacar'){
      New-Item -ItemType Directory -Force $dir|Out-Null; $o=@{}
      if(Test-Path -LiteralPath $lista){ $j=Get-Content -LiteralPath $lista -Raw|ConvertFrom-Json; foreach($p in $j.PSObject.Properties){ $o[$p.Name]=$p.Value } }
      foreach($k in $tex.Keys){
        $f=Join-Path $dir "$k.png"; if((Test-Path -LiteralPath $f) -and $o[$k]){ Write-Host "  [YA ESTABA] $k.png (no la toco)"; continue }
        Correr $Vicerpf @('convert','--exe',$exe,'-o',$tmp,"$td\$($tex[$k])"); $x=@(Get-ChildItem -LiteralPath $tmp -Recurse -File -Filter "$($tex[$k]).png"); if($x.Count -ne 1){ Parar "No he podido sacar $k" }
        Move-Item -LiteralPath $x[0].FullName $f -Force; $o[$k]=Huella $f; Write-Host "  [OK] $k.png" -ForegroundColor Green
      }
      $o|ConvertTo-Json|Set-Content -LiteralPath $lista -Encoding UTF8
      Write-Host "`nLISTO. Edita los PNG de la carpeta:`n  $dir`nGuarda cada uno con el mismo nombre y tamano, y vuelve a abrir este programa con la opcion 2." -ForegroundColor Green
    } else {
      if(@(Get-Process vodka -ErrorAction SilentlyContinue).Count){ Parar 'El juego esta abierto. Cierralo primero.' }
      if(-not (Test-Path -LiteralPath $lista)){ Parar 'Primero usa la opcion 1 para sacar las texturas.' }
      $o=Get-Content -LiteralPath $lista -Raw|ConvertFrom-Json; $src=Join-Path $tmp 'src'; $ds=Join-Path $src $rel; New-Item -ItemType Directory -Force $ds|Out-Null; $n=0
      foreach($k in $tex.Keys){
        $f=Join-Path $dir "$k.png"; if(-not (Test-Path -LiteralPath $f) -or (Huella $f) -eq $o.$k){ continue }
        $m=Medida $f; if($m -ne '2048x2048'){ Parar "$k.png tiene que ser un PNG de 2048x2048 y es: $(if($m){ $m }else{ 'otro formato' })" }
        Copy-Item -LiteralPath $f (Join-Path $ds "$($tex[$k]).png"); $n++; Write-Host "  [CAMBIADA] $k.png"
      }
      if(-not $n){ Parar 'No has cambiado ninguna textura: todas estan igual que al sacarlas.' }
      Write-Host "`nMetiendo $n textura(s). Tarda alrededor de un minuto por cada una..."
      $out=Join-Path $tmp 'out'; Correr $Vicerpf @('mod','pack','--exe',$exe,'-o',$out,$rpf,$src); $nuevo=Join-Path $out $rel; if(-not (Test-Path -LiteralPath $nuevo)){ Parar 'vicerpf no ha montado el archivo. No se ha cambiado nada.' }
      $viejo=Join-Path $tmp 'anterior.ttpf'; $h=Huella $nuevo; Move-Item -LiteralPath $td $viejo
      try { Move-Item -LiteralPath $nuevo $td; $e.tienda=$h; $e|ConvertTo-Json|Set-Content -LiteralPath "$estadoF.tmp" -Encoding UTF8; Move-Item -LiteralPath "$estadoF.tmp" $estadoF -Force }
      catch { if(Test-Path -LiteralPath $td){ Remove-Item -LiteralPath $td }; Move-Item -LiteralPath $viejo $td; throw }
      Write-Host "`nLISTO. Abre el juego para ver los cambios. Para volver a las texturas del pack: Quitar-Uninstall.bat y despues Instalar-Install.bat." -ForegroundColor Green
    }
  } finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
  exit 0
} catch { Write-Host "`n$($_.Exception.Message)" -ForegroundColor Red; exit 1 }
