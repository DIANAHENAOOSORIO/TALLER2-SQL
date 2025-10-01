CREATE DATABASE DiscografiaNueva;
GO

USE DiscografiaNueva;
GO

-- TABLAS
CREATE TABLE Pais2 (
    Id INT PRIMARY KEY IDENTITY,
    Nombre NVARCHAR(100) NOT NULL
);

CREATE TABLE TipoInterprete (
    Id INT PRIMARY KEY IDENTITY,
    Tipo NVARCHAR(50) NOT NULL
);

CREATE TABLE Interprete (
    Id INT PRIMARY KEY IDENTITY,
    Nombre NVARCHAR(100) NOT NULL,
    IdPais INT FOREIGN KEY REFERENCES Pais2(Id),
    IdTipoInterprete INT FOREIGN KEY REFERENCES TipoInterprete(Id)
);

CREATE TABLE Compositor (
    Id INT PRIMARY KEY IDENTITY,
    Nombre NVARCHAR(100) NOT NULL
);

CREATE TABLE Cancion (
    Id INT PRIMARY KEY IDENTITY,
    Titulo NVARCHAR(100) NOT NULL
);

CREATE TABLE Cancion_Compositor (
    IdCancion INT FOREIGN KEY REFERENCES Cancion(Id),
    IdCompositor INT FOREIGN KEY REFERENCES Compositor(Id)
);

CREATE TABLE Ritmo (
    Id INT PRIMARY KEY IDENTITY,
    Ritmo NVARCHAR(50) NOT NULL
);

CREATE TABLE Interpretacion (
    Id INT PRIMARY KEY IDENTITY,
    IdCancion INT FOREIGN KEY REFERENCES Cancion(Id),
    IdInterprete INT FOREIGN KEY REFERENCES Interprete(Id),
    IdRitmo INT FOREIGN KEY REFERENCES Ritmo(Id)
);


-- Países
INSERT INTO Pais2 (Nombre) VALUES ('Colombia'), ('Mexico'), ('España');

-- Tipos de intérprete
INSERT INTO TipoInterprete (Tipo) VALUES ('Solista'), ('Grupo');

-- Intérpretes
INSERT INTO Interprete (Nombre, IdPais, IdTipoInterprete) 
VALUES ('JUANES', 1, 1), ('Grupo Niche', 1, 2), ('Luis Miguel', 2, 1);

-- Compositores
INSERT INTO Compositor (Nombre) VALUES ('JUANES'), ('Manuel Alejandro'), ('Luis Miguel');

-- Canciones
INSERT INTO Cancion (Titulo) VALUES ('Lluvia'), ('Candilejas'), ('Malagueña'), ('A Dios le Pido');

-- Relación canciones - compositores
INSERT INTO Cancion_Compositor VALUES (1, 1); -- Lluvia - JUANES
INSERT INTO Cancion_Compositor VALUES (2, 2); -- Candilejas - Manuel Alejandro
INSERT INTO Cancion_Compositor VALUES (3, 2); -- Malagueña - Manuel Alejandro
INSERT INTO Cancion_Compositor VALUES (4, 1); -- A Dios le Pido - JUANES

-- Ritmos
INSERT INTO Ritmo (Ritmo) VALUES ('Balada'), ('Salsa'), ('Pop');

-- Interpretaciones
INSERT INTO Interpretacion (IdCancion, IdInterprete, IdRitmo)
VALUES (1, 1, 3),   -- Lluvia por JUANES en Pop
       (1, 2, 2),   -- Lluvia por Grupo Niche en Salsa
       (2, 3, 1),   -- Candilejas por Luis Miguel en Balada
       (3, 3, 1),   -- Malagueña por Luis Miguel en Balada
       (4, 1, 3);   -- A Dios le Pido por JUANES en Pop



-- a. ¿Cuántas canciones ha compuesto JUANES?
SELECT COUNT(*) AS TotalCanciones
FROM Cancion C
JOIN Cancion_Compositor CC ON C.Id = CC.IdCancion
JOIN Compositor CO ON CC.IdCompositor = CO.Id
WHERE CHARINDEX('JUANES', CO.Nombre) > 0;

-- b. Interpretaciones de la canción "Lluvia" y en qué ritmos
SELECT I.Nombre AS Interprete, R.Ritmo, C.Titulo
FROM Interpretacion IT
JOIN Interprete I ON IT.IdInterprete = I.Id
JOIN Ritmo R ON IT.IdRitmo = R.Id
JOIN Cancion C ON IT.IdCancion = C.Id
WHERE C.Titulo = 'Lluvia';

-- c. Canciones con el mismo Intérprete y Compositor del ritmo “Balada”
SELECT C.Titulo AS Cancion, I.Nombre AS Interprete, CO.Nombre AS Compositor
FROM Cancion C
JOIN Cancion_Compositor CC ON C.Id = CC.IdCancion
JOIN Compositor CO ON CC.IdCompositor = CO.Id
JOIN Interpretacion IT ON IT.IdCancion = C.Id
JOIN Interprete I ON IT.IdInterprete = I.Id
JOIN TipoInterprete TI ON I.IdTipoInterprete = TI.Id
JOIN Ritmo R ON IT.IdRitmo = R.Id
WHERE R.Ritmo = 'Balada'
  AND TI.Tipo = 'Solista'
  AND CHARINDEX(I.Nombre, CO.Nombre) > 0;

-- d. Países que tienen grupos del ritmo “Salsa”
SELECT DISTINCT P.Nombre AS Pais
FROM Interpretacion IT
JOIN Interprete I ON IT.IdInterprete = I.Id
JOIN TipoInterprete TI ON I.IdTipoInterprete = TI.Id
JOIN Pais2 P ON I.IdPais = P.Id
JOIN Ritmo R ON IT.IdRitmo = R.Id
WHERE R.Ritmo = 'Salsa'
  AND TI.Tipo = 'Grupo';

-- e. ¿Quiénes interpretan las canciones “Candilejas” y “Malagueña”?
SELECT C.Titulo, I.Nombre AS Interprete
FROM Interpretacion IT
JOIN Cancion C ON IT.IdCancion = C.Id
JOIN Interprete I ON IT.IdInterprete = I.Id
WHERE C.Titulo IN ('Candilejas', 'Malagueña');

-- f. Artistas que son intérpretes y compositores a la vez
SELECT I.Nombre,
       COUNT(DISTINCT CC.IdCancion) AS CancionesCompuestas,
       COUNT(DISTINCT IT.IdCancion) AS CancionesInterpretadas
FROM Interprete I
JOIN Compositor CO ON I.Nombre = CO.Nombre
LEFT JOIN Cancion_Compositor CC ON CO.Id = CC.IdCompositor
LEFT JOIN Interpretacion IT ON I.Id = IT.IdInterprete
GROUP BY I.Nombre;
