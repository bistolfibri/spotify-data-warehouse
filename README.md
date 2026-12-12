# Data Warehouse de Spotify

Data Warehouse en modelo estrella construido a partir de un dataset de **32.833 canciones de Spotify**, con un proceso ETL, carga en **MySQL** y un tablero de análisis en **Power BI**.

Proyecto de la materia Base de Datos II · Universidad Católica de Córdoba · 2025
Autoras: Brianna Bistolfi Pan y Julieta Carrizo

## Qué preguntas responde

- ¿Qué artistas tienen más canciones y álbumes?
- ¿En qué años se lanzaron más canciones?
- ¿Qué géneros y álbumes son los más populares?
- ¿Cuál es la duración promedio de las canciones?

## Modelo estrella

Una tabla de hechos (`FactCanciones`, con popularidad y duración de cada canción) rodeada de cinco dimensiones:

| Dimensión | Contenido |
|---|---|
| `dimArtista` | Nombre del artista |
| `dimAlbum` | Nombre del álbum |
| `dimGenero` | Género y subgénero |
| `dimFecha` | Año, trimestre y mes de lanzamiento |
| `dimCancion` | Nombre y atributos de audio (bailabilidad, energía, tempo, etc.) |

## Cómo está armado

1. **ETL** (`etl/etl_spotify.py`): limpia el dataset (quedan 32.828 filas), genera las claves de cada dimensión y arma la tabla de hechos. Las canciones sin fecha válida se asignan a un "miembro desconocido", así no se pierde ningún registro.
2. **Carga** (`sql/01_crear_tablas.sql` y `sql/02_carga_datos.sql`): crea las tablas en MySQL y carga los CSV de forma masiva.
3. **Validación y análisis** (`sql/03_validaciones.sql`): controla que la carga esté completa y calcula los indicadores.
4. **Tablero** en Power BI conectado a la base, con rankings de artistas, lanzamientos por año y popularidad por género.

## Cómo correrlo

1. Descargá el dataset de [Kaggle](https://www.kaggle.com/datasets/joebeachcapital/30000-spotify-songs) y guardalo como `data/spotify_songs.csv`.
2. Instalá las dependencias y ejecutá el ETL:
   ```bash
   pip install -r requirements.txt
   python etl/etl_spotify.py
   ```
3. Creá y cargá la base:
   ```bash
   mysql -u root -p < sql/01_crear_tablas.sql
   mysql --local-infile=1 -u root -p < sql/02_carga_datos.sql
   mysql -u root -p < sql/03_validaciones.sql
   ```
