# Pack Universidad de Chile para GTA VI - instalador
# Creado por Matiasdelbulla. Basado en el instalador del pack de camisetas de Mixmad.
# Viste con la ropa de la U prendas que el juego ya trae. No cambia los archivos originales del juego.
param([switch]$Quitar,[switch]$Revisar,[string]$Vodka,[string]$Juego,[string]$Vicerpf,[string]$Mods,[switch]$SinPreguntas,[switch]$SinConjuntos,[ValidateSet('auto','es','en')][string]$Idioma='auto')
$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$aqui=$PSScriptRoot
$version=15
$zipUrl='https://github.com/0x000NULL/vicerpf/releases/download/v0.9.8/vicerpf-v0.9.8-windows-x64.zip'
$zipSha='01629656fb641089729c09b0bc1877943507cedcb6e7145b6b042a827081f1d8'
# Cargador de vicerpf 0.2.5 (MIT): el primero que probamos que lee archivos sueltos de dentro de los archivos del juego
$dllUrl='https://github.com/0x000NULL/vicerpf-modloader/releases/download/v0.2.5/vicerpf_mods.dll'
$dllSha='345c13d16087f68435574a35525fad9b110b6db51bbcfe0513bc300c277df789'
# vicerpf sin listas de nombres propias del usuario: asi los archivos salen siempre con el mismo nombre
$env:VICERPF_NAMES=Join-Path $aqui 'sin-lista.txt'; $env:VICERPF_PLUGINS=Join-Path $aqui 'sin-plugins'

# Camisetas. id = ficha de estampado del juego; antes = lo que tiene en el juego 1.0.2.1; th = textura de color; rh = relieve de tela
$camisetas=@(
 @{eq='U. de Chile';   q='Jason';id='0x623ACFE7';antes=@('a401af7713b997a3');th='d7486fc3fec21059';rh='6dfb513362334099'},
 @{eq='U. de Chile';   q='Lucia';id='0x2C17991B';antes=@('d591ed9108dae640');th='c143532a909a6fed';rh='8cf0cf73c88cd2e9'})
# Prendas pintadas enteras (buzos, pantalones y poleras cortas): color, franjas, punos y escudos van en la textura
$completas=@(
 @{id='0x71BFEAD3';o=1026112;th='a2b928be94be81c1';antes=@('17ba1845340a5bcc')},
 @{id='0xABAB254C';o=1009152;th='d798ec6957ee103d';antes=@('cb5ac0ddea8160a4','b79e95d4586bf0ab')},
 @{id='0xD5D9266D';o=433152;th='8ac1e521a8f88455';antes=@('ec41bdc46112ebf2','ec41bdc46112ebf2')},
 @{id='0x2801E760';o=426432;th='9462ec5bb3475eed';antes=@('f9ffee6784ee175f')},
 @{id='0x83CE76AB';o=72832;th='948fb93e2f14bb6d';antes=@('faa856c7954ceb74')},
 @{id='0x52C5621E';o=1787392;th='7143fc7b2235b63d';antes=@('4499d3e3befe9094')},
 @{id='0xC5E064BA';o=1104512;th='b4499ed3a734b991';antes=@('acbd5140d6ec759d','e8c6a8babff47be9')},
 @{id='0x19E814F7';o=1095872;th='2ee0092486f6e175';antes=@('e6110049f58356d8','684a2b1a28abf7ae')},
 @{id='0x516AADFA';o=494912;th='f01cc1532b01b899';antes=@('1b7448d37a487474')},
 @{id='0x62EA8F2C';o=476032;th='4acdf9ab11d72ba9';antes=@('b23a8a2017803627','5a0399bd1f4cb777')},
 @{id='0xDF38710F';o=969152;th='5f840584c7b98209';antes=@('1f285a4e57ae71f4')},
 @{id='0xDFA366CA';o=544192;th='10f0e99d351cee99';antes=@('ab8feb3441fd0488')})
$vacia='165efe18fc490c35'
$tienda='decorations_1_3.ttpf'
# Las texturas van ya convertidas (BC7): se anaden al final de una copia del archivo del juego 1.0.2.1 y se actualiza su indice
$texturas=@{'camisetas-indice.bin'='231d9292752263fa5f149c858e8caf9dfde5b1f717ed8de41a2559691cd37c31';'texturas-u.bin'='6635f78a97c35786a7a9ed5ce8d54464691a7de122b8eca9e1d9c0f27c651ff6'}
$tiendaSha='d00b9169532be3ae85fd71590f47d6ede62d8bb52baf4ab5f924eee6cf74ef66'
$catRel='pack\wardrobe000\data\itemdatabase\catalog_shop_sp.rpf'
$spRel='pack\wardrobe000\data\itemdatabase\catalog_sp.rpf'
# Sin otro mod de ropa no existe la carpeta wardrobe000: los catalogos originales estan dentro de este archivo del juego.
# Se sacan de ahi (unos 6 MB), se cambian y se dejan sueltos en mods\loose, donde los lee el cargador.
$s0Rel='pack\story000\story000.rpf'
$dentro=@{sp='f2ff6f6f5c5564c9';tienda='382bc5c70ead9405'}
$suRel='loose\camisetas-futbol-mixmad\story000\data\itemdatabase'
# Prendas que cada personaje tiene desde el principio de la historia: se ven como las camisetas del pack.
# percha = prenda inicial; item = camiseta del pack cuyo aspecto toma
# Conjuntos de la U: capas de estampado de otras prendas del juego. o = sitio en el archivo; antes = textura que debe tener; tex = la nuestra
$capasU=@(
 @{o=844352;antes='2602ab6090ee8ca0';tex='434e2df02f6a2c71'},
 @{o=833792;antes='8ae2854f90b43a23';tex='434e2df02f6a2c71'},
 @{o=834112;antes='6a057e239226b720';tex='f20f48d6b913e81d'},
 @{o=878592;antes='8ae2854f90b43a23';tex='434e2df02f6a2c71'})
# Cada pareja se intercambia: la primera se ve de la U y la segunda toma el aspecto que tenia la primera
$perchas=@(
 @{percha='C06D0400';item='5E662DA0'}, @{percha='5E662DA0';item='C06D0400'},
 @{percha='50266205';item='66593843'}, @{percha='66593843';item='50266205'},
 @{percha='36F36229';item='2CFDE87E'}, @{percha='2CFDE87E';item='36F36229'},
 @{percha='B49856C4';item='111BB2A0'}, @{percha='111BB2A0';item='B49856C4'},
 @{percha='6D55C601';item='6A6C0B25'}, @{percha='6A6C0B25';item='6D55C601'},
 @{percha='99834301';item='B2AE0785'}, @{percha='B2AE0785';item='99834301'},
 @{percha='8D2FBCF5';item='D764627A'}, @{percha='D764627A';item='8D2FBCF5'},
 @{percha='6C933D4F';item='D1F29AF7'}, @{percha='D1F29AF7';item='6C933D4F'},
 # chaqueta de Lucia: la Bigness comparte ficha entre dos colores; ambas quedan como la Bigness negra y blanca
 @{percha='E56150DD';item='83AF5914'}, @{percha='83AF5914';item='59700496'}, @{percha='9F35101F';item='59700496'},
 # la ficha del Bigness Popper Joggers la comparten varios colores: solo el azul y canela queda de la U
 @{percha='AE5DBC02';item='71B642C8'}, @{percha='9CAC189F';item='83E1E70B'}, @{percha='CAFB753D';item='E7A3AE8D'},
 @{percha='D78A2472';item='01B8F8CF'}, @{percha='3BEE6D39';item='0E041161'},
 # el gorro Drip Drops de Jason comparte ficha con el de Lucia
 @{percha='5B8E24C7';item='0CA46B36'})
