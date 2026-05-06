
-- OLYMPUS

DROP TABLE IF EXISTS tab_ejercicio_realizado; -- drop for eliminate tables in case they exist
DROP TABLE IF EXISTS tab_entrenamiento_diario;
DROP TABLE IF EXISTS tab_composicion_rutina;
DROP TABLE IF EXISTS tab_registro_peso;
DROP TABLE IF EXISTS tab_rutina_usuario;
DROP TABLE IF EXISTS tab_objetivo_usuario;
DROP TABLE IF EXISTS tab_ejercicio;
DROP TABLE IF EXISTS tab_rutina;
DROP TABLE IF EXISTS tab_categoria_ejercicio;
DROP TABLE IF EXISTS tab_equipo_entrenamiento;
DROP TABLE IF EXISTS tab_objetivos;
DROP TABLE IF EXISTS tab_usuarios;



--***********************************
-- SECCIÓN DE CREACIÓN DE TABLAS *
--***********************************


-- Tabla de Usuarios
CREATE TABLE if NOT EXISTS tab_usuarios -- El usuario es el actor principal del sistema, igual su tabla sirve para almacenar datos del usuario
(
    id_usuario       VARCHAR(20)  NOT NULL, -- we use varchar 20 to allow for alphanumeric user ids
    nombres          VARCHAR(20)  NOT NULL,
    apellidos        VARCHAR(20)  NOT NULL,
    email            VARCHAR      NOT NULL CHECK (email LIKE '%_@_%._%'),-- we use this to validate email format
    contrasena_hash  VARCHAR(255) NOT NULL, --hash to keep passwords safe
    genero           CHAR(1)      NOT NULL CHECK (genero IN ('M','F')), -- we use char to represent 1 character, in this case M or F
    estatura         DECIMAL(3,2) NOT NULL CHECK (estatura > 0), -- we use decimal for heights, for example 1.75 meters
    peso_inicial     DECIMAL(5,2) NOT NULL CHECK (peso_inicial > 0), -- we use decimal 5,2 for weights in kg with 2 decimal, 4 example 75.10 kg
    edad             INT          NOT NULL CHECK (edad >= 13), -- we use int to represent age in whole numbers
    tipo_usuario     VARCHAR(20)  NOT NULL CHECK (tipo_usuario IN ('Administrador','Usuario')), -- we use this to differentiate between admin and users

    PRIMARY KEY (id_usuario)
);



-- Tabla de objetivos
CREATE TABLE IF NOT EXISTS tab_objetivos -- Es el catalogo de objetivos (perder peso,ganar masa muscular, etc)
(
    id_objetivo          VARCHAR(6)      NOT NULL, -- we use varchar 6 cause we get only 6 objectives
    nombre_objetivo      VARCHAR(30)     NOT NULL, -- lost weight, gain weight, health, etc
    descripcion_objetivo VARCHAR(90)     NOT NULL, -- we use 90 to give a better description

    PRIMARY KEY (id_objetivo)
);



-- Tabla de equipo de entrenamiento
CREATE TABLE IF NOT EXISTS tab_equipo_entrenamiento -- Es el catalogo de equipo de entrenamiento (mancuertas, barra, sin equipo, etc)
(
    id_equipo          VARCHAR(6)    NOT NULL, -- we use varchar 6 cause just there are 6 equipments, like full gym, barbells, etc
    nombre_equipo      VARCHAR(30)   NOT NULL,
    descripcion_equipo VARCHAR(90)   NOT NULL, -- we use 90 to give a better description

    PRIMARY KEY (id_equipo)
);




-- Tabla de las categorias de ejercicios 
CREATE TABLE IF NOT EXISTS tab_categoria_ejercicio -- Es el catalogo de categoria de ejercicios (piernas, brazos, espalda, etc)
(
    id_categoria          VARCHAR(6)        NOT NULL, -- we use varchar 6 cause there are just 6 categories
    nombre_categoria      VARCHAR(30)       NOT NULL, -- categories as legs, arms, back...
    descripcion_categoria VARCHAR(120)      NOT NULL, -- we use 120 to give a detailed description

    PRIMARY KEY (id_categoria)
);




-- tabla de Rutinas
CREATE TABLE IF NOT EXISTS tab_rutina -- Es el catalogo de rutinas (rutina de hipertofia, rutina de perdida de peso, etc)
(
    id_rutina           VARCHAR(10)         NOT NULL,
    nombre_rutina       VARCHAR(30)         NOT NULL,
    descripcion_rutina  VARCHAR(120)        NOT NULL, 

    PRIMARY KEY(id_rutina)
);




