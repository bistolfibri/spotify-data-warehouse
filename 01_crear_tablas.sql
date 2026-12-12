-- Data Warehouse de Spotify: creación del modelo estrella en MySQL

CREATE DATABASE IF NOT EXISTS SpotifyDW CHARACTER SET utf8mb4;
USE SpotifyDW;

-- Dimensiones

CREATE TABLE dimArtista (
    idArtista     BIGINT PRIMARY KEY,
    nombreArtista MEDIUMTEXT NOT NULL
);

CREATE TABLE dimAlbum (
    idAlbum           BIGINT PRIMARY KEY,
    album_natural_key VARCHAR(255) UNIQUE,   -- track_album_id original de Spotify
    nombreAlbum       VARCHAR(1000) NOT NULL
);

CREATE TABLE dimGenero (
    idGenero     BIGINT PRIMARY KEY,
    nombreGenero VARCHAR(100) NOT NULL,
    subgenero    VARCHAR(100) NOT NULL
);

CREATE TABLE dimFecha (
    idFecha        BIGINT PRIMARY KEY,
    anio           INT NOT NULL,
    trimestre      INT NOT NULL,
    mes            INT NOT NULL,
    fecha_completa DATE
);

CREATE TABLE dimCancion (
    idCancion        BIGINT PRIMARY KEY,
    track_id         VARCHAR(255) UNIQUE,    -- clave natural de Spotify
    nombreCancion    VARCHAR(1000) NOT NULL,
    danceability     FLOAT,
    energy           FLOAT,
    key_musical      INT,
    loudness         FLOAT,
    mode             INT,
    speechiness      FLOAT,
    acousticness     FLOAT,
    instrumentalness FLOAT,
    liveness         FLOAT,
    valence          FLOAT,
    tempo            FLOAT
);

-- Tabla de hechos

CREATE TABLE FactCanciones (
    idArtista        BIGINT NOT NULL,
    idAlbum          BIGINT NOT NULL,
    idGenero         BIGINT NOT NULL,
    idFecha          BIGINT NOT NULL,
    idCancion        BIGINT NOT NULL,
    track_popularity INT NOT NULL,
    duration_ms      BIGINT NOT NULL,
    PRIMARY KEY (idArtista, idAlbum, idGenero, idFecha, idCancion),
    FOREIGN KEY (idArtista) REFERENCES dimArtista(idArtista),
    FOREIGN KEY (idAlbum)   REFERENCES dimAlbum(idAlbum),
    FOREIGN KEY (idGenero)  REFERENCES dimGenero(idGenero),
    FOREIGN KEY (idFecha)   REFERENCES dimFecha(idFecha),
    FOREIGN KEY (idCancion) REFERENCES dimCancion(idCancion)
);
