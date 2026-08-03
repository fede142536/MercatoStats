CREATE DATABASE TPIntegrador;
USE TPIntegrador;

-- Creación de tablas

CREATE TABLE LIGAS (
    IDLiga INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(200) NOT NULL,
    pais VARCHAR(50) NOT NULL,
    PRIMARY KEY (IDLiga)
);

CREATE TABLE EQUIPOS (
    IDEquipo INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(200) NOT NULL,
    ciudad VARCHAR(200) NOT NULL,
    IDLiga INT NOT NULL,
    PRIMARY KEY (IDEquipo),
    FOREIGN KEY (IDLiga) REFERENCES LIGAS(IDLiga)
);

CREATE TABLE AGENTES (
    CUIT VARCHAR(11) NOT NULL,
    Razon_Social VARCHAR(200) NOT NULL,
    Pais VARCHAR(200) NOT NULL,
    Ciudad VARCHAR(200) NOT NULL,
    Domicilio VARCHAR(200) NOT NULL,
    PRIMARY KEY (CUIT)
);

CREATE TABLE CONTRATOS (
    N_Contrato INT NOT NULL AUTO_INCREMENT,
    Sueldo_Jugador INT NOT NULL,
    Fecha_Inicio DATE NOT NULL,
    Fecha_Final DATE NOT NULL,
    PRIMARY KEY (N_Contrato)
);

CREATE TABLE ESTADISTICAS (
    IDStat INT NOT NULL AUTO_INCREMENT,
    PJ INT NOT NULL,
    `Min` INT NOT NULL,
    G INT NOT NULL,
    A INT NOT NULL,
    TA INT NOT NULL,
    TE INT NOT NULL,
    PC INT NOT NULL,
    PE INT NOT NULL,
    Rec INT NOT NULL,
    Per INT NOT NULL,
    Atj INT NOT NULL,
    Ge INT NOT NULL,
    PRIMARY KEY (IDStat)
);

CREATE TABLE JUGADORES (
    IDJugador INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(200) NOT NULL,
    apellido VARCHAR(200) NOT NULL,
    valor_mercado INT NOT NULL,
    Fecha_Nac DATE NOT NULL,
    Nacionalidad VARCHAR(200) NOT NULL,
    Posicion VARCHAR(2) NOT NULL,
    IDEquipo INT NOT NULL,
    CUIT VARCHAR(11) NOT NULL,
    N_Contrato INT NOT NULL UNIQUE,
    IDStat INT NOT NULL UNIQUE,
    PRIMARY KEY (IDJugador),
    FOREIGN KEY (IDEquipo) REFERENCES EQUIPOS(IDEquipo),
    FOREIGN KEY (CUIT) REFERENCES AGENTES(CUIT),
    FOREIGN KEY (N_Contrato) REFERENCES CONTRATOS(N_Contrato),
    FOREIGN KEY (IDStat) REFERENCES ESTADISTICAS(IDStat)
);
-- ------------------------------------------- --
describe ligas;
describe agentes;
describe contratos;
describe equipos;
describe estadisticas;
describe jugadores;

-- CONSULTA 1: Función de agrupación
-- Obtener la cantidad de jugadores, equipos y valor de mercado por liga.
SELECT
    L.nombre AS Liga,
    L.pais AS Pais,
    COUNT(DISTINCT EQ.IDEquipo) AS Cantidad_Equipos,
    COUNT(J.IDJugador) AS Cantidad_Jugadores,
    AVG(J.valor_mercado) AS Valor_Promedio_Mercado,
    SUM(J.valor_mercado) AS Valor_Total_Liga
FROM JUGADORES J
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
INNER JOIN LIGAS L ON EQ.IDLiga = L.IDLiga
GROUP BY L.IDLiga, L.nombre, L.pais
ORDER BY Valor_Total_Liga DESC;

-- CONSULTA 2: INNER JOIN (múltiples tablas)
-- Obtener una ficha completa de cada jugador cruzando 5 tablas (jugador, equipo, liga, agente, contrato).
-- Top 10 de jugadores ordenado sobre el valor de mercado de cada jugador. 