-- Tabla de ejercicios 
CREATE TABLE if NOT EXISTS tab_ejercicio -- Es el catalogo de ejercicios (sentadillas, press de banca, curl de biceps, etc)
(
    id_ejercicio          VARCHAR(10)          NOT NULL,
    id_equipo             VARCHAR(6)           NOT NULL,
    id_categoria          VARCHAR(6)           NOT NULL,
    nombre_ejercicio      VARCHAR(30)          NOT NULL,
    musculo_involucrado   VARCHAR(20)          NOT NULL, --muscles can be arms, legs, chest, back, etc
    descripcion_ejercicio VARCHAR(100)         NOT NULL, -- we use varchar 100 to give a detailed description of the exercise

    PRIMARY KEY (id_ejercicio),
    FOREIGN KEY (id_equipo)        REFERENCES tab_equipo_entrenamiento(id_equipo),
    FOREIGN KEY (id_categoria)     REFERENCES tab_categoria_ejercicio(id_categoria)
);




-- Tabla de objetivos del usuario
CREATE TABLE IF NOT EXISTS tab_objetivo_usuario -- Es la relacion entre el usuario y sus objetivos, ya que un usuario puede tener varios objetivos y se necesita saber detalles como fechas y estado
(
    id_objetivo_usuario VARCHAR(10)   NOT NULL,
    id_usuario          VARCHAR(20)   NOT NULL,
    id_objetivo         VARCHAR(6)    NOT NULL, 
    fecha_inicio        DATE          NOT NULL CHECK(fecha_inicio <= CURRENT_DATE), --user starts the goal on this date
    fecha_fin           DATE          NOT NULL CHECK(fecha_fin >= fecha_inicio), -- user completes the goal by this date
    estado              BOOLEAN       NOT NULL, 
    PRIMARY KEY  (id_objetivo_usuario),
    FOREIGN KEY  (id_usuario)  REFERENCES tab_usuarios(id_usuario),
    FOREIGN KEY  (id_objetivo) REFERENCES tab_objetivos(id_objetivo)   
);




-- Tabla de Rutina del usuario
CREATE TABLE IF NOT EXISTS tab_rutina_usuario -- Es la relacion entre el usuario y sus rutinas, ya que un usuario puede tener varias rutinas y se necesita saber detalles como fechas y estado
(
    id_rutina_usuario  VARCHAR(10)   NOT NULL,
    id_usuario         VARCHAR(20)   NOT NULL,
    id_rutina          VARCHAR(10)   NOT NULL,
    inicio_rut         DATE          NOT NULL CHECK(inicio_rut <= CURRENT_DATE), -- we use date to record the start date of the routine
    fin_rut            DATE          NOT NULL CHECK(fin_rut <= CURRENT_DATE), -- we use date to record the end date of the routine
    estado             BOOLEAN       NOT NULL, -- true as rutine completed, false as not completed
    PRIMARY KEY (id_rutina_usuario),
    FOREIGN KEY (id_usuario) REFERENCES tab_usuarios(id_usuario),
    FOREIGN KEY (id_rutina)  REFERENCES tab_rutina(id_rutina)
);




-- tabla de Registro de peso
CREATE TABLE IF NOT EXISTS tab_registro_peso -- es el registro semanal del peso del usuario para llevar un control de su progreso
(
    id_registro       VARCHAR(10)  NOT NULL,
    id_usuario        VARCHAR(20)  NOT NULL,
    peso              DECIMAL(5,2) NOT NULL CHECK(peso > 0), -- we use decimal 5,2 for weights in kg with 2 decimal, 4 example 100.00 kg
    fecha_registro    DATE         NOT NULL CHECK(fecha_registro <= CURRENT_DATE), -- we use date to record the entry date

    PRIMARY KEY  (id_registro),
    FOREIGN KEY  (id_usuario) REFERENCES tab_usuarios(id_usuario)
);




