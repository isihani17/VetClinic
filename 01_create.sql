CREATE DATABASE VetClinic;
GO

USE VetClinic;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE Species (
    SpeciesId INT IDENTITY(1,1) PRIMARY KEY,
    Name      NVARCHAR(50) NOT NULL UNIQUE
);


CREATE TABLE Breed (
    BreedId   INT IDENTITY(1,1) PRIMARY KEY,
    SpeciesId INT NOT NULL FOREIGN KEY REFERENCES Species(SpeciesId),
    Name      NVARCHAR(50) NOT NULL
);


CREATE TABLE Owner (
    OwnerId    INT IDENTITY(1,1) PRIMARY KEY,
    FirstName  NVARCHAR(50)  NOT NULL,
    LastName   NVARCHAR(50)  NOT NULL,
    Phone      NVARCHAR(20)  NOT NULL,
    Email      NVARCHAR(100) NOT NULL UNIQUE,
    Street     NVARCHAR(100) NOT NULL,
    PostalCode NVARCHAR(10)  NOT NULL,
    City       NVARCHAR(50)  NOT NULL
);


CREATE TABLE Animal (
    AnimalId   INT IDENTITY(1,1) PRIMARY KEY,
    OwnerId    INT NOT NULL FOREIGN KEY REFERENCES Owner(OwnerId),
    BreedId    INT NOT NULL FOREIGN KEY REFERENCES Breed(BreedId),
    Name       NVARCHAR(50) NOT NULL,
    BirthDate  DATE NULL,
    ChipNumber NVARCHAR(15) NULL
);

-- Chipnumret är unikt, men alla djur har inte chip (NULL).
CREATE UNIQUE INDEX UX_Animal_ChipNumber
    ON Animal(ChipNumber)
    WHERE ChipNumber IS NOT NULL;


-- IsActive = 0 betyder att veterinären har slutat. Raden tas inte bort,
-- eftersom gamla besök pekar på veterinären.
CREATE TABLE Vet (
    VetId         INT IDENTITY(1,1) PRIMARY KEY,
    FirstName     NVARCHAR(50) NOT NULL,
    LastName      NVARCHAR(50) NOT NULL,
    LicenseNumber NVARCHAR(20) NOT NULL UNIQUE,
    IsActive      BIT NOT NULL DEFAULT 1
);


CREATE TABLE Specialty (
    SpecialtyId INT IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(50) NOT NULL UNIQUE
);


CREATE TABLE VetSpecialty (
    VetId       INT NOT NULL FOREIGN KEY REFERENCES Vet(VetId),
    SpecialtyId INT NOT NULL FOREIGN KEY REFERENCES Specialty(SpecialtyId),
    PRIMARY KEY (VetId, SpecialtyId)
);


CREATE TABLE Visit (
    VisitId   INT IDENTITY(1,1) PRIMARY KEY,
    AnimalId  INT NOT NULL FOREIGN KEY REFERENCES Animal(AnimalId),
    VetId     INT NOT NULL FOREIGN KEY REFERENCES Vet(VetId),
    StartTime DATETIME2 NOT NULL,
    Status    NVARCHAR(20) NOT NULL DEFAULT 'Booked',
    CHECK (Status IN ('Booked', 'Completed', 'Cancelled'))
);

-- En veterinär kan inte ha två besök samtidigt, men avbokade besök räknas inte.
CREATE UNIQUE INDEX UX_Visit_Vet_StartTime
    ON Visit(VetId, StartTime)
    WHERE Status <> 'Cancelled';


CREATE TABLE Treatment (
    TreatmentId   INT IDENTITY(1,1) PRIMARY KEY,
    Name          NVARCHAR(100) NOT NULL UNIQUE,
    StandardPrice DECIMAL(10,2) NOT NULL CHECK (StandardPrice >= 0)
);


CREATE TABLE VisitTreatment (
    VisitId     INT NOT NULL FOREIGN KEY REFERENCES Visit(VisitId),
    TreatmentId INT NOT NULL FOREIGN KEY REFERENCES Treatment(TreatmentId),
    Price       DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    PRIMARY KEY (VisitId, TreatmentId)
);


CREATE TABLE Journal (
    VisitId   INT NOT NULL PRIMARY KEY FOREIGN KEY REFERENCES Visit(VisitId),
    Note      NVARCHAR(MAX) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);