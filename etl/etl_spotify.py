"""
ETL del Data Warehouse de Spotify.

Lee el dataset original (data/spotify_songs.csv), lo limpia y genera los
archivos CSV de las 5 dimensiones y la tabla de hechos del modelo estrella,
listos para cargar en MySQL con sql/02_carga_datos.sql.

Uso:
    pip install -r requirements.txt
    python etl/etl_spotify.py
"""

from pathlib import Path

import pandas as pd

BASE = Path(__file__).resolve().parent.parent
ENTRADA = BASE / "data" / "spotify_songs.csv"
SALIDA = BASE / "data" / "output"


def extraer() -> pd.DataFrame:
    """Lee el dataset original de Kaggle."""
    df = pd.read_csv(ENTRADA)
    print(f"Filas leídas: {len(df)}")
    return df


def limpiar(df: pd.DataFrame) -> pd.DataFrame:
    """Descarta filas sin nombre de canción, artista o álbum y normaliza la fecha."""
    df = df.dropna(subset=["track_name", "track_artist", "track_album_name"]).copy()
    df = df.reset_index(drop=True)
    df["track_album_release_date"] = pd.to_datetime(
        df["track_album_release_date"], errors="coerce"
    )
    print(f"Filas después de la limpieza: {len(df)}")
    return df


def dim_fecha(df: pd.DataFrame) -> pd.DataFrame:
    """Jerarquía temporal: año, trimestre y mes de lanzamiento."""
    fechas = (
        df[["track_album_release_date"]]
        .dropna()
        .drop_duplicates()
        .sort_values("track_album_release_date")
        .reset_index(drop=True)
    )
    fechas["anio"] = fechas["track_album_release_date"].dt.year
    fechas["trimestre"] = fechas["track_album_release_date"].dt.quarter
    fechas["mes"] = fechas["track_album_release_date"].dt.month
    fechas["idFecha"] = range(1, len(fechas) + 1)
    fechas["fecha_completa"] = fechas["track_album_release_date"].dt.date
    return fechas[["idFecha", "anio", "trimestre", "mes", "fecha_completa", "track_album_release_date"]]


def dim_artista(df: pd.DataFrame) -> pd.DataFrame:
    artistas = df[["track_artist"]].drop_duplicates().reset_index(drop=True)
    artistas["idArtista"] = range(1, len(artistas) + 1)
    return artistas.rename(columns={"track_artist": "nombreArtista"})[["idArtista", "nombreArtista"]]


def dim_album(df: pd.DataFrame) -> pd.DataFrame:
    albumes = (
        df[["track_album_id", "track_album_name"]]
        .drop_duplicates(subset=["track_album_id"])
        .reset_index(drop=True)
    )
    albumes["idAlbum"] = range(1, len(albumes) + 1)
    albumes = albumes.rename(
        columns={"track_album_id": "album_natural_key", "track_album_name": "nombreAlbum"}
    )
    return albumes[["idAlbum", "album_natural_key", "nombreAlbum"]]


def dim_genero(df: pd.DataFrame) -> pd.DataFrame:
    generos = df[["playlist_genre", "playlist_subgenre"]].drop_duplicates().reset_index(drop=True)
    generos["idGenero"] = range(1, len(generos) + 1)
    generos = generos.rename(columns={"playlist_genre": "nombreGenero", "playlist_subgenre": "subgenero"})
    return generos[["idGenero", "nombreGenero", "subgenero"]]


def dim_cancion(df: pd.DataFrame) -> pd.DataFrame:
    columnas = [
        "track_id", "track_name", "danceability", "energy", "key", "loudness", "mode",
        "speechiness", "acousticness", "instrumentalness", "liveness", "valence", "tempo",
    ]
    canciones = df[columnas].drop_duplicates(subset=["track_id"]).reset_index(drop=True)
    canciones["idCancion"] = range(1, len(canciones) + 1)
    canciones = canciones.rename(columns={"track_name": "nombreCancion", "key": "key_musical"})
    return canciones[["idCancion"] + [c for c in canciones.columns if c != "idCancion"]]


def hechos(df, d_fecha, d_artista, d_album, d_genero, d_cancion) -> pd.DataFrame:
    """Une cada fila con las claves subrogadas de sus dimensiones."""
    fact = df.merge(d_fecha[["idFecha", "track_album_release_date"]], on="track_album_release_date", how="left")
    fact = fact.merge(d_artista.rename(columns={"nombreArtista": "track_artist"}), on="track_artist", how="left")
    fact = fact.merge(
        d_album[["idAlbum", "album_natural_key"]].rename(columns={"album_natural_key": "track_album_id"}),
        on="track_album_id",
        how="left",
    )
    fact = fact.merge(
        d_genero.rename(columns={"nombreGenero": "playlist_genre", "subgenero": "playlist_subgenre"}),
        on=["playlist_genre", "playlist_subgenre"],
        how="left",
    )
    fact = fact.merge(d_cancion[["idCancion", "track_id"]], on="track_id", how="left")

    # Las canciones sin fecha válida van al "miembro desconocido" (idFecha = 0)
    fact["idFecha"] = fact["idFecha"].fillna(0).astype(int)

    return fact[["idArtista", "idAlbum", "idGenero", "idFecha", "idCancion", "track_popularity", "duration_ms"]]


def cargar(tablas: dict) -> None:
    """Guarda cada tabla como CSV para la carga masiva en MySQL."""
    SALIDA.mkdir(parents=True, exist_ok=True)
    for nombre, tabla in tablas.items():
        tabla.to_csv(SALIDA / f"{nombre}.csv", index=False, lineterminator="\n")
        print(f"  {nombre}.csv: {len(tabla)} filas")


def main() -> None:
    df = limpiar(extraer())

    d_fecha = dim_fecha(df)
    d_artista = dim_artista(df)
    d_album = dim_album(df)
    d_genero = dim_genero(df)
    d_cancion = dim_cancion(df)
    fact = hechos(df, d_fecha, d_artista, d_album, d_genero, d_cancion)

    print("Archivos generados en data/output:")
    cargar({
        "dimFecha": d_fecha.drop(columns=["track_album_release_date"]),
        "dimArtista": d_artista,
        "dimAlbum": d_album,
        "dimGenero": d_genero,
        "dimCancion": d_cancion,
        "FactCanciones": fact,
    })


if __name__ == "__main__":
    main()