-- Tabla de composicion de Rutina // es la organizacion que tiene la rutina 
CREATE TABLE IF NOT EXISTS tab_composicion_rutina -- Es la composicion de la rutina, es decir, los ejercicios que la componen junto con series, repeticiones y descansos
(
   id_composicion    VARCHAR(10) NOT NULL,  
   id_rutina         VARCHAR(10) NOT NULL,
   id_ejercicio      VARCHAR(10) NOT NULL,
   series            SMALLINT    NOT NULL CHECK (series > 0), -- we use varchar 6 cause routines can get at least 6 series
   repeticiones      SMALLINT    NOT NULL CHECK (repeticiones > 0), -- we use varchar cause some routines have like 12-15-20 reps
   descanso_segundos INT         NOT NULL CHECK(descanso_segundos >= 0),  -- we use int 4 durations in whole seconds

   PRIMARY KEY  (id_composicion),
   FOREIGN KEY  (id_rutina)    REFERENCES tab_rutina(id_rutina),
   FOREIGN KEY  (id_ejercicio) REFERENCES tab_ejercicio(id_ejercicio) 
);




-- Tabla de entrenamiento diario 
CREATE TABLE IF NOT EXISTS tab_entrenamiento_diario -- Es el registro diario de entrenamiento del usuario, relacionando la rutina que sigue y la fecha
(
    id_entrenamiento_diario VARCHAR(10) NOT NULL,
    id_usuario              VARCHAR(20) NOT NULL,
    id_rutina               VARCHAR(10) NOT NULL,
    fecha_entrenamiento     DATE        NOT NULL  CHECK(fecha_entrenamiento <= CURRENT_DATE), -- we use date to record the day of training

    PRIMARY KEY  (id_entrenamiento_diario), 
    FOREIGN KEY  (id_usuario) REFERENCES tab_usuarios(id_usuario),
    FOREIGN KEY  (id_rutina)  REFERENCES tab_rutina(id_rutina)
);




-- Tabla de ejercicio realizado // 
CREATE TABLE IF NOT EXISTS tab_ejercicio_realizado -- Es el registro de los ejercicios realizados en un entrenamiento diario, con detalles como series, peso y descanso
(
    id_ejercicio_realizado  VARCHAR(10)   NOT NULL,
    id_entrenamiento_diario VARCHAR(10)   NOT NULL,
    id_composicion          VARCHAR(10)   NOT NULL, 
    series_realizadas       SMALLINT      NOT NULL CHECK(series_realizadas > 0), 
    peso_usado              DECIMAL(5,2)  NOT NULL CHECK(peso_usado >= 0), --we use decimal 5,2 for weights in kg with 2 decimal, 4 example 100.00 kg
    tiempo_descanso         INT           NOT NULL CHECK(tiempo_descanso >= 0), --we use int 4 durations in whole seconds
    PRIMARY KEY  (id_ejercicio_realizado),
    FOREIGN KEY  (id_entrenamiento_diario) REFERENCES tab_entrenamiento_diario(id_entrenamiento_diario),
    FOREIGN KEY  (id_composicion)          REFERENCES tab_composicion_rutina(id_composicion)
);



