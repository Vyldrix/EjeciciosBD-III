-- Habilitamos la extensión
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- 1. ESTRUCTURA DE TABLAS
CREATE TABLE paises (
   pais_id SERIAL PRIMARY KEY, -- cambio en id -- faltaban o habia comas de más
   nombre TEXT NOT NULL,
   codigo_iso CHAR(2) UNIQUE NOT NULL
);

CREATE TABLE contenidos (
   contenido_id SERIAL PRIMARY KEY,
   titulo TEXT NOT NULL,
   sinopsis TEXT,
   es_premium BOOLEAN DEFAULT FALSE,
   precio_licencia NUMERIC(12,2) 
);

CREATE TABLE perfiles (
   perfiles_id SERIAL PRIMARY KEY,
   nombre_perfil TEXT NOT NULL,
   es_ninos BOOLEAN DEFAULT FALSE,
   saldo_disponible NUMERIC(12,2) DEFAULT 0,
   pais_id INTEGER REFERENCES paises(pais_id)
);

CREATE TABLE visualizaciones (
   visualizacion_id SERIAL PRIMARY KEY,
   segundos_vistos INTEGER,
   fecha_reproduccion TIMESTAMP DEFAULT NOW(),
   perfiles_id INTEGER REFERENCES perfiles(perfiles_id),
   contenido_id INTEGER REFERENCES contenidos(contenido_id)
);

CREATE TABLE log_errores (
   log_error SERIAL PRIMARY KEY,
   error_code TEXT,
   mensaje_detalle TEXT,
   contexto TEXT,
   fecha TIMESTAMP DEFAULT NOW(),
   perfiles_id INTEGER REFERENCES perfiles (perfiles_id) -- relaciona los errores con los usuarios.
);

-- 2. DATA SEEDING (Generación masiva para pruebas de performance)
INSERT INTO paises (nombre, codigo_iso) VALUES ('Argentina', 'AR'), ('España', 'ES'), ('México', 'MX');

INSERT INTO contenidos (titulo, sinopsis, es_premium, precio_licencia)
SELECT
   'Película del Espacio #' || i,
   'Una aventura espacial épica sobre naves y galaxias en el año ' || (2000 + i),
   (CASE WHEN i % 5 = 0 THEN TRUE ELSE FALSE END),
   (random() * 100)::numeric(10,2)
FROM generate_series(1, 1000) AS i;

INSERT INTO perfiles (nombre_perfil, pais_id, saldo_disponible)
SELECT 'Perfil User ' || i, (SELECT pais_id FROM paises ORDER BY random() LIMIT 1), 500.00
FROM generate_series(1, 500) AS i;
INSERT INTO visualizaciones (perfiles_id, contenido_id, segundos_vistos)
SELECT
   (SELECT perfiles_id FROM perfiles ORDER BY random() LIMIT 1),
   (SELECT contenido_id FROM contenidos ORDER BY random() LIMIT 1),
   floor(random() * 3600 + 1)
FROM generate_series(1, 5000) AS i;

CREATE OR REPLACE FUNCTION fn_iva_espana(monto NUMERIC)
RETURNS NUMERIC AS $$
BEGIN
   RETURN monto * 0.21;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE INDEX idx_contenidos_busqueda_gin ON contenidos USING gin (titulo gin_trgm_ops, sinopsis gin_trgm_ops);

EXPLAIN (ANALYZE, COSTS, VERBOSE, BUFFERS, FORMAT JSON)
SELECT titulo, sinopsis, fn_iva_espana(precio_licencia) as iva
FROM contenidos
WHERE sinopsis LIKE '%espacial%' OR titulo LIKE '%espacial%';

EXPLAIN (ANALYZE, COSTS, VERBOSE, BUFFERS, FORMAT JSON)
SELECT
   v.visualizacion_id,
   p.nombre_perfil,
   c.titulo,
   v.segundos_vistos,
   AVG(v.segundos_vistos) OVER (PARTITION BY v.contenido_id) AS promedio_titulo,
   SUM(v.segundos_vistos) OVER (PARTITION BY v.perfiles_id) AS total_usuario
FROM visualizaciones v
JOIN perfiles p ON v.perfiles_id = p.perfiles_id
JOIN contenidos c ON v.contenido_id = c.contenido_id;


CREATE OR REPLACE FUNCTION ver_resumen_tecnico(p_contenido_id INTEGER)
RETURNS TEXT AS $$
BEGIN
   RETURN (SELECT titulo || ' - Licencia: ' || precio_licencia FROM contenidos WHERE contenido_id = p_contenido_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public;
;
