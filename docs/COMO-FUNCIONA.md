# Cómo funciona

El pack no agrega modelos nuevos: viste con ropa de la U prendas que el juego ya trae.

| Archivo | Qué es |
|---|---|
| `Instalar-Install.bat`, `Quitar-Uninstall.bat`, `Revisar-Check.bat` | Accesos directos al instalador |
| `camisetas.ps1` | El instalador (PowerShell) |
| `Editar-Texturas.bat`, `editar-texturas.ps1` | Sacan las texturas como PNG y vuelven a poner las que cambies |
| `texturas/texturas-u.bin` | Texturas del pack, ya comprimidas en BC7 |
| `texturas/camisetas-indice.bin` | Índice de texturas, guardado como diferencias con el del juego |

## Qué hace el instalador

1. **Revisa** VODKA, la versión del juego, el espacio y que no choque con otro mod.
2. **Quita la versión anterior** si ya estaba instalada.
3. **Fichas de estampado:** cambia en una copia de `data.rpf` qué textura usa cada prenda y dónde se dibuja. Buzos, chaquetas y shorts se pintan enteros; los gorros llevan solo el escudo.
4. **Texturas:** arma una copia de `decorations_1_3.ttpf` con las del pack al final.
5. **Armario:** cambia el aspecto de las prendas de la lista en una copia del catálogo de ropa.
6. **Instala** todo en la carpeta `mods` de VODKA.

Cada dato se compara con el valor esperado de la versión 1.0.2.1 antes de cambiarlo, y las texturas se comprueban con SHA-256. Si algo no coincide, el instalador se detiene sin cambiar nada.

## Carpetas que usa en `mods`

- `rpf\data.rpf` y `rpf\data\ttdb\peds\decorations_1_3.ttpf`
- `loose\camisetas-futbol-mixmad`: catálogos de ropa
- `camisetas-futbol-mixmad`: estado de la instalación y copias de respaldo

Los dos últimos conservan el nombre del pack original para poder actualizar instalaciones anteriores.

## Opciones de la línea de comandos

```powershell
.\camisetas.ps1 -Revisar                 # revisa sin cambiar nada
.\camisetas.ps1 -Quitar                  # desinstala
.\camisetas.ps1 -Vodka "C:\VODKA" -Juego "D:\GTA VI\_game"
.\camisetas.ps1 -Idioma en               # es, en o auto
```

## Nombres, iconos, pestañas y conjuntos (versión 15)

- **Nombres:** `textos/es.json` y `textos/en.json` tienen etiquetas nuevas que se añaden a las tablas de texto de cada idioma, dentro de `data.rpf`. No hace falta ningún complemento.
- **Iconos:** los PNG de `iconos/` se añaden a una copia de `ttdb_ui.ttpf` (uno a color y uno gris por prenda). La ficha de cada prenda en `catalog_sp` pasa a usar esas etiquetas y esos iconos.
- **Pestañas:** en `catalog_shop_sp` se copia una pestaña del armario con otro identificador y se mueven ahí las prendas de la U.
- **Conjuntos:** `character_kits_streamed.zmt`, dentro de `packs.rpf`, dice qué prendas lleva cada conjunto. Se cambian 7 de la tienda Eris. Por eso esta parte ocupa 5 GB y es opcional.