-- =========================
-- 1) tab_usuarios (6)
-- =========================
INSERT INTO tab_usuarios
(id_usuario, nombres, apellidos, email, contrasena_hash, genero, estatura, peso_inicial, edad, tipo_usuario)
VALUES
('U001','Carlos','Lopez','carlos1@mail.com','hash_u001','M',1.75,80.00,25,'Usuario'),
('U002','Ana','Martinez','ana2@mail.com','hash_u002','F',1.62,60.50,28,'Usuario'),
('U003','Diego','Ramirez','diego3@mail.com','hash_u003','M',1.70,72.30,19,'Usuario'),
('U004','Sofia','Gomez','sofia4@mail.com','hash_u004','F',1.58,55.20,22,'Usuario'),
('U005','Luis','Perez','luis5@mail.com','hash_u005','M',1.82,90.10,31,'Usuario'),
('A001','Admin','Principal','admin1@mail.com','hash_a001','M',1.76,75.00,30,'Administrador');
-- =========================
-- 2) tab_objetivos (6)
-- =========================
INSERT INTO tab_objetivos (id_objetivo, nombre_objetivo, descripcion_objetivo) VALUES
('OBJ001','Perder peso','Reducir porcentaje de grasa corporal'),
('OBJ002','Ganar masa muscular','Incrementar masa magra y fuerza'),
('OBJ003','Salud general','Mejorar habitos y condicion fisica'),
('OBJ004','Resistencia','Aumentar capacidad aerobica'),
('OBJ005','Fuerza','Mejorar fuerza en ejercicios base'),
('OBJ006','Movilidad','Mejorar movilidad y flexibilidad');
-- =========================
-- 3) tab_equipo_entrenamiento (6)
-- =========================
INSERT INTO tab_equipo_entrenamiento (id_equipo, nombre_equipo, descripcion_equipo) VALUES
('EQ001','Sin equipo','Ejercicios con peso corporal'),
('EQ002','Mancuernas','Mancuernas ajustables o fijas'),
('EQ003','Barra y discos','Barra con discos'),
('EQ004','Bandas','Bandas elasticas de resistencia'),
('EQ005','Maquinas','Maquinas de gimnasio'),
('EQ006','Kettlebell','Pesa rusa');
-- =========================
-- 4) tab_categoria_ejercicio (6)
-- =========================
INSERT INTO tab_categoria_ejercicio (id_categoria, nombre_categoria, descripcion_categoria) VALUES
('CAT001','Piernas','Ejercicios de tren inferior'),
('CAT002','Pecho','Ejercicios de pectoral'),
('CAT003','Espalda','Ejercicios de dorsal y espalda'),
('CAT004','Brazos','Biceps, triceps y antebrazo'),
('CAT005','Hombros','Deltoides y estabilizadores'),
('CAT006','Core','Abdomen y zona media');
-- =========================
-- 5) tab_rutina (5)
-- =========================
INSERT INTO tab_rutina (id_rutina, nombre_rutina, descripcion_rutina) VALUES
('RUT001','Full body basica','Cuerpo completo 3 dias por semana'),
('RUT002','Hipertrofia torso/pierna','Dividida en torso y pierna'),
('RUT003','Perdida de peso','Enfoque metabolico y circuito'),
('RUT004','Fuerza basica','Sentadilla, banca y peso muerto'),
('RUT005','Movilidad y core','Movilidad + trabajo de abdomen');
-- =========================
-- 6) tab_ejercicio (12)
-- =========================
INSERT INTO tab_ejercicio
(id_ejercicio, id_equipo, id_categoria, nombre_ejercicio, musculo_involucrado, descripcion_ejercicio)
VALUES
('EJ001','EQ003','CAT001','Sentadilla con barra','Piernas','Sentadilla con barra en espalda'),
('EJ002','EQ003','CAT003','Peso muerto','Espalda','Levantamiento desde el suelo con barra'),
('EJ003','EQ002','CAT002','Press pecho mancuernas','Pecho','Press en banco plano con mancuernas'),
('EJ004','EQ001','CAT003','Dominadas','Espalda','Dominadas con peso corporal'),
('EJ005','EQ002','CAT004','Curl biceps mancuernas','Brazos','Curl alterno de pie'),
('EJ006','EQ002','CAT004','Extension triceps mancuerna','Brazos','Extension por encima de la cabeza'),
('EJ007','EQ003','CAT005','Press militar barra','Hombros','Press por encima de la cabeza'),
('EJ008','EQ001','CAT006','Plancha','Core','Isometrico de abdomen'),
('EJ009','EQ005','CAT001','Prensa de piernas','Piernas','Empuje en maquina de piernas'),
('EJ010','EQ004','CAT005','Face pull banda','Hombros','Jalon hacia la cara con banda'),
('EJ011','EQ006','CAT001','Swing kettlebell','Piernas','Balanceo de pesa rusa'),
('EJ012','EQ001','CAT006','Crunch','Core','Flexion de tronco en el suelo');
-- =========================
-- 7) tab_objetivo_usuario (10)
-- =========================
INSERT INTO tab_objetivo_usuario
(id_objetivo_usuario, id_usuario, id_objetivo, fecha_inicio, fecha_fin, estado)
VALUES
('OU001','U001','OBJ001', DATE '2026-01-05', DATE '2026-02-01', FALSE),
('OU002','U001','OBJ005', DATE '2026-02-02', DATE '2026-03-10', TRUE),
('OU003','U002','OBJ002', DATE '2026-01-15', DATE '2026-03-10', TRUE),
('OU004','U002','OBJ006', DATE '2026-02-10', DATE '2026-03-10', TRUE),
('OU005','U003','OBJ003', DATE '2026-02-01', DATE '2026-03-10', TRUE),
('OU006','U003','OBJ004', DATE '2026-02-15', DATE '2026-03-10', TRUE),
('OU007','U004','OBJ006', DATE '2026-02-20', DATE '2026-03-10', TRUE),
('OU008','U005','OBJ001', DATE '2026-01-01', DATE '2026-02-10', FALSE),
('OU009','U005','OBJ002', DATE '2026-02-11', DATE '2026-03-10', TRUE),
('OU010','U005','OBJ005', DATE '2026-02-11', DATE '2026-03-10', TRUE);
-- =========================
-- 8) tab_rutina_usuario (6)
-- =========================
INSERT INTO tab_rutina_usuario
(id_rutina_usuario, id_usuario, id_rutina, inicio_rut, fin_rut, estado)
VALUES
('RUU001','U001','RUT001', DATE '2026-01-20', DATE '2026-02-05', FALSE),
('RUU002','U001','RUT004', DATE '2026-02-06', DATE '2026-03-10', TRUE),
('RUU003','U002','RUT002', DATE '2026-02-01', DATE '2026-03-10', TRUE),
('RUU004','U003','RUT003', DATE '2026-02-05', DATE '2026-03-10', TRUE),
('RUU005','U004','RUT005', DATE '2026-02-10', DATE '2026-03-10', TRUE),
('RUU006','U005','RUT002', DATE '2026-02-01', DATE '2026-03-10', TRUE);
-- =========================
-- 9) tab_registro_peso (15)
-- =========================
INSERT INTO tab_registro_peso (id_registro, id_usuario, peso, fecha_registro) VALUES
('P001','U001',80.0, DATE '2026-02-01'),
('P002','U001',79.4, DATE '2026-02-08'),
('P003','U001',78.9, DATE '2026-02-15'),
('P004','U001',78.3, DATE '2026-02-22'),
('P005','U001',77.9, DATE '2026-03-01'),
('P006','U002',60.5, DATE '2026-02-01'),
('P007','U002',60.2, DATE '2026-02-15'),
('P008','U002',59.9, DATE '2026-03-01'),
('P009','U003',72.3, DATE '2026-02-08'),
('P010','U003',71.8, DATE '2026-03-01'),
('P011','U004',55.2, DATE '2026-02-15'),
('P012','U004',54.9, DATE '2026-03-01'),
('P013','U005',90.1, DATE '2026-02-08'),
('P014','U005',89.4, DATE '2026-02-22'),
('P015','U005',88.9, DATE '2026-03-08');
-- =========================
-- 10) tab_composicion_rutina (15)
-- =========================
INSERT INTO tab_composicion_rutina
(id_composicion, id_rutina, id_ejercicio, series, repeticiones, descanso_segundos)
VALUES
-- RUT004 (fuerza)
('C001','RUT004','EJ001',5,5,180),
('C002','RUT004','EJ003',5,5,180),
('C003','RUT004','EJ002',3,5,180),
('C004','RUT004','EJ008',3,45,60),
-- RUT002 (torso/pierna)
('C005','RUT002','EJ001',4,10,120),
('C006','RUT002','EJ009',4,12,90),
('C007','RUT002','EJ004',4,8,120),
('C008','RUT002','EJ007',3,10,120),
('C009','RUT002','EJ005',3,12,60),
('C010','RUT002','EJ006',3,12,60),
-- RUT003 (metabolica)
('C011','RUT003','EJ011',4,20,60),
('C012','RUT003','EJ012',3,15,45),
-- RUT005 (movilidad/core)
('C013','RUT005','EJ008',3,45,45),
('C014','RUT005','EJ012',3,15,45),
('C015','RUT005','EJ010',3,12,60);
-- =========================
-- 11) tab_entrenamiento_diario (12)
-- =========================
INSERT INTO tab_entrenamiento_diario
(id_entrenamiento_diario, id_usuario, id_rutina, fecha_entrenamiento)
VALUES
('ED001','U001','RUT004', DATE '2026-02-12'),
('ED002','U001','RUT004', DATE '2026-02-16'),
('ED003','U001','RUT004', DATE '2026-02-20'),
('ED004','U001','RUT004', DATE '2026-02-24'),
('ED005','U002','RUT002', DATE '2026-02-11'),
('ED006','U002','RUT002', DATE '2026-02-18'),
('ED007','U002','RUT002', DATE '2026-02-25'),
('ED008','U003','RUT003', DATE '2026-02-14'),
('ED009','U003','RUT003', DATE '2026-02-21'),
('ED010','U004','RUT005', DATE '2026-02-15'),
('ED011','U004','RUT005', DATE '2026-02-22'),
('ED012','U005','RUT002', DATE '2026-02-23');
-- =========================
-- 12) tab_ejercicio_realizado (15)
-- =========================
INSERT INTO tab_ejercicio_realizado
(id_ejercicio_realizado, id_entrenamiento_diario, id_composicion, series_realizadas, peso_usado, tiempo_descanso)
VALUES
-- U001 fuerza
('ER001','ED001','C001',5,90.0,180),
('ER002','ED001','C002',5,25.0,180),
('ER003','ED002','C003',3,100.0,180),
('ER004','ED003','C001',5,92.5,180),
('ER005','ED004','C004',3,0.0,60),
-- U002 torso/pierna
('ER006','ED005','C005',4,60.0,120),
('ER007','ED005','C007',4,0.0,120),
('ER008','ED006','C008',3,35.0,120),
('ER009','ED006','C009',3,12.5,60),
('ER010','ED007','C010',3,20.0,60),
-- U003 metabolica
('ER011','ED008','C011',4,16.0,60),
('ER012','ED009','C012',3,0.0,45),
-- U004 movilidad/core
('ER013','ED010','C013',3,0.0,45),
('ER014','ED011','C015',3,0.0,60),
-- U005 torso/pierna
('ER015','ED012','C006',4,140.0,90);