-- Conclusión: La Liga (Eapaña) tiene cuatro de cinco jugadores en los primeros puestos, 
-- pero no es la liga con mayor valor de mercado (Premier League - CONSULTA 1).
SELECT 
    J.nombre,
    J.apellido,
    J.Posicion,
    J.valor_mercado AS Valor_Mercado,
    EQ.nombre AS Equipo,
    L.nombre AS Liga,
    A.Razon_Social AS Agente,
    C.Sueldo_Jugador AS Sueldo,
    C.Fecha_Final AS Vence_Contrato
FROM JUGADORES J
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
INNER JOIN LIGAS L ON EQ.IDLiga = L.IDLiga
INNER JOIN AGENTES A ON J.CUIT = A.CUIT
INNER JOIN CONTRATOS C ON J.N_Contrato = C.N_Contrato
ORDER BY J.valor_mercado DESC
LIMIT 10;

-- OTRAS CONSULTAS USANDO INNER JOIN --

-- Jugadores que terminan su contrata en Junio de 2026

SELECT C.N_Contrato, J.Nombre,J.apellido, J.IDEquipo, C.Fecha_Final
FROM CONTRATOS C
INNER JOIN JUGADORES J ON C.N_Contrato = J.N_Contrato
WHERE C.Fecha_Final = '2026-06-30';

-- Jugadores con mayor cantidad de minutos jugados 

SELECT J.nombre, J.apellido,J.Posicion, EQ.nombre AS equipo, L.nombre AS liga, E.Min AS minutos
FROM JUGADORES J
INNER JOIN ESTADISTICAS E ON J.IDStat = E.IDStat
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
INNER JOIN LIGAS L ON EQ.IDLiga = L.IDLiga
ORDER BY E.Min DESC
LIMIT 20;

-- Top 10 de jugadores con mas recuperaciones y promedio por partido

SELECT J.nombre, J.apellido,J.Posicion, EQ.nombre AS equipo, L.nombre AS liga,E.PJ, E.Rec AS Recuperaciones, E.Rec/E.PJ as "%Recuperaciones" 
FROM JUGADORES J
INNER JOIN ESTADISTICAS E ON J.IDStat = E.IDStat
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
INNER JOIN LIGAS L ON EQ.IDLiga = L.IDLiga
ORDER BY E.Rec DESC
LIMIT 10;

-- Cantidad de equipos por ciudad
SELECT  ciudad, count (nombre)  as Equipos_por_Ciudad
from equipos
GROUP BY ciudad
ORDER BY Equipos_por_Ciudad DESC;

-- CONSULTA 3: Subconsulta (consulta anidada)
-- Encontrar jugadores cuya cantidad de goles convertidos supera el promedio general de goles de la liga.
SELECT 
    J.nombre, 
    J.apellido, 
    J.Posicion, 
    E.G AS Goles,
    EQ.nombre AS Equipo
FROM JUGADORES J
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
INNER JOIN ESTADISTICAS E ON J.IDStat = E.IDStat
WHERE E.G > (
    SELECT AVG(G) FROM ESTADISTICAS
)
ORDER BY E.G DESC
limit 20;

-- Promedio de goles por liga
SELECT 
    L.nombre AS Liga,
    L.pais AS Pais,
    AVG(E.G) AS Promedio_Goles
FROM JUGADORES J
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
INNER JOIN LIGAS L ON EQ.IDLiga = L.IDLiga
INNER JOIN ESTADISTICAS E ON J.IDStat = E.IDStat
GROUP BY L.IDLiga, L.nombre, L.pais
ORDER BY Promedio_Goles DESC;

-- CONSULTA 4: Modificador LIKE
-- Buscar jugadores cuya nacionalidad empieza con "Ar" (Argentina, Argelia, Armenia). 
SELECT 
    J.nombre,
    J.apellido,
    J.Nacionalidad,
    J.Posicion,
    EQ.nombre AS Equipo
FROM JUGADORES J
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
WHERE J.Nacionalidad LIKE 'Ar%'
ORDER BY J.Nacionalidad, J.apellido;

-- CONSULTA 5: Modificador HAVING
-- Identificar el top 15 de agentes que representan a más de 10 jugadores, pero ordenado en el valor de mercado de cada jugador.

