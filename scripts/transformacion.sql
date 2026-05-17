
-- 1. Creamos el dataset si no existe

CREATE SCHEMA IF NOT EXISTS `INTEGRATION`
OPTIONS(
  location = "EU"
);


-- 2. Creamos la tabla si no existe

CREATE TABLE IF NOT EXISTS `INTEGRATION.integration_prueba_tecnica` (
    id INT64,
    nombre STRING,
    apellido STRING,
    apellido_materno STRING,
    edad INT64,
    genero STRING,
    email STRING,
    telefono STRING,
    usuario STRING,
    contrasena STRING,
    fecha_nacimiento DATE,
    imagen STRING,
    grupo_sanguineo STRING,
    altura FLOAT64,
    peso FLOAT64,
    color_ojos STRING,
    ip STRING,
    direccion_mac STRING,
    universidad STRING,
    ein STRING,
    ssn STRING,
    agente_usuario STRING,
    rol STRING,
    fecha_carga DATE
);


-- 3. Eliminamos duplicados con un merge que hace la consulta IDEMPOTENTE 


MERGE INTO `INTEGRATION.integration_prueba_tecnica` T
USING (

    WITH deduplicado AS (

        SELECT
            id,

            firstName AS nombre,
            lastName AS apellido,
            maidenName AS apellido_materno,
            age AS edad,
            gender AS genero,
            email,
            phone AS telefono,
            username AS usuario,
            password AS contrasena,
            SAFE.PARSE_DATE('%Y-%m-%d', birthDate) AS fecha_nacimiento,
            image AS imagen,
            bloodGroup AS grupo_sanguineo,
            height AS altura,
            weight AS peso,
            eyeColor AS color_ojos,
            ip,
            macAddress AS direccion_mac,
            university AS universidad,
            ein,
            ssn,
            userAgent AS agente_usuario,
            role AS rol,

            CURRENT_DATE() AS fecha_carga,

            ROW_NUMBER() OVER (
                PARTITION BY id
                ORDER BY CURRENT_DATE()
            ) AS rn

        FROM `SANDBOX_prueba_tecnica.usuarios`
    )

    SELECT *
    FROM deduplicado
    WHERE rn = 1

) S


-- 4. Hacemos match con el ID para asegurar la(IDEMPOTENCIA

ON T.id = S.id


WHEN MATCHED THEN UPDATE SET
    nombre = S.nombre,
    apellido = S.apellido,
    apellido_materno = S.apellido_materno,
    edad = S.edad,
    genero = S.genero,
    email = S.email,
    telefono = S.telefono,
    usuario = S.usuario,
    contrasena = S.contrasena,
    fecha_nacimiento = S.fecha_nacimiento,
    imagen = S.imagen,
    grupo_sanguineo = S.grupo_sanguineo,
    altura = S.altura,
    peso = S.peso,
    color_ojos = S.color_ojos,
    ip = S.ip,
    direccion_mac = S.direccion_mac,
    universidad = S.universidad,
    ein = S.ein,
    ssn = S.ssn,
    agente_usuario = S.agente_usuario,
    rol = S.rol,
    fecha_carga = S.fecha_carga


WHEN NOT MATCHED THEN INSERT (
    id,
    nombre,
    apellido,
    apellido_materno,
    edad,
    genero,
    email,
    telefono,
    usuario,
    contrasena,
    fecha_nacimiento,
    imagen,
    grupo_sanguineo,
    altura,
    peso,
    color_ojos,
    ip,
    direccion_mac,
    universidad,
    ein,
    ssn,
    agente_usuario,
    rol,
    fecha_carga
)
VALUES (
    S.id,
    S.nombre,
    S.apellido,
    S.apellido_materno,
    S.edad,
    S.genero,
    S.email,
    S.telefono,
    S.usuario,
    S.contrasena,
    S.fecha_nacimiento,
    S.imagen,
    S.grupo_sanguineo,
    S.altura,
    S.peso,
    S.color_ojos,
    S.ip,
    S.direccion_mac,
    S.universidad,
    S.ein,
    S.ssn,
    S.agente_usuario,
    S.rol,
    S.fecha_carga
);