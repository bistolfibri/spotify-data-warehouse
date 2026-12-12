-- Carga masiva de los CSV generados por el ETL (data/output)
-- Ejecutar desde la carpeta del proyecto con: mysql --local-infile=1 -u root -p < sql/02_carga_datos.sql

USE SpotifyDW;

-- Primero las dimensiones

LOAD DATA LOCAL INFILE 'data/output/dimArtista.csv' INTO TABLE dimArtista CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/output/dimAlbum.csv' INTO TABLE dimAlbum CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/output/dimGenero.csv' INTO TABLE dimGenero CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/output/dimFecha.csv' INTO TABLE dimFecha CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- Miembro desconocido: canciones sin fecha de lanzamiento válida
INSERT INTO dimFecha (idFecha, anio, trimestre, mes, fecha_completa)
VALUES (0, 0, 0, 0, '1900-01-01');

LOAD DATA LOCAL INFILE 'data/output/dimCancion.csv' INTO TABLE dimCancion CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- Después los hechos

LOAD DATA LOCAL INFILE 'data/output/FactCanciones.csv' INTO TABLE FactCanciones CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