$enES=if($Idioma -eq 'auto'){ (Get-UICulture).TwoLetterISOLanguageName -eq 'es' } else { $Idioma -eq 'es' }
function T($es,$en){ if($enES){ $es } else { $en } }
function Parar($t){ throw ((T 'PARADO: ' 'STOPPED: ')+$t) }
function Ok($t){ Write-Host "  [OK]    $t" -ForegroundColor Green }
function Aviso($t){ Write-Host ((T "  [AVISO] " "  [NOTE]  ")+$t) -ForegroundColor Yellow }
function Falta($t){ Write-Host ((T "  [FALTA] " "  [MISSING] ")+$t) -ForegroundColor Red; $script:faltan++ }
function Pedir-Ruta($que,$archivo){
  if($SinPreguntas){ return '' }
  Write-Host (T "`nNo encuentro $que. Arrastra aqui la carpeta que contiene $archivo y pulsa Enter:" "`nCannot find $que. Drag the folder that contains $archivo here and press Enter:")
  for($i=0;$i -lt 3;$i++){
    $r=([string](Read-Host)).Trim().Trim('"',"'"); if(-not $r){ return '' }
    if($r -like "*\$archivo"){ $r=Split-Path $r }
    if(Test-Path -LiteralPath (Join-Path $r $archivo)){ return $r }
    Write-Host (T "Ahi no esta $archivo. Prueba con otra carpeta:" "$archivo is not there. Try another folder:") -ForegroundColor Yellow
  }
  return ''
}
function Huella($f){ (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash }
function Correr($exe,[string[]]$a,$salida){
  $i=New-Object Diagnostics.ProcessStartInfo; $i.FileName=$exe; $i.Arguments=(($a|ForEach-Object{'"'+$_.TrimEnd('\')+'"'}) -join ' ')
  $i.UseShellExecute=$false; $i.RedirectStandardOutput=$true; $i.RedirectStandardError=$true; $i.CreateNoWindow=$true
  $p=[Diagnostics.Process]::Start($i); $e=$p.StandardError.ReadToEndAsync()
  if($salida){ $s=[IO.File]::Create($salida); try{ $p.StandardOutput.BaseStream.CopyTo($s) } finally { $s.Close() } } else { $null=$p.StandardOutput.ReadToEnd() }
  $p.WaitForExit(); if($p.ExitCode -ne 0){ Parar ((T "vicerpf ha fallado: " "vicerpf failed: ")+$e.Result.Trim()) }
}
function H64($h){ [Convert]::ToUInt64($h,16) }
$malDatos=(T 'Los datos del juego no son los esperados. Seguramente tu version del juego no es la 1.0.2.1, o otro mod ha cambiado esas camisetas. No se ha cambiado nada.' 'The game data is not what was expected. Your game version is probably not 1.0.2.1, or another mod changed those shirts. Nothing was changed.')

# Pone en las fichas de estampado de camisetas y buzos el estampado completo (copiado de una camiseta de futbol del juego),
# con nuestra textura de color y nuestro relieve de tela. Lo localiza todo por sus identificadores y lo comprueba antes.
function Ajustar-Presets($f){
  $b=[IO.File]::ReadAllBytes($f); $lat=[Text.Encoding]::GetEncoding(28591); $t=$lat.GetString($b)
  $unico={ param([byte[]]$clave) $k=$lat.GetString($clave); $x=$t.IndexOf($k,[StringComparison]::Ordinal)
    if($x -lt 0 -or $t.IndexOf($k,$x+1,[StringComparison]::Ordinal) -ge 0){ Parar $malDatos }; $x }
  $ptr={ param($o) [int64]($b[$o+0xa7])+256*[int64][BitConverter]::ToUInt32($b,$o+0xa8) }
  $ide=New-Object byte[] 48; foreach($q in 0,20,40){ [BitConverter]::GetBytes([single]1).CopyTo($ide,$q) }
  # plantilla: ficha 0xDA634986 y su capa (empieza 8 bytes antes de su textura 95403848dbe9f534)
  $md=& $unico ([BitConverter]::GetBytes([uint32]'0xDA634986')); $mc=& $unico ([BitConverter]::GetBytes((H64 '95403848dbe9f534')))
  $rm=$md-4; $lm=$mc-8
  if(-not ($b[$rm+0x90] -eq 99 -and $b[$rm+0x91] -eq 71 -and $b[$rm+0x92] -eq 98)){ Parar $malDatos }
  $capa=New-Object byte[] 0x140; [Array]::Copy($b,$lm,$capa,0,0x140)
  if(([BitConverter]::ToString($capa,0x34,8)) -ne '80-80-FF-FF-00-96-00-FF'){ Parar $malDatos }
  $cs=[BitConverter]::ToString($capa); $fl=$cs.IndexOf('00-80-60-00'); if($fl -lt 0 -or $cs.IndexOf('00-80-60-00',$fl+1) -ge 0 -or $fl % 3){ Parar $malDatos }; $fl=$fl/3
  $cab=New-Object byte[] 0x98; [Array]::Copy($b,$rm+8,$cab,0,0x98)
  $pm=& $ptr $md; $plan=@()
  foreach($p in @($camisetas)+@($completas)){
    $o=& $unico ([BitConverter]::GetBytes([uint32]$p.id)); $n=[BitConverter]::ToInt32($b,$o+0x9c)
    if($n -ne $p.antes.Count){ Parar $malDatos }
    for($c=0;$c -lt $n;$c++){ $l=$mc+16*((& $ptr $o)-$pm)+0x140*$c-8; if($p.o){ $l=$p.o+0x140*$c }
      if($l -lt 0 -or $l+0x140 -gt $b.Length -or [BitConverter]::ToUInt64($b,$l+8) -ne (H64 $p.antes[$c])){ Parar $malDatos }
      $plan+=@{r=$o-4;l=$l;p=$p;c=$c} }
  }
  foreach($x in $plan){
    # cada prenda conserva su numero de capa (+8) y su tipo de prenda (+0x6c)
    $r8=New-Object byte[] 4; [Array]::Copy($b,$x.r+8,$r8,0,4); $tp=New-Object byte[] 4; [Array]::Copy($b,$x.r+0x6c,$tp,0,4)
    $cab.CopyTo($b,$x.r+8); $r8.CopyTo($b,$x.r+8); $tp.CopyTo($b,$x.r+0x6c); $ide.CopyTo($b,$x.r+0x20); $capa.CopyTo($b,$x.l); $ide.CopyTo($b,$x.l+0xe0)
    if($x.p.rh){ # camiseta: color + relieve de tela (el relieve a 1024, mas ligero)
      $b[$x.r+0x91]=98; $b[$x.r+0x98]=0; $b[$x.r+0x99]=4
      [BitConverter]::GetBytes((H64 $x.p.th)).CopyTo($b,$x.l+8); [BitConverter]::GetBytes((H64 $x.p.rh)).CopyTo($b,$x.l+0x10)
      ([byte[]](0,0,0,0,0,0xC8,0,0xFF)).CopyTo($b,$x.l+0x34); ([byte[]](0,0x82,0x40,0)).CopyTo($b,$x.l+$fl)
    } else { # buzo, pantalon o polera corta: solo color; la segunda capa, si la hay, queda transparente
      ([byte[]](99,71,71,71,71)).CopyTo($b,$x.r+0x90); ([byte[]](0,2,0,2)).CopyTo($b,$x.r+0x98)
      $tx=$x.p.th; if($x.c -gt 0){ $tx=$vacia }
      [BitConverter]::GetBytes((H64 $tx)).CopyTo($b,$x.l+8); (New-Object byte[] 32).CopyTo($b,$x.l+0x10)
      ([byte[]](0,0,0,0,0,0,0,0,0,0xAA,0,0xFF,0,0,0,0,0,0,0,0)).CopyTo($b,$x.l+0x30); (New-Object byte[] 12).CopyTo($b,$x.l+0x44); ([byte[]](0,0,0x40,0)).CopyTo($b,$x.l+$fl)
    }
  }
  [IO.File]::WriteAllBytes($f,$b)
}
# Pone el escudo de la U en gorros, shorts y chaquetas: misma posicion que el logo que traian
function Ajustar-Conjuntos($f){
  $b=[IO.File]::ReadAllBytes($f)
  foreach($c in $capasU){ if($c.o+0x140 -gt $b.Length -or ([BitConverter]::ToString($b,$c.o+8,8) -replace '-','').ToLower() -ne $c.antes){ Parar $malDatos } }
  foreach($c in $capasU){
    [BitConverter]::GetBytes((H64 $c.tex)).CopyTo($b,$c.o+8); (New-Object byte[] 32).CopyTo($b,$c.o+0x10)
    ([byte[]](0,0,0,0,0,0,0,0,0,0xAA,0,0xFF,0,0,0,0,0,0,0,0)).CopyTo($b,$c.o+0x30); (New-Object byte[] 12).CopyTo($b,$c.o+0x44)
    ([byte[]](0,0,0x40,0)).CopyTo($b,$c.o+0xd0)
  }
  [IO.File]::WriteAllBytes($f,$b)
}
# Monta decorations_1_3: indice nuevo + cuerpo original + texturas del pack. Al final comprueba la huella del resultado.
function Montar-Texturas($orig,$dest){
  $g=New-Object IO.Compression.GZipStream([IO.File]::OpenRead((Join-Path $aqui 'texturas\camisetas-indice.bin')),[IO.Compression.CompressionMode]::Decompress)
  $ms=New-Object IO.MemoryStream; try{ $g.CopyTo($ms) } finally { $g.Close() }; $p=$ms.ToArray()
  $h=[BitConverter]::ToInt32($p,0); $nh=[BitConverter]::ToInt32($p,4); $ns=[BitConverter]::ToInt32($p,8)
  if((Get-Item -LiteralPath $orig).Length -ne [BitConverter]::ToInt32($p,12)){ Parar $malDatos }
  $fo=[IO.File]::OpenRead($orig); $fd=[IO.File]::Create($dest); try {
    $c=New-Object byte[] $h; $l=0; while($l -lt $h){ $r=$fo.Read($c,$l,$h-$l); if($r -le 0){ Parar $malDatos }; $l+=$r }
    $n=New-Object byte[] $nh; [Array]::Copy($p,16+8*$ns,$n,0,$nh)
    for($i=0;$i -lt $ns;$i++){
      $o=[BitConverter]::ToInt32($p,16+8*$i); $d=[BitConverter]::ToInt32($p,20+8*$i); $e=$nh; if($i+1 -lt $ns){ $e=[BitConverter]::ToInt32($p,24+8*$i) }
      $a=[Math]::Max($o,$d); $z=[Math]::Min($e,$h+$d); for($k=$a;$k -lt $z;$k++){ $n[$k]=($n[$k]+$c[$k-$d]) -band 255 }
    }
    $fd.Write($n,0,$nh); $fo.CopyTo($fd,4MB)
    foreach($q in ,'texturas-u.bin'){ $ft=[IO.File]::OpenRead((Join-Path $aqui "texturas\$q")); try{ $ft.CopyTo($fd,4MB) } finally { $ft.Close() } }
  } finally { $fo.Close(); $fd.Close() }
  if((Huella $dest) -ne $tiendaSha){ Parar $malDatos }
}
# Da a cada prenda inicial el aspecto de una camiseta del pack (campo de aspecto, a 0x20 de su identificador)
function Ajustar-Aspecto($f){
  $b=[IO.File]::ReadAllBytes($f); $lat=[Text.Encoding]::GetEncoding(28591); $t=$lat.GetString($b)
  $u={ param($h) ,[BitConverter]::GetBytes([Convert]::ToUInt32($h,16)) }
  foreach($p in $perchas){
    $k=$lat.GetString([byte[]](& $u $p.percha)); $h=$lat.GetString([byte[]](& $u 'C2286F01')); $o=-1; $x=-1
    while(($x=$t.IndexOf($k,$x+1,[StringComparison]::Ordinal)) -ge 0){ if([string]::CompareOrdinal($t,$x+8,$h,0,4) -eq 0){ if($o -ge 0){ Parar $malDatos }; $o=$x } }
    if($o -lt 0){ Parar $malDatos }
    if([BitConverter]::ToUInt32($b,$o+0x20) -ne [Convert]::ToUInt32($p.percha,16)){ Parar $malDatos }
    (& $u $p.item).CopyTo($b,$o+0x20)
  }
  [IO.File]::WriteAllBytes($f,$b)
}
# --- nombres, iconos, pestanas y conjuntos (version 15)
# id = prenda; ic = su icono en iconos\ (y el gris, _grey); n y d = nombre y detalle en textos\; t, tk, g, gk = identificadores de los dos iconos
$prendas=@(
 @{id='C06D0400';ic='udch_ico_j_polera';n='117C8977';d='0204CEBD';t='FE3059C9';tk='a5cb5184502ea9c9';g='DD3A9E9F';gk='ab934fb1e516d217'},
 @{id='EBC361FB';ic='udch_ico_j_poleron';n='172F0D39';d='0ACFAAA7';t='A053C82E';tk='1cae409c414f2790';g='DFA8C402';gk='6dad296867395acd'},
 @{id='50266205';ic='udch_ico_j_chaqueta';n='48E77888';d='473F7683';t='2354B850';tk='b4c0754095190136';g='71FE5287';gk='10ce0bbb1d90be45'},
 @{id='F2038834';ic='udch_ico_j_ajustado';n='F1CF03AA';d='795D4496';t='F6281D29';tk='b333ea044a502e08';g='6A5E9238';gk='e9382cdf5596d504'},
 @{id='0A2F89BC';ic='udch_ico_j_completo';n='A5DBE201';d='0CEE95CB';t='62954E82';tk='c4950ccf50e44946';g='8F192EB8';gk='562a3f75d2e8152d'},
 @{id='0EF64932';ic='udch_ico_j_short';n='7B9ABEC5';d='94D2C036';t='98B54CDE';tk='a5b9e4ababae0e1d';g='12788779';gk='0b7326c62ae1be36'},
 @{id='C94A8A45';ic='udch_ico_j_gorro';n='9B4F5275';d='84D512B9';t='D56680AB';tk='88c94ad87253dd83';g='8CAACE6A';gk='7927f63d6e811bac'},
 @{id='36F36229';ic='udch_ico_l_corta';n='5E11B0FA';d='EA1FEBE0';t='C78ED42B';tk='9303e78934eac224';g='3ACD8A4B';gk='ae28310e6146daab'},
 @{id='B49856C4';ic='udch_ico_l_larga';n='A40BB380';d='41567CB6';t='9597757D';tk='5cd4fc738e75eb3f';g='2D45445F';gk='b2e772da959c8da6'},
 @{id='6D55C601';ic='udch_ico_l_poleron';n='D66C6BE8';d='36B0A70A';t='E97AA4ED';tk='a7618d0e0def38c0';g='425510D5';gk='ddd730bf640d1ae2'},
 @{id='E56150DD';ic='udch_ico_l_chaqueta';n='8D0058C1';d='93FE4C03';t='E5E65086';tk='2cfdc0531c97ed8e';g='52CA0735';gk='4924de04db92be27'},
 @{id='99834301';ic='udch_ico_l_ajustado';n='307050A7';d='E5F7918D';t='703BE582';tk='6c8b242c9daa42f4';g='22F8B2D8';gk='30c954e86b7cbcad'},
 @{id='D4FE0A26';ic='udch_ico_l_completo';n='5B920876';d='A78E1440';t='90522D95';tk='b0c407484430a5bd';g='A557C707';gk='b9a1fdec6c0edcd3'},
 @{id='6C933D4F';ic='udch_ico_l_short';n='857512F1';d='336114B9';t='CC2501A8';tk='36acf3d13575af2c';g='848285E0';gk='546487599254c4c1'},
 @{id='8D2FBCF5';ic='udch_ico_l_gorro';n='8520DA9B';d='689F8378';t='E4BCF557';tk='c4172f7e4b22b9c6';g='698EA39C';gk='ae7b4056ed4edee0'},
 @{id='CA04EC0E';ic='udch_ico_l_visera';n='058E8714';d='DE13E3A7';t='92598EFE';tk='e942d1383dd85c0c';g='3D1CA09D';gk='df4569e948ead6f5'},
 @{id='F91368EC';ic='udch_ico_l_bikini_a';n='89B3B013';d='0F5E9D7E';t='DB8E7362';tk='b57b50b3c7abb1cc';g='D877C505';gk='dbf6124304c2562f'},
 @{id='D4FFD87F';ic='udch_ico_l_bikini_b';n='67556B4F';d='36346B29';t='E602884A';tk='a930bae7db955cab';g='F28D2455';gk='37f10694d2eb4de5'})
$idiomas=@('american','french','german','italian','spanish','mexican','brazilian','polish','russian','korean','chinesetrad','chinesesimp','japanese')
$tablas=@('464d680849abc702','5d9e90b6d1695111','0691181643bace08')
# Pestanas "Universidad de Chile" del armario. molde = pestana del juego que se copia
$pestanas=@(
 @{armario='584369CB';grupo='F037FB2C';molde='4700F4D0';id='45707DF6';items=@('C06D0400','EBC361FB','50266205')},
 @{armario='584369CB';grupo='9429D50A';molde='0A633E21';id='A63AC3DD';items=@('F2038834','0A2F89BC','0EF64932')},
 @{armario='D1F7F979';grupo='F037FB2C';molde='A3B7021E';id='45707DF6';items=@('36F36229','B49856C4','6D55C601','E56150DD','F91368EC')},
 @{armario='D1F7F979';grupo='9429D50A';molde='0A633E21';id='A63AC3DD';items=@('99834301','D4FE0A26','6C933D4F','D4FFD87F')})
# Conjuntos completos: id = conjunto del juego que se cambia; cada cambio es prenda del juego, prenda de la U, su estado y los tipos de prenda (antes, despues)
$conjuntos=@(
 @{id='C5D3E806';n=5;cambios=@(@('D2BA9108','50266205','Base','B82D0DBA','B82D0DBA'),@('0691474E','F2038834','Base','917311A8','1D4C528A'),@('8AEF46D1','C06D0400','Base','3F50F104','B7174333'),@('1CD3F55F','C94A8A45','Base','7B420F92','9925C067'))},
 @{id='7DFBD857';n=4;cambios=@(@('2A8B7F69','EBC361FB','0x9ED83011','34596CE1','70D4BE6A'),@('5FE979FD','0A2F89BC','Base','917311A8','1D4C528A'),@('AFA93E24','C94A8A45','Base','4E347DC1','9925C067'))},
 @{id='9C909580';n=4;cambios=@(@('7DFEECF4','C06D0400','Base','3F50F104','B7174333'),@('2546D5D7','0EF64932','Base','917311A8','917311A8'))},
 @{id='FCFFDA47';n=4;cambios=@(@('72E4D70B','E56150DD','Base','A997270C','B82D0DBA'),@('5EB0078F','CA04EC0E','Base','768BC00A','9925C067'),@('555FBAA7','99834301','Base','1D4C528A','1D4C528A'))},
 @{id='130C8660';n=3;sinTipos=$true;cambios=@(@('D1F29AF7','D4FE0A26','Base'),@('E92BE115','6D55C601','0xD859B1DC'))},
 @{id='CBBD77BB';n=4;cambios=@(@('DE507221','36F36229','Base','B7174333','B7174333'),@('733D559A','6C933D4F','Base','4E347DC1','917311A8'))},
 @{id='E92E32A4';n=2;cambios=@(@('EC27A5EC','F91368EC','Base','AC82AD6B','A997270C'),@('47829BD4','D4FFD87F','Base','D7C6BADD','768BC00A'))})
$kitsRel='packs.rpf\packs\base\data\character_kits_streamed.zmt'
$uiRel='data\ttdb\ui\ttdb_ui.ttpf'

function Leer-Xml($f){ $d=New-Object System.Xml.XmlDocument; $d.PreserveWhitespace=$true; $d.Load($f); ,$d }
function Guardar-Xml($d,$f){ $c=New-Object System.Xml.XmlWriterSettings; $c.Encoding=New-Object System.Text.UTF8Encoding($false); $w=[System.Xml.XmlWriter]::Create($f,$c); try{ $d.Save($w) } finally { $w.Close() } }
function Uno($nodos){ $l=@($nodos); if($l.Count -ne 1){ Parar $malDatos }; $l[0] }
function Armario($d,$id){ Uno $d.SelectNodes("//Item[_0x38E4FA9C='0x$id']") }
# Paso 1: saca las prendas de la U de sus pestanas de siempre y apunta en el indice su pestana nueva
function Armario-Quitar($f){
  $d=Leer-Xml $f
  foreach($p in $pestanas){
    $a=Armario $d $p.armario; $m=Uno $d.SelectNodes("/*/_0xE85AA04F/Item[kEY='0x$($p.armario)']/_0xA8A86A60")
    foreach($i in $p.items){
      foreach($x in @($a.SelectNodes(".//Item[@type='_0x2A3854F6' and kEY='0x$i']"))){ $x.SetAttribute('delete','1') }
      $e=@($m.SelectNodes("./Item[_0xD3B360C4='0x$i']")); if($e.Count -gt 1){ Parar $malDatos }
      if($e.Count){ $e[0].SelectSingleNode('./_0xC4FE8AF4').InnerText="0x$($p.id)" }
    }
  }
  Guardar-Xml $d $f
}
# Paso 2: anade las pestanas nuevas, y al indice las prendas que no estaban
function Armario-Poner($f){
  $d=Leer-Xml $f
  foreach($p in $pestanas){
    $g=Uno (Armario $d $p.armario).SelectNodes(".//Item[@type='_0x89140876' and kEY='0x$($p.grupo)']/_0x60744126")
    $c=(Uno $g.SelectNodes("./Item[kEY='0x$($p.molde)']")).CloneNode($true); $c.SetAttribute('new','1'); $c.SelectSingleNode('./kEY').InnerText="0x$($p.id)"
    $it=@($c.SelectNodes('./_0x4DF9D633/Item')); if($it.Count -lt $p.items.Count){ Parar $malDatos }
    for($k=0;$k -lt $p.items.Count;$k++){ $it[$k].SelectSingleNode('./kEY').InnerText="0x$($p.items[$k])" }
    $null=$g.InsertBefore($c,(@($g.SelectNodes('./Item'))[0])); $g.SetAttribute('n',[string]@($g.SelectNodes('./Item')).Count)
    $m=Uno $d.SelectNodes("/*/_0xE85AA04F/Item[kEY='0x$($p.armario)']/_0xA8A86A60")
    foreach($i in $p.items){
      if(@($m.SelectNodes("./Item[_0xD3B360C4='0x$i']")).Count){ continue }
      $v=[Convert]::ToUInt32($i,16); $s=$null; $ult=$null
      foreach($x in $m.SelectNodes('./Item')){ $ult=$x; if([Convert]::ToUInt32($x.SelectSingleNode('./_0xD3B360C4').InnerText.Substring(2),16) -gt $v){ $s=$x; break } }
      $n=$ult.CloneNode($true); $n.SetAttribute('new','1'); $n.SelectSingleNode('./_0xD3B360C4').InnerText="0x$i"; $n.SelectSingleNode('./_0xC4FE8AF4').InnerText="0x$($p.id)"
      if($s){ $null=$m.InsertBefore($n,$s) } else { $null=$m.InsertAfter($n,$ult) }; $m.SetAttribute('n',[string]@($m.SelectNodes('./Item')).Count)
    }
  }
  Guardar-Xml $d $f
}
# Paso 3: quita de las pestanas nuevas lo que sobraba del molde
function Armario-Limpiar($f){
  $d=Leer-Xml $f
  foreach($p in $pestanas){
    $c=Uno (Armario $d $p.armario).SelectNodes(".//Item[@type='_0x89140876' and kEY='0x$($p.id)']"); $q=0
    foreach($x in @($c.SelectNodes('./_0x4DF9D633/Item'))){ if($p.items -contains $x.SelectSingleNode('./kEY').InnerText.Substring(2)){ $q++ } else { $x.SetAttribute('delete','1') } }
    if($q -ne $p.items.Count){ Parar $malDatos }
  }
  Guardar-Xml $d $f
}
# Fichas de nombre e icono de catalog_sp. Son textos de 55 MB: se trabajan como texto, no como arbol
$fichaIni='<Item type="_0x00000106">'
function Zona-Fichas($x){ $i=$x.IndexOf('<_0x50B297C8 ',[StringComparison]::Ordinal); $j=$x.IndexOf('</_0x50B297C8>',[StringComparison]::Ordinal); if($i -lt 0 -or $j -lt $i){ Parar $malDatos }; $i,$j }
function Ficha($x,$id){
  $i,$j=Zona-Fichas $x; $k=$x.IndexOf("<_0x6098A50E>0x$id</_0x6098A50E>",$i,$j-$i,[StringComparison]::Ordinal); if($k -lt 0){ Parar $malDatos }
  $a=$x.LastIndexOf($fichaIni,$k,$k-$i,[StringComparison]::Ordinal); $m=[regex]::new('\n    </Item>').Match($x,$k); if($a -lt 0 -or -not $m.Success -or $m.Index -gt $j){ Parar $malDatos }
  $a,($m.Index+$m.Length)
}
function Fichas-Quitar($f){
  $x=[IO.File]::ReadAllText($f)
  foreach($p in $prendas){ $a,$b=Ficha $x $p.id; $x=$x.Insert($a+$fichaIni.Length-1,' delete="1"') }
  [IO.File]::WriteAllText($f,$x)
}
function Fichas-Poner($f,$molde){
  $x=[IO.File]::ReadAllText($f); $i,$j=Zona-Fichas $x
  $sitios=@([regex]::Matches($x.Substring($i,$j-$i),'<Item type="_0x00000106">\s*<_0x6098A50E>0x([0-9A-F]{8})')|ForEach-Object{ ,@([Convert]::ToUInt32($_.Groups[1].Value,16),($i+$_.Index)) })
  $sb=New-Object Text.StringBuilder; $pos=0; $k=0
  foreach($p in ($prendas|Sort-Object { [Convert]::ToUInt32($_.id,16) })){
    $v=[Convert]::ToUInt32($p.id,16); while($k -lt $sitios.Count -and $sitios[$k][0] -lt $v){ $k++ }
    if($k -ge $sitios.Count -or $sitios[$k][0] -eq $v){ Parar $malDatos }
    $n=$molde.Replace($fichaIni,'<Item type="_0x00000106" new="1">').Replace('0x02329F04',"0x$($p.id)").Replace('0x6EE436D7',"0x$($p.n)").Replace('0xB1904869',"0x$($p.d)")
    $n=$n.Replace('0xF961A1F6',"0x$($p.t)").Replace('ea724d7e8f2c76b7',$p.tk).Replace('0x9C3987CC',"0x$($p.g)").Replace('cc999247503e5b91',$p.gk)
    $n=$n.Replace('bb9947d5f2c01c6d','21ab8dca57810670').Replace('0xE200C9F1',"0x$($p.t)").Replace('b4f5acaa5b0dc1f5',$p.tk).Replace('0x0C7D4B6D','0x7AFDA43C')
    $null=$sb.Append($x,$pos,$sitios[$k][1]-$pos).Append($n).Append("`n    "); $pos=$sitios[$k][1]
  }
  $null=$sb.Append($x,$pos,$x.Length-$pos); $x=$sb.ToString()
  $x=[regex]::new('<_0x50B297C8 n="\d+">').Replace($x,"<_0x50B297C8 n=`"$($sitios.Count+$prendas.Count)`">",1)
  [IO.File]::WriteAllText($f,$x)
}
function Molde-Ficha($f){
  $x=[IO.File]::ReadAllText($f); $a,$b=Ficha $x '02329F04'; $m=$x.Substring($a,$b-$a)
  foreach($q in '0x6EE436D7','0xB1904869','0xF961A1F6','ea724d7e8f2c76b7','0x9C3987CC','cc999247503e5b91','0xE200C9F1','b4f5acaa5b0dc1f5','bb9947d5f2c01c6d','0x0C7D4B6D'){ if(-not $m.Contains($q)){ Parar $malDatos } }
  $m
}
function Kits-Cambiar($f){
  $x=[IO.File]::ReadAllText($f)
  foreach($c in $conjuntos){
    $m=[regex]::new("<Item type=`"_0xA9D57751`">\s*<_0x65121749>0x$($c.id)</_0x65121749>").Matches($x); if($m.Count -ne 1){ Parar $malDatos }
    $i=$x.IndexOf('<_0xFB5BB20D n="',$m[0].Index,[StringComparison]::Ordinal); $j=$x.IndexOf('</_0xFB5BB20D>',$i,[StringComparison]::Ordinal); $s=$x.Substring($i,$j-$i)
    if(-not $s.StartsWith("<_0xFB5BB20D n=`"$($c.n)`">")){ Parar $malDatos }
    foreach($q in $c.cambios){
      $r=[regex]::new("<_0x65121749>0x$($q[0])</_0x65121749>(\s*)<_0x3EADDCD7>[^<]*</_0x3EADDCD7>"); if($r.Matches($s).Count -ne 1){ Parar $malDatos }
      $s=$r.Replace($s,"<_0x65121749>0x$($q[1])</_0x65121749>`$1<_0x3EADDCD7>$($q[2])</_0x3EADDCD7>")
    }
    # el conjunto tambien lleva la lista de tipos de prenda que ocupa
    $a=$m[0].Index; $t=$x.Substring($a,$i-$a); $h='<_0x6098A50E>0x33045A8D</_0x6098A50E>'; $p=$t.IndexOf($h,[StringComparison]::Ordinal)
    if($c.sinTipos){ if($p -ge 0){ Parar $malDatos } } else {
      if($p -lt 0){ Parar $malDatos }; $z=$t.IndexOf('</_0x063FA3F2>',$p,[StringComparison]::Ordinal); $l=$t.Substring($p,$z-$p)
      foreach($q in $c.cambios){ if([regex]::Matches($l,"<Item>0x$($q[3])</Item>").Count -ne 1){ Parar $malDatos }; $l=$l.Replace("<Item>0x$($q[3])</Item>","<Item>#$($q[4])</Item>") }
      $t=$t.Substring(0,$p)+$l.Replace('<Item>#','<Item>0x')+$t.Substring($z)
    }
    $x=$x.Substring(0,$a)+$t+$s+$x.Substring($j)
  }
  [IO.File]::WriteAllText($f,$x)
}
# Convierte una entrada a texto y devuelve la ruta del .xml
function Sacar-Xml($de,$a){ Correr $Vicerpf @('convert','--exe',$exe,'-o',$a,$de); $x=@(Get-ChildItem -LiteralPath $a -Recurse -File -Filter '*.zmt.xml'); if($x.Count -ne 1){ Parar $malDatos }; $x[0].FullName }
# Aplica uno o varios pasos seguidos a un catalogo (carpeta $base, archivo $rel). Devuelve el catalogo terminado
function Por-Pasos($base,$rel,$nombre,[scriptblock[]]$pasos){
  $k=0; $de=$base
  foreach($p in $pasos){
    $k++; $x=Sacar-Xml (Join-Path $de $rel) (Join-Path $tmp "$nombre-x$k"); & $p $x
    $m=Join-Path $tmp "$nombre-m$k"; New-Item -ItemType Directory -Force (Join-Path $m $rel)|Out-Null; Move-Item -LiteralPath $x (Join-Path $m $rel)
    $o=Join-Path $tmp "$nombre-o$k"; Correr $Vicerpf @('mod','pack','--exe',$exe,$de,$m,'-o',$o); if(-not (Test-Path -LiteralPath (Join-Path $o $rel))){ Parar $malDatos }; $de=$o
  }
  Join-Path $de $rel
}
# Archivos grandes del juego que tambien cambia el pack. Si otro mod ya los cambiaba, se guarda el suyo en respaldo\
$grandes=[ordered]@{ui=$uiRel;packs='packs.rpf'}
function Base-De($q){
  if($est -and $est.$q){ if($est.$q.habia){ return (Join-Path $copia 'respaldo') } else { return $Juego } }
  if(Test-Path -LiteralPath (Join-Path $rpf $grandes[$q])){ return $rpf }
  $Juego
}
function Desinstalar {
    $e=Get-Content -LiteralPath $estadoF -Raw|ConvertFrom-Json
    $td=Join-Path $peds $tienda
    if((Test-Path -LiteralPath $datos) -and (Huella $datos) -ne $e.datos){ Parar (T 'Otro mod ha cambiado data.rpf despues de las camisetas. Quita antes ese mod (o vuelve a instalarlo despues). No se ha cambiado nada.' 'Another mod changed data.rpf after the shirts were installed. Remove that mod first (or reinstall it afterwards). Nothing was changed.') }
    if($e.habiaDatos){ if(-not (Test-Path -LiteralPath $respaldo)){ Parar (T "Falta la copia $respaldo" "The backup $respaldo is missing") }; Move-Item -LiteralPath $respaldo $datos -Force }
    elseif(Test-Path -LiteralPath $datos){ Remove-Item -LiteralPath $datos }
    if(Test-Path -LiteralPath $td){ if((Huella $td) -eq $e.tienda){ Remove-Item -LiteralPath $td } else { Aviso (T "$tienda lo ha cambiado otro mod: lo dejo." "$tienda was changed by another mod: leaving it.") } }
    $cm=Join-Path $rpf $catRel
    if($e.cat -and (Test-Path -LiteralPath $cm)){ if((Huella $cm) -eq $e.cat){ Remove-Item -LiteralPath $cm } else { Aviso (T "catalog_shop_sp lo ha cambiado otro mod: lo dejo." "catalog_shop_sp was changed by another mod: leaving it.") } }
    $sm=Join-Path $rpf $spRel
    if($e.sp -and (Test-Path -LiteralPath $sm)){ if((Huella $sm) -eq $e.sp){ Remove-Item -LiteralPath $sm } else { Aviso (T "catalog_sp lo ha cambiado otro mod: lo dejo." "catalog_sp was changed by another mod: leaving it.") } }
    foreach($q in $grandes.Keys){ if($e.$q){
      $g=Join-Path $rpf $grandes[$q]; $gr=Join-Path (Join-Path $copia 'respaldo') $grandes[$q]
      if((Test-Path -LiteralPath $g) -and (Huella $g) -ne $e.$q.hash){ Aviso (T "$($grandes[$q]) lo ha cambiado otro mod: lo dejo." "$($grandes[$q]) was changed by another mod: leaving it."); continue }
      if(Test-Path -LiteralPath $g){ Remove-Item -LiteralPath $g }
      if($e.$q.habia -and (Test-Path -LiteralPath $gr)){ Move-Item -LiteralPath $gr $g }
    } }
    if($e.modo -eq 'suelto'){
      $ls=Join-Path $Mods 'loose\camisetas-futbol-mixmad'; if(Test-Path -LiteralPath $ls){ Remove-Item -LiteralPath $ls -Recurse -Force }
      $lp=Join-Path $Mods 'loose'; if((Test-Path -LiteralPath $lp) -and -not (Get-ChildItem -LiteralPath $lp -Force)){ Remove-Item -LiteralPath $lp }
    }
    if($e.dllAntes -and (Test-Path -LiteralPath $dllCopia)){
      if((Test-Path -LiteralPath $dll) -and (Huella $dll) -eq $dllSha){ Move-Item -LiteralPath $dllCopia $dll -Force } else { Aviso (T 'El cargador ha cambiado despues: lo dejo como esta.' 'The loader changed afterwards: leaving it as it is.') }
    }
    Remove-Item -LiteralPath $estadoF
}
# El cargador sabe leer archivos sueltos (desde 0.2.x)?
function Lee-Sueltos($f){ [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($f)).Contains("l`0o`0o`0s`0e`0") }
try {
  $faltan=0
  Write-Host (T "`n=== Pack Universidad de Chile para GTA VI ===" "`n=== Universidad de Chile Pack for GTA VI ===") -ForegroundColor Cyan
  Write-Host (T "    Creado por Matiasdelbulla (basado en el instalador de Mixmad)`n" "    Created by Matiasdelbulla (based on Mixmad's installer)`n")
  # --- rutas
  $cfg=$null; $cf=Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'
  if(Test-Path -LiteralPath $cf){ try{ $cfg=(Get-Content -LiteralPath $cf -Raw -Encoding UTF8|ConvertFrom-Json).paths }catch{} }
  if(-not $Vodka -and $cfg -and $cfg.larpExe){ $Vodka=Split-Path $cfg.larpExe }
  if(-not $Vodka -or -not (Test-Path -LiteralPath (Join-Path $Vodka 'vodka.exe'))){ $Vodka=Pedir-Ruta 'VODKA' 'vodka.exe' }
  if(-not $Vodka -or -not (Test-Path -LiteralPath (Join-Path $Vodka 'vodka.exe'))){ Parar (T 'No encuentro vodka.exe. Este mod esta hecho para VODKA.' 'Cannot find vodka.exe. This mod is made for VODKA.') }
  if(-not $Mods){ $Mods=Join-Path $Vodka 'mods'; if($cfg -and $cfg.modsDir -and $cfg.larpExe -and ((Split-Path $cfg.larpExe) -eq $Vodka)){ $Mods=$cfg.modsDir } }
  $rpf=Join-Path $Mods 'rpf'; $peds=Join-Path $rpf 'data\ttdb\peds'; $datos=Join-Path $rpf 'data.rpf'
  $copia=Join-Path $Mods 'camisetas-futbol-mixmad'; $estadoF=Join-Path $copia 'estado.json'; $respaldo=Join-Path $copia 'data.rpf.original'
  $dll=Join-Path $Mods 'vicerpf_mods.dll'; $dllCopia=Join-Path $copia 'vicerpf_mods.dll.original'
  $abierto=@(Get-Process vodka -ErrorAction SilentlyContinue|Where-Object{ -not $_.Path -or $_.Path -eq (Join-Path $Vodka 'vodka.exe') }).Count -gt 0

  if($Quitar){
    if($abierto){ Parar (T 'Cierra el juego primero.' 'Close the game first.') }
    if(-not (Test-Path -LiteralPath $estadoF)){ Write-Host (T 'El pack no esta instalado.' 'The pack is not installed.'); exit 0 }
    Desinstalar; Write-Host (T 'Pack quitado. Todo queda como antes. Creado por Matiasdelbulla.' 'Pack removed. Everything is back as it was. Created by Matiasdelbulla.') -ForegroundColor Green; exit 0
  }

  if(-not $Juego -and $cfg){ $Juego=$cfg.gameDir }
  if(-not $Juego -or -not (Test-Path -LiteralPath (Join-Path $Juego 'game_scarlett_master.exe'))){ $Juego=Pedir-Ruta (T 'el juego' 'the game') 'game_scarlett_master.exe' }

  # --- revision
  Write-Host (T 'Revisando lo que hace falta:' 'Checking what is needed:')
  Ok "VODKA: $Vodka"
  if($Juego -and (Test-Path -LiteralPath (Join-Path $Juego 'game_scarlett_master.exe'))){ Ok (T "Juego: $Juego" "Game: $Juego") } else { Falta (T 'Carpeta del juego (la que tiene game_scarlett_master.exe)' 'Game folder (the one with game_scarlett_master.exe)'); $Juego=$null }
  if($Juego){ foreach($n in 'data.rpf','packs.rpf',$uiRel,"data\ttdb\peds\$tienda"){ if(-not (Test-Path -LiteralPath (Join-Path $Juego $n))){ Falta (T "Archivo del juego: $n" "Game file: $n") } }
    $f=Join-Path $Juego "data\ttdb\peds\$tienda"; if((Test-Path -LiteralPath $f) -and (Get-Item -LiteralPath $f).Length -ne 510001152){ Falta (T 'Tu juego no es la version 1.0.2.1, o ese archivo esta cambiado: decorations_1_3.ttpf' 'Your game is not version 1.0.2.1, or this file was changed: decorations_1_3.ttpf') } }
  foreach($n in $texturas.Keys){ $f=Join-Path $aqui "texturas\$n"; if(-not (Test-Path -LiteralPath $f) -or (Huella $f) -ne $texturas[$n]){ Falta (T "texturas\$n (falta o esta danado: descomprime el zip entero)" "texturas\$n (missing or damaged: extract the whole zip)") } }
  foreach($n in @($prendas|ForEach-Object{ "iconos\$($_.ic).png"; "iconos\$($_.ic)_grey.png" })+@('textos\es.json','textos\en.json')){ if(-not (Test-Path -LiteralPath (Join-Path $aqui $n))){ Falta (T "$n (falta: descomprime el zip entero)" "$n (missing: extract the whole zip)") } }
  $inst=Test-Path -LiteralPath $estadoF
  $est=$null; if($inst){ try{ $est=Get-Content -LiteralPath $estadoF -Raw|ConvertFrom-Json }catch{} }
  # quien nunca ha puesto un mod no tiene carpeta mods: se crea al instalar
  $disco=[IO.Path]::GetPathRoot([IO.Path]::GetFullPath($Mods)); $gb=$null
  if($disco -match '^[A-Za-z]:'){ $gb=[math]::Round((New-Object IO.DriveInfo $disco).AvailableFreeSpace/1GB,1) }
  # modo: ws = catalogos de otro mod de ropa; suelto = catalogos originales del juego, modificados y sueltos en mods\loose
  $modo='suelto'; $hacen=5; $conKits=-not $SinConjuntos
  if($Juego){
    if((Test-Path -LiteralPath (Join-Path $Juego $catRel)) -and (Test-Path -LiteralPath (Join-Path $Juego $spRel))){ $modo='ws'; Ok (T 'Mod de ropa compatible detectado: se usa su catalogo' 'Compatible clothing mod found: using its catalog') }
    elseif(-not (Test-Path -LiteralPath (Join-Path $Juego $s0Rel))){ Falta (T "Archivo del juego: $s0Rel" "Game file: $s0Rel") }
    else { Ok (T 'Se usa el catalogo del juego' "Using the game's own catalog") }
  }
  $hayDll=Test-Path -LiteralPath $dll
  if($modo -eq 'ws'){ $ponDll=-not $hayDll -and -not (Test-Path -LiteralPath (Join-Path $Mods 'WardrobeStudioArchives.dll')) } else { $ponDll=-not $hayDll -or -not (Lee-Sueltos $dll) }
  if($ponDll){ Aviso (T 'Falta el cargador vicerpf_mods.dll 0.2.5, o el tuyo es antiguo. El instalador lo pone, te pregunta antes.' 'The vicerpf_mods.dll 0.2.5 loader is missing, or yours is old. The installer adds it, after asking.') } else { Ok (T 'Cargador de archivos modificados' 'Loader for modified files') }
  if($modo -eq 'suelto'){
    if([Text.Encoding]::UTF8.GetByteCount((Join-Path $Mods "$suRel\catalog_shop_sp.rpf")) -ge 250){ Falta (T 'La carpeta de VODKA tiene una ruta demasiado larga para el juego: muevela a una mas corta, por ejemplo C:\VODKA' 'The VODKA folder path is too long for the game: move it to a shorter one, for example C:\VODKA') }
    $lp=Join-Path $Mods 'loose'
    if(Test-Path -LiteralPath $lp){ foreach($o in Get-ChildItem -LiteralPath $lp -Directory|Where-Object{$_.Name -ne 'camisetas-futbol-mixmad'}){ foreach($n in 'catalog_sp.rpf','catalog_shop_sp.rpf'){
      if(Test-Path -LiteralPath (Join-Path $o.FullName "story000\data\itemdatabase\$n")){ Falta (T "Otro mod ya cambia la ropa del juego: mods\loose\$($o.Name). Quitalo antes." "Another mod already changes the game's clothes: mods\loose\$($o.Name). Remove it first.") } } } }
  }
  if($inst){ Ok (T 'Ya tienes el pack: se actualizara a esta version' 'You already have the pack: it will be updated to this version') }
  elseif(Test-Path -LiteralPath (Join-Path $peds $tienda)){ Falta (T "Otro mod de ropa ya usa $tienda (por ejemplo una version anterior de estas camisetas). Quitalo antes con su Quitar.bat." "Another clothing mod already uses $tienda (for example an older version of these shirts). Remove it first with its uninstaller.") }
  if($modo -eq 'ws' -and -not $inst -and (Test-Path -LiteralPath (Join-Path $rpf $catRel))){ Falta (T 'Otro mod ya cambia las tiendas de ropa (catalog_shop_sp en mods\rpf). Quitalo antes.' 'Another mod already changes the clothing stores (catalog_shop_sp in mods\rpf). Remove it first.') }
  $spMio=[bool]($est -and $est.sp)
  if($modo -eq 'ws' -and -not $spMio -and (Test-Path -LiteralPath (Join-Path $rpf $spRel))){ Falta (T 'Otro mod ya cambia el catalogo de ropa (catalog_sp en mods\rpf). Quitalo antes.' 'Another mod already changes the clothing catalog (catalog_sp in mods\rpf). Remove it first.') }
  foreach($v in 'pack-camisetas-futbol\instalado.txt','camiseta-real-madrid\estado.json'){ if(Test-Path -LiteralPath (Join-Path $Mods $v)){ Falta (T "Tienes instalada una version anterior ($(Split-Path $v)). Quitala antes con su Quitar.bat." "An older version is installed ($(Split-Path $v)). Remove it first with its uninstaller.") } }
  if($null -ne $gb){ if($gb -ge $hacen){ Ok (T "Espacio libre: $gb GB" "Free space: $gb GB") } else { Falta (T "Espacio: hacen falta $hacen GB libres y hay $gb" "Space: $hacen GB free needed, you have $gb") } }
  if($abierto){ Falta (T 'El juego esta abierto: cierralo' 'The game is running: close it') } else { Ok (T 'Juego cerrado' 'Game closed') }
  if($faltan){ Parar (T "Faltan $faltan cosa(s) de la lista. No se ha cambiado nada." "$faltan item(s) missing from the list. Nothing was changed.") }
  if($conKits -and -not $SinPreguntas -and -not $Revisar){
    Write-Host (T "`nConjuntos completos: el pack puede cambiar 7 conjuntos de las tiendas por los de la U, para ponertelos de una vez.`nOcupan 5 GB mas en el disco. Sin ellos, todo lo demas funciona igual." "`nFull outfits: the pack can turn 7 store outfits into U ones, to wear them in one go.`nThey take 5 GB more on disk. Without them, everything else works the same.")
    $conKits=(Read-Host (T 'Poner los conjuntos? (S/N)' 'Add the outfits? (Y/N)')) -match '^[sSyY]'
  }
  if($conKits -and -not $Revisar -and $null -ne $gb -and $gb -lt 11){ Parar (T "Para los conjuntos hacen falta 11 GB libres y hay $gb. Vuelve a abrir el instalador y responde N a los conjuntos, o libera espacio. No se ha cambiado nada." "The outfits need 11 GB free and you have $gb. Run the installer again and answer N to the outfits, or free some space. Nothing was changed.") }
  if($Revisar){ Write-Host (T "`nRevision terminada. No se ha cambiado nada." "`nCheck finished. Nothing was changed."); exit 0 }

  # --- vicerpf
  if(-not $Vicerpf){ $Vicerpf=Join-Path $aqui 'herramienta\vicerpf-0.9.8.exe' }
  if(-not (Test-Path -LiteralPath $Vicerpf)){
    Write-Host (T "`nHace falta vicerpf 0.9.8 (gratis, licencia MIT). Se descarga de su pagina oficial:`n  $zipUrl" "`nvicerpf 0.9.8 is needed (free, MIT licence). It is downloaded from its official page:`n  $zipUrl")
    if(-not $SinPreguntas -and (Read-Host (T 'Descargar ahora? (S/N)' 'Download it now? (Y/N)')) -notmatch '^[sSyY]'){ Parar (T 'Sin vicerpf no se puede instalar. No se ha cambiado nada.' 'Cannot install without vicerpf. Nothing was changed.') }
    $h=Join-Path $aqui 'herramienta'; New-Item -ItemType Directory -Force $h|Out-Null; $z=Join-Path $h 'vicerpf.zip'
    Invoke-WebRequest -UseBasicParsing $zipUrl -OutFile $z
    if((Huella $z) -ne $zipSha){ Remove-Item -LiteralPath $z; Parar (T 'La descarga de vicerpf no coincide con la oficial. No se ha cambiado nada.' 'The vicerpf download does not match the official one. Nothing was changed.') }
    Add-Type -AssemblyName System.IO.Compression.FileSystem; $a=[IO.Compression.ZipFile]::OpenRead($z)
    try{ $x=@($a.Entries|Where-Object{$_.Name -eq 'vicerpf.exe'})[0]; [IO.Compression.ZipFileExtensions]::ExtractToFile($x,$Vicerpf,$true) } finally { $a.Dispose() }; Remove-Item -LiteralPath $z
  }
  $dllNueva=Join-Path $aqui 'herramienta\vicerpf_mods.dll'
  if($ponDll -and -not ((Test-Path -LiteralPath $dllNueva) -and (Huella $dllNueva) -eq $dllSha)){
    Write-Host (T "`
Hace falta su cargador, vicerpf_mods.dll 0.2.5 (gratis, licencia MIT). Se descarga de su pagina oficial:`n  $dllUrl" "`nIts loader, vicerpf_mods.dll 0.2.5, is needed (free, MIT licence). It is downloaded from its official page:`n  $dllUrl")
    if(-not $SinPreguntas -and (Read-Host (T 'Descargar ahora? (S/N)' 'Download it now? (Y/N)')) -notmatch '^[sSyY]'){ Parar (T 'Sin el cargador no se puede instalar. No se ha cambiado nada.' 'Cannot install without the loader. Nothing was changed.') }
    New-Item -ItemType Directory -Force (Split-Path $dllNueva)|Out-Null; Invoke-WebRequest -UseBasicParsing $dllUrl -OutFile $dllNueva
    if((Huella $dllNueva) -ne $dllSha){ Remove-Item -LiteralPath $dllNueva; Parar (T 'La descarga del cargador no coincide con la oficial. No se ha cambiado nada.' 'The loader download does not match the official one. Nothing was changed.') }
  }

  # --- montar todo aparte
  $tmp=Join-Path $Mods ('camisetas-tmp-'+[Guid]::NewGuid().ToString('N').Substring(0,8)); New-Item -ItemType Directory -Force $tmp|Out-Null
  try {
    $exe=Join-Path $Juego 'game_scarlett_master.exe'
    # iconos y conjuntos salen de los archivos del juego: se montan antes de tocar nada
    $nuevos=@{}
    Write-Host (T "`n1/5 Anadiendo los iconos..." "`n1/5 Adding the icons...")
    $im=Join-Path $tmp 'ui-m'; $id=Join-Path $im $uiRel; New-Item -ItemType Directory -Force $id|Out-Null
    foreach($p in $prendas){ foreach($n in $p.ic,"$($p.ic)_grey"){ Copy-Item -LiteralPath (Join-Path $aqui "iconos\$n.png") $id } }
    Correr $Vicerpf @('mod','pack','--exe',$exe,(Base-De 'ui'),$im,'-o',(Join-Path $tmp 'ui-o')); $nuevos.ui=Join-Path (Join-Path $tmp 'ui-o') $uiRel
    if($conKits){
      Write-Host (T '2/5 Preparando los conjuntos (copia un archivo de 5 GB, tarda unos minutos)...' '2/5 Preparing the outfits (copies a 5 GB file, takes a few minutes)...')
      $bk=Base-De 'packs'; $kx=Sacar-Xml (Join-Path $bk $kitsRel) (Join-Path $tmp 'kits-x'); Kits-Cambiar $kx; $hk=Huella $kx
      $km=Join-Path $tmp 'kits-m\packs.rpf'; New-Item -ItemType Directory -Force $km|Out-Null; Move-Item -LiteralPath $kx $km
      Correr $Vicerpf @('mod','pack','--exe',$exe,$bk,(Join-Path $tmp 'kits-m'),'-o',(Join-Path $tmp 'kits-o')); $nuevos.packs=Join-Path $tmp 'kits-o\packs.rpf'
      if((Huella (Sacar-Xml (Join-Path (Join-Path $tmp 'kits-o') $kitsRel) (Join-Path $tmp 'kits-c'))) -ne $hk){ Parar (T 'Los conjuntos montados no se releen bien. No se ha cambiado nada.' 'The rebuilt outfits do not read back correctly. Nothing was changed.') }
    } else { Write-Host (T '2/5 Sin conjuntos completos' '2/5 No full outfits') }
    foreach($q in $nuevos.Values){ if(-not (Test-Path -LiteralPath $q)){ Parar (T 'vicerpf no ha montado todos los archivos. No se ha cambiado nada.' 'vicerpf did not build every file. Nothing was changed.') } }
    # las texturas que hayas editado con Editar-Texturas se conservan al actualizar
    $guarda=Join-Path $copia 'texturas-guardadas.ttpf'; $guardaT="$guarda.txt"; $tdMia=Join-Path $peds $tienda
    if($inst -and $est -and [int]$est.version -ge 14 -and (-not $est.texturas -or $est.texturas -eq $tiendaSha) -and (Test-Path -LiteralPath $tdMia) -and (Huella $tdMia) -eq $est.tienda){
      Move-Item -LiteralPath $tdMia $guarda -Force; Set-Content -LiteralPath $guardaT "$tiendaSha $($est.tienda)"
    }
    if($inst){ Write-Host (T "`nQuitando la version anterior..." "`nRemoving the previous version..."); Desinstalar }
    $habia=Test-Path -LiteralPath $datos; $base=$datos; if(-not $habia){ $base=Join-Path $Juego 'data.rpf' }
    Write-Host (T '3/5 Preparando la ropa y los nombres...' '3/5 Preparing the clothes and the names...')
    $dm=Join-Path $tmp 'datos-m\data.rpf\data'; New-Item -ItemType Directory -Force $dm|Out-Null
    $z=Join-Path $dm 'decoration_presets.zmt'; Correr $Vicerpf @('cat','--exe',$exe,"$base\data\decoration_presets.zmt") $z
    Ajustar-Presets $z; Ajustar-Conjuntos $z; $hz=Huella $z
    foreach($l in $idiomas){ $ld=Join-Path $dm "lang\${l}_final.rpf"; New-Item -ItemType Directory -Force $ld|Out-Null
      $lt=if($l -in 'spanish','mexican'){ 'es' } else { 'en' }; foreach($n in $tablas){ Copy-Item -LiteralPath (Join-Path $aqui "textos\$lt.json") (Join-Path $ld "$n.zldbmt.json") } }
    Correr $Vicerpf @('mod','pack','--exe',$exe,(Split-Path $base),(Join-Path $tmp 'datos-m'),'-o',(Join-Path $tmp 'datos-o')); $nuevo=Join-Path $tmp 'datos-o\data.rpf'
    $z2=Join-Path $tmp 'comprobar.zmt'; Correr $Vicerpf @('cat','--exe',$exe,"$nuevo\data\decoration_presets.zmt") $z2
    $jc=Join-Path $tmp 'comprobar'; Correr $Vicerpf @('convert','--exe',$exe,'-o',$jc,"$nuevo\data\lang\spanish_final.rpf\$($tablas[0]).zldbmt"); $j2=@(Get-ChildItem -LiteralPath $jc -Recurse -File -Filter '*.json')
    if($hz -ne (Huella $z2) -or $j2.Count -ne 1 -or -not [IO.File]::ReadAllText($j2[0].FullName).Contains("`"0x$($prendas[0].n)`"")){ Parar (T 'El data.rpf montado no se relee bien.' 'The rebuilt data.rpf does not read back correctly.') }
    Write-Host (T '4/5 Montando las texturas y el armario...' '4/5 Building the textures and the wardrobe...')
    $td=Join-Path $tmp $tienda
    $gt=''; if((Test-Path -LiteralPath $guarda) -and (Test-Path -LiteralPath $guardaT)){ $gt=([string](Get-Content -LiteralPath $guardaT -Raw)).Trim() }
    if($gt -and $gt -eq "$tiendaSha $(Huella $guarda)"){ $td=$guarda; Write-Host (T '      Se conservan las texturas que ya tenias puestas (tambien las que editaste)' '      Keeping the textures you already had (your edited ones too)') }
    else { Montar-Texturas (Join-Path $Juego "data\ttdb\peds\$tienda") $td }
    # ws: los catalogos son archivos de otro mod de ropa. suelto: se sacan de story000.rpf a una carpeta aparte
    $de=$Juego; $dCat=$catRel; $dSp=$spRel
    if($modo -eq 'suelto'){
      $de=Join-Path $tmp 'orig'; $dCat='data\itemdatabase\catalog_shop_sp.rpf'; $dSp='data\itemdatabase\catalog_sp.rpf'
      New-Item -ItemType Directory -Force (Join-Path $de 'data\itemdatabase')|Out-Null
      foreach($q in @($dentro.tienda,$dCat),@($dentro.sp,$dSp)){
        $sx=Join-Path $tmp "sacar-$($q[0])"; Correr $Vicerpf @('extract','--exe',$exe,'-p',"*$($q[0])*",'-o',$sx,(Join-Path $Juego $s0Rel))
        $h=@(Get-ChildItem -LiteralPath $sx -Recurse -File -Filter "$($q[0]).rpf"); if($h.Count -ne 1){ Parar $malDatos }; Move-Item -LiteralPath $h[0].FullName (Join-Path $de $q[1])
      }
    }
    $a0=Join-Path $tmp 'sp.zmt'; Correr $Vicerpf @('cat','--exe',$exe,"$de\$dSp\catalog_sp.zmt") $a0; Ajustar-Aspecto $a0
    $dp=Join-Path $tmp 'sp0'; $ts=Join-Path $dp $dSp; New-Item -ItemType Directory -Force (Split-Path $ts)|Out-Null; Correr $Vicerpf @('replace','--exe',$exe,"$de\$dSp\catalog_sp.zmt",$a0,'-o',$ts)
    $a1=Join-Path $tmp 'sp2.zmt'; Correr $Vicerpf @('cat','--exe',$exe,"$ts\catalog_sp.zmt") $a1
    if((Huella $a0) -ne (Huella $a1)){ Parar (T 'El catalogo montado no se relee bien.' 'The rebuilt catalog does not read back correctly.') }
    $molde=Molde-Ficha (Sacar-Xml $ts (Join-Path $tmp 'molde'))
    $ts=Por-Pasos $dp $dSp 'sp' @({param($f) Fichas-Quitar $f},{param($f) Fichas-Poner $f $molde})
    $tc=Por-Pasos $de $dCat 'tienda' @({param($f) Armario-Quitar $f},{param($f) Armario-Poner $f},{param($f) Armario-Limpiar $f})
    Write-Host (T '5/5 Instalando...' '5/5 Installing...')
    New-Item -ItemType Directory -Force $copia,$peds|Out-Null
    $pc=Join-Path $rpf $catRel; $ps=Join-Path $rpf $spRel; if($modo -eq 'suelto'){ $pc=Join-Path $Mods "$suRel\catalog_shop_sp.rpf"; $ps=Join-Path $Mods "$suRel\catalog_sp.rpf" }
    $dllAntes=$ponDll -and (Test-Path -LiteralPath $dll); $hw=$modo -eq 'ws'
    $gi=@{}; foreach($q in $nuevos.Keys){ $gi[$q]=@{hash=(Huella $nuevos[$q]);habia=(Test-Path -LiteralPath (Join-Path $rpf $grandes[$q]))} }
    @{version=$version;texturas=$tiendaSha;ui=$gi.ui;packs=$gi.packs;habiaDatos=$habia;datos=(Huella $nuevo);tienda=(Huella $td);modo=$modo;dllAntes=[bool]$dllAntes;cat=[string]$(if($hw){ Huella $tc });sp=[string]$(if($hw){ Huella $ts })}|ConvertTo-Json|Set-Content -LiteralPath "$estadoF.tmp" -Encoding UTF8
    $puesta=$false; $catPuesto=$false; $spPuesto=$false; $dllPuesta=$false; $gp=@()
    try {
      foreach($q in $nuevos.Keys){
        $g=Join-Path $rpf $grandes[$q]; New-Item -ItemType Directory -Force (Split-Path $g)|Out-Null
        if($gi[$q].habia){ $gr=Join-Path (Join-Path $copia 'respaldo') $grandes[$q]; New-Item -ItemType Directory -Force (Split-Path $gr)|Out-Null; Move-Item -LiteralPath $g $gr -Force }
        $gp+=$q; Move-Item -LiteralPath $nuevos[$q] $g
      }
      if($habia){ Move-Item -LiteralPath $datos $respaldo -Force }
      Move-Item -LiteralPath $td (Join-Path $peds $tienda); $puesta=$true
      New-Item -ItemType Directory -Force (Split-Path $pc)|Out-Null
      Move-Item -LiteralPath $tc $pc; $catPuesto=$true
      Move-Item -LiteralPath $ts $ps; $spPuesto=$true
      if($ponDll){ if($dllAntes){ Copy-Item -LiteralPath $dll $dllCopia -Force }; $dllPuesta=$true; Copy-Item -LiteralPath $dllNueva $dll -Force }
      Move-Item -LiteralPath $nuevo $datos; Move-Item -LiteralPath "$estadoF.tmp" $estadoF -Force
      Remove-Item -LiteralPath $guardaT -ErrorAction SilentlyContinue
    } catch {
      foreach($q in $gp){ $g=Join-Path $rpf $grandes[$q]; Remove-Item -LiteralPath $g -ErrorAction SilentlyContinue; $gr=Join-Path (Join-Path $copia 'respaldo') $grandes[$q]; if($gi[$q].habia -and (Test-Path -LiteralPath $gr)){ Move-Item -LiteralPath $gr $g -Force } }
      if($spPuesto){ Remove-Item -LiteralPath $ps -ErrorAction SilentlyContinue }
      if($puesta){ if($td -eq $guarda){ Move-Item -LiteralPath (Join-Path $peds $tienda) $guarda -Force -ErrorAction SilentlyContinue } else { Remove-Item -LiteralPath (Join-Path $peds $tienda) -ErrorAction SilentlyContinue } }
      if($catPuesto){ Remove-Item -LiteralPath $pc -ErrorAction SilentlyContinue }
      if($dllPuesta){ if($dllAntes){ Copy-Item -LiteralPath $dllCopia $dll -Force -ErrorAction SilentlyContinue } else { Remove-Item -LiteralPath $dll -ErrorAction SilentlyContinue } }
      if($habia -and (Test-Path -LiteralPath $respaldo)){ Move-Item -LiteralPath $respaldo $datos -Force } elseif(-not $habia -and (Test-Path -LiteralPath $datos)){ Remove-Item -LiteralPath $datos }
      throw
    }
  } finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item -LiteralPath "$estadoF.tmp" -ErrorAction SilentlyContinue }
  Write-Host (T "`nLISTO: la ropa de la U esta instalada." "`nDONE: the U clothes are installed.") -ForegroundColor Green
  Write-Host (T '  En el armario de casa hay una pestana "Universidad de Chile" en la parte de arriba y otra en la de abajo. Todo esta explicado en LEEME-README.txt.' '  Your home wardrobe has a "Universidad de Chile" tab in Tops and another in Bottoms. Everything is explained in LEEME-README.txt.')
  Write-Host (T "`n  Creado por Matiasdelbulla. Vamos la U!" "`n  Created by Matiasdelbulla. Vamos la U!") -ForegroundColor Cyan
  exit 0
} catch { Write-Host "`n$($_.Exception.Message)" -ForegroundColor Red; exit 1 }
