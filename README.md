# EjeciciosBD-III

# Proyecto: Optimización y Mantenimiento de Base de Datos - PelisPop

Este repositorio contiene la resolución de diversos desafíos técnicos enfocados en la optimización de rendimiento, mejora de seguridad y buenas prácticas de desarrollo en **PostgreSQL**.

## 📝 Descripción de los Desafíos

### Desafío 1: Categorización de Funciones

Refactorización de la función `fn_iva_espana`. Se cambió su volatilidad de `VOLATILE` a `IMMUTABLE`, optimizando su ejecución al garantizar que el resultado dependa exclusivamente de sus parámetros de entrada.

### Desafío 2: Optimización de Búsqueda (Full Text Search)

* 
**Problema:** El uso de `LIKE '%cadena%'` en consultas genera un *Sequential Scan* (lectura fila por fila), lo que degrada el rendimiento.


* 
**Solución:** Implementación de la extensión `pg_trgm` y creación de un índice `GIN` sobre las columnas `titulo` y `sinopsis` para acelerar búsquedas de texto parciales.



### Desafío 3: Optimización con Window Functions

Refactorización de reportes analíticos. Se reemplazaron subconsultas correlacionadas en el `SELECT` por **Window Functions** (`OVER PARTITION BY`), reduciendo significativamente la carga computacional al realizar cálculos en una sola pasada de datos.

### Desafío 4: Seguridad y Arquitectura

* 
**Privilegios:** Ajuste de funciones a `SECURITY DEFINER` para elevar privilegios de forma controlada.

* 
**Seguridad:** Implementación de `search_path` explícito en funciones para mitigar riesgos de ataques de "secuestro de esquema" (*schema hijacking*).