SELECT * FROM tab_usuarios;

SELECT * FROM tab_usuarios
WHERE tipo_usuario = 'Usuario';

SELECT * FROM tab_rutina
ORDER BY nombre_rutina ASC;

SELECT * FROM tab_ejercicio
LIMIT 5;

SELECT COUNT(*) 
FROM tab_registro_peso;

SELECT SUM(peso_usado) AS total_peso_levantado
FROM tab_ejercicio_realizado
WHERE id_entrenamiento_diario = 'ED001';

SELECT AVG(peso) AS peso_promedio
FROM tab_registro_peso
WHERE id_usuario = 'U001';

SELECT id_categoria, COUNT(*) AS cantidad_ejercicios
FROM tab_ejercicio
GROUP BY id_categoria;

INSERT INTO tab_objetivos (id_objetivo, nombre_objetivo, descripcion_objetivo)
VALUES ('OBJ007', 'Definicion', 'Reducir grasa manteniendo masa muscular');

UPDATE tab_usuarios
SET email = 'nuevo_correo@mail.com'
WHERE id_usuario = 'U001';

DELETE FROM tab_registro_peso
WHERE id_registro = 'P001';

SELECT 
    e.id_ejercicio,
    e.nombre_ejercicio,
    c.nombre_categoria,
    eq.nombre_equipo
