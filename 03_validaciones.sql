-- Consultas para validar la carga y responder las preguntas del análisis

USE SpotifyDW;

-- 1. Integridad de la carga

-- Total de hechos: debe dar 32828 (las filas que quedan después de la limpieza)
SELECT COUNT(*) AS total_hechos FROM FactCanciones;

-- Cantidad de artistas distintos
SELECT COUNT(DISTINCT idArtista) AS artistas FROM dimArtista;

-- Combinaciones de género y subgénero
SELECT COUNT(*) AS generos FROM dimGenero;

-- Canciones sin fecha válida, asignadas al miembro desconocido
SELECT COUNT(*) AS sin_fecha FROM FactCanciones WHERE idFecha = 0;

-- 2. Indicadores del negocio

-- Top 5 artistas con más canciones
SELECT a.nombreArtista, COUNT(f.idCancion) AS total_canciones
FROM dimArtista a
JOIN FactCanciones f ON a.idArtista = f.idArtista
GROUP BY a.nombreArtista
ORDER BY total_canciones DESC
LIMIT 5;

-- Popularidad promedio por género
SELECT g.nombreGenero, ROUND(AVG(f.track_popularity), 2) AS popularidad_promedio
FROM dimGenero g
JOIN FactCanciones f ON g.idGenero = f.idGenero
GROUP BY g.nombreGenero
ORDER BY popularidad_promedio DESC;

-- Cantidad de lanzamientos por año
SELECT d.anio, COUNT(f.idCancion) AS canciones
FROM dimFecha d
JOIN FactCanciones f ON d.idFecha = f.idFecha
WHERE d.anio > 0
GROUP BY d.anio
ORDER BY d.anio DESC;

-- Género más bailable
SELECT g.nombreGenero, ROUND(AVG(c.danceability), 3) AS bailabilidad_promedio
FROM dimGenero g
JOIN FactCanciones f ON g.idGenero = f.idGenero
JOIN dimCancion c ON f.idCancion = c.idCancion
GROUP BY g.nombreGenero
ORDER BY bailabilidad_promedio DESC;

-- Duración promedio de las canciones, en minutos
SELECT ROUND(AVG(duration_ms) / 60000, 2) AS duracion_promedio_min FROM FactCanciones;
