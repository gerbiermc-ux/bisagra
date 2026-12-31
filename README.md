<p align="center"><img src="src/citra_ios/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png" width="140" alt="Ícono de Bisagra"></p>
<h1 align="center">Bisagra</h1>
<p align="center">Emulador de Nintendo 3DS para iPhone, en español.</p>
<p align="center"><img src="biblioteca.png" width="260" alt="Biblioteca de juegos de Bisagra"></p>

Bisagra es una versión modificada de [Neroli](https://github.com/JMillz269/Neroli), que a su vez se basa en [Azahar](https://github.com/azahar-emu/azahar) y Citra. Casi todo el motor es trabajo de esos proyectos. No está afiliada a ellos ni a Nintendo.

## Qué cambia respecto de Neroli

Modificado en diciembre de 2026, a partir del commit `a343574` de Neroli:

- Interfaz en español.
- Nombre, ícono, colores y biblioteca propios, con la tarjeta «Sigue jugando».
- Ajustes separados entre lo de uso diario y lo avanzado.
- Menú del juego más legible, botones A/B/X/Y con color y «Turbo» separado de X.
- Cargas mucho más rápidas sin JIT en los juegos que cargan módulos de código, como Pokémon Rubí Omega: la caché de código se invalida una vez por módulo y no una vez por dirección.
- La app también compila para el simulador de iOS, donde los juegos corren sin imagen.

## Cómo instalarla

Necesitas un Mac con Xcode, CMake (`brew install cmake`), un iPhone con el modo de desarrollador activado y una cuenta de Apple. Está probada en un iPhone 16 Pro.

```bash
git clone --recursive https://github.com/gerbiermc-ux/bisagra.git
cd bisagra
./compilar.sh
EQUIPO=TU_TEAM_ID IPHONE=ID_DE_TU_IPHONE APP_ID=com.tunombre.bisagra ./instalar.sh
```

Con una cuenta gratuita de Apple la app deja de abrir a los 7 días: vuelve a ejecutar `instalar.sh` para renovarla.

## Juegos

No incluye juegos ni archivos de sistema. Usa solo copias hechas de tus propios cartuchos, o programas caseros (`.3dsx`). Se agregan con el botón **+** o en la carpeta ROMs de la app Archivos.

## Licencia

GPL versión 3 o posterior, igual que Neroli: ver [LICENSE.txt](LICENSE.txt). La documentación original está en [README-NEROLI.md](README-NEROLI.md).