SELECT 
    A.Razon_Social AS Agente,
    A.Pais AS Pais_Agente,
    COUNT(J.IDJugador) AS Cantidad_Jugadores,
    SUM(J.valor_mercado) AS Cartera_Total
FROM AGENTES A
INNER JOIN JUGADORES J ON A.CUIT = J.CUIT
GROUP BY A.CUIT, A.Razon_Social, A.Pais
HAVING COUNT(J.IDJugador) > 10
ORDER BY Cartera_Total desc
LIMIT 15;

-- CONSULTA 6: Modificador LIMIT
-- Top 10 de jugadores con mas goles convertidos, tiros al arco y porcentaje de gol

SELECT J.nombre, J.apellido,J.Posicion, EQ.nombre AS equipo, L.nombre AS liga, E.G AS Goles, E.TA as Tiros_Arco, E.G/E.TA as '%_Gol'
FROM JUGADORES J
INNER JOIN ESTADISTICAS E ON J.IDStat = E.IDStat
INNER JOIN EQUIPOS EQ ON J.IDEquipo = EQ.IDEquipo
INNER JOIN LIGAS L ON EQ.IDLiga = L.IDLiga
ORDER BY E.G DESC
LIMIT 10;

-- --------------------------------------------- --


-- PASO 1: Tabla de auditoría
-- Guarda un log de cada jugador que se inserta.
USE TPIntegrador; 
CREATE TABLE AUDITORIA_JUGADORES (
    ID_auditoria INT NOT NULL AUTO_INCREMENT,
    IDJugador INT NOT NULL,
    nombre_completo VARCHAR(400) NOT NULL,
    valor_mercado INT NOT NULL,
    Fecha_insercion DATETIME NOT NULL,
    Usuario VARCHAR(100) NOT NULL,
    PRIMARY KEY (ID_auditoria)
);

-- PASO 2: TRIGGER

DELIMITER //

CREATE TRIGGER tr_auditoria_jugador
AFTER INSERT ON JUGADORES
FOR EACH ROW
BEGIN
    INSERT INTO AUDITORIA_JUGADORES (
        IDJugador, 
        nombre_completo, 
        valor_mercado, 
        Fecha_insercion, 
        Usuario
    )
    VALUES (
        NEW.IDJugador, 
        CONCAT(NEW.nombre, ' ', NEW.apellido), 
        NEW.valor_mercado, 
        NOW(), 
        CURRENT_USER()
    );
END //

DELIMITER ;

-- PASO 3: INSERCIÓN CON TRANSACCIÓN
-- Inserta un nuevo jugador junto con su contrato y estadística inicial dentro de una transacción. 

START TRANSACTION;

-- 1. Insertar contrato
INSERT INTO CONTRATOS (Sueldo_Jugador, Fecha_Inicio, Fecha_Final)
VALUES (8000000, '2025-07-01', '2027-06-30');

SET @nuevo_contrato = LAST_INSERT_ID();

-- 2. Insertar estadística inicial.
INSERT INTO ESTADISTICAS (PJ, `Min`, G, A, TA, TE, PC, PE, Rec, Per, Atj, Ge)
VALUES (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

SET @nueva_stat = LAST_INSERT_ID();

-- 3. Insertar el jugador.
INSERT INTO JUGADORES (
    nombre, apellido, valor_mercado, Fecha_Nac, Nacionalidad,
    Posicion, IDEquipo, CUIT, N_Contrato, IDStat
)
VALUES (
    'Lionel', 'Messi', 50000000, '1987-06-24', 'Argentina',
    'AT', 1, '20123456701', @nuevo_contrato, @nueva_stat
);

COMMIT;

-- PASO 4: Verificación
SELECT * FROM JUGADORES ORDER BY IDJugador DESC; -- Messi es el jugador agregado en el paso anterior
SELECT * FROM AUDITORIA_JUGADORES ORDER BY ID_auditoria DESC;
SELECT * FROM CONTRATOS ORDER BY N_Contrato DESC;
SELECT * FROM ESTADISTICAS ORDER BY IDStat DESC; -- Las estadisticas estan en cero, xq no jugo la temporada 2025-2026 en Europa.




