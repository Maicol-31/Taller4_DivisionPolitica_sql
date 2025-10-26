
CREATE DATABASE DivisionPolitica

--Usar La base de datos 
USE DivisionPolitica

-- Tabla MONEDA
IF OBJECT_ID('Moneda', 'U') IS NULL
BEGIN
    CREATE TABLE Moneda(
        Id INT IDENTITY PRIMARY KEY,
        Moneda VARCHAR(100) NOT NULL,
        Sigla VARCHAR(10)
    )

    INSERT INTO Moneda (Moneda, Sigla) VALUES
    ('Peso Colombiano', 'COP'),
    ('Dólar Americano', 'USD'),
    ('Euro', 'EUR')
END
GO

-- Tabla PAIS
IF OBJECT_ID('Pais', 'U') IS NULL
BEGIN
    CREATE TABLE Pais(
        Id INT IDENTITY PRIMARY KEY,
        Nombre VARCHAR(100),
        IdMoneda INT
    )

    ALTER TABLE Pais
    ADD CONSTRAINT FK_Pais_Moneda FOREIGN KEY (IdMoneda) REFERENCES Moneda(Id)

    INSERT INTO Pais (Nombre, IdMoneda) VALUES
    ('Colombia', 1),
    ('Estados Unidos', 2),
    ('España', 3)
END
GO

-- Agregar columna Moneda si no existe
IF COL_LENGTH('Pais', 'Moneda') IS NULL
BEGIN
    ALTER TABLE Pais ADD Moneda VARCHAR(100) NULL
END
GO

-- Agregar columna SiglaMoneda si no existe
IF COL_LENGTH('Pais', 'SiglaMoneda') IS NULL
BEGIN
    ALTER TABLE Pais ADD SiglaMoneda VARCHAR(10) NULL
END
GO

-- Confirmar que las columnas fueron agregadas
SELECT COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'Pais'
GO

-- Copiar la información desde la tabla Moneda hacia Pais
-- Esto conserva los datos antes de eliminar la relación
UPDATE P
SET 
    P.Moneda = M.Moneda,
    P.SiglaMoneda = M.Sigla
FROM Pais AS P
INNER JOIN Moneda AS M ON P.IdMoneda = M.Id
WHERE P.IdMoneda IS NOT NULL
GO

-- Agregar columna Mapa
IF COL_LENGTH('Pais', 'Mapa') IS NULL
BEGIN
    ALTER TABLE Pais ADD Mapa VARBINARY(MAX) NULL
END
GO

-- Agregar columna Bandera
IF COL_LENGTH('Pais', 'Bandera') IS NULL
BEGIN
    ALTER TABLE Pais ADD Bandera VARBINARY(MAX) NULL
END
GO

-- Eliminar la clave foránea si existe
DECLARE @fk NVARCHAR(200)
SELECT @fk = name 
FROM sys.foreign_keys 
WHERE parent_object_id = OBJECT_ID('Pais') 
  AND referenced_object_id = OBJECT_ID('Moneda')

IF @fk IS NOT NULL
BEGIN
    DECLARE @sql NVARCHAR(MAX)
    SET @sql = 'ALTER TABLE Pais DROP CONSTRAINT ' + @fk
    EXEC(@sql)
END
GO

-- Eliminar la columna IdMoneda
IF COL_LENGTH('Pais', 'IdMoneda') IS NOT NULL
BEGIN
    ALTER TABLE Pais DROP COLUMN IdMoneda
END
GO

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Pais'
GO

-- Visualizar la información actualizada de la tabla Pais
SELECT * FROM Pais
GO