FROM tab_ejercicio e
JOIN tab_categoria_ejercicio c  ON e.id_categoria = c.id_categoria
JOIN tab_equipo_entrenamiento eq ON e.id_equipo = eq.id_equipo;

SELECT * FROM tab_usuarios
WHERE id_usuario IN (
    SELECT DISTINCT id_usuario
    FROM tab_objetivo_usuario
    WHERE estado = TRUE
);

SELECT 
    id_usuario,
    peso_inicial,
    CASE 
        WHEN peso_inicial > 90 THEN 'Peso alto'
        WHEN peso_inicial BETWEEN 70 AND 90 THEN 'Peso medio'
        ELSE 'Peso bajo'
    END AS categoria_peso
FROM tab_usuarios;

SELECT id_usuario
FROM tab_entrenamiento_diario
UNION
SELECT id_usuario
FROM tab_registro_peso;

SELECT id_usuario
FROM tab_entrenamiento_diario
UNION ALL
SELECT id_usuario
FROM tab_registro_peso;

SELECT id_objetivo, COUNT(*) AS veces_asignado
FROM tab_objetivo_usuario
GROUP BY id_objetivo
HAVING COUNT(*) > 1;

SELECT * FROM tab_rutina r
WHERE EXISTS (
    SELECT 1
    FROM tab_rutina_usuario ru
    WHERE ru.id_rutina = r.id_rutina
);

SELECT *
FROM tab_usuarios
WHERE email LIKE '%@mail.com';

SELECT *
FROM tab_registro_peso
WHERE id_usuario = 'U001'
  AND fecha_registro BETWEEN DATE '2026-02-01' AND DATE '2026-02-28';