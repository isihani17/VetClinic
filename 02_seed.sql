USE VetClinic;
GO

INSERT INTO Species (Name) VALUES
(N'Hund'), (N'Katt'), (N'Kanin'), (N'Hamster'), (N'Papegoja');

INSERT INTO Breed (SpeciesId, Name) VALUES
(1, N'Labrador'),
(1, N'Blandras'),
(2, N'Perser'),
(2, N'Huskatt'),
(3, N'Dvargkanin'),
(4, N'Guldhamster');


INSERT INTO Owner (FirstName, LastName, Phone, Email, Street, PostalCode, City) VALUES
(N'Blerona', N'Kolonja', N'0701234501', N'blerona.kolonja@gmail.com',  N'Storgatan 12',   N'43130', N'Mölndal'),
(N'Fatos',   N'Hani',    N'0702345602', N'fatos.hani@outlook.com',      N'Kungsgatan 5',   N'41101', N'Göteborg'),
(N'Adelina', N'Vinca',   N'0703456703', N'adelina.vinca@yahoo.com',     N'Västra vägen 3', N'43133', N'Mölndal'),
(N'Ismete',  N'Hani',    N'0704567804', N'ismete.hani@gmail.com',       N'Björkvägen 8',   N'43150', N'Mölndal'),
(N'Nina',    N'Bardhi',  N'0705678905', N'nina.bardhi@outlook.com',     N'Älvgatan 21',    N'41250', N'Göteborg');

-- IsActive = 0 betyder att veterinären har slutat (Petra har inga besök)
INSERT INTO Vet (FirstName, LastName, LicenseNumber, IsActive) VALUES
(N'Hanna',  N'Andersson', N'VET-1001', 1),
(N'Klara',  N'Ekström',   N'VET-1002', 1),
(N'Johan',  N'Persson',   N'VET-1003', 1),
(N'Zeynap', N'Olsson',    N'VET-1004', 1),
(N'Daniel', N'Karlsson',  N'VET-1005', 1),
(N'Petra',  N'Lund',      N'VET-1006', 0);

INSERT INTO Specialty (Name) VALUES
(N'Kirurgi'), (N'Tandvård'), (N'Exotiska djur'), (N'Hud och allergi'), (N'Ögon');


INSERT INTO Animal (OwnerId, BreedId, Name, BirthDate, ChipNumber) VALUES
(1, 1, N'Bella',  '2019-03-12', '752098100000001'),
(1, 3, N'Max',    '2021-06-01', NULL),
(2, 2, N'Rex',    NULL,         '752098100000002'),
(3, 4, N'Fidus',  '2020-11-20', '752098100000003'),
(3, 5, N'Nale',   '2022-02-14', NULL),
(3, 6, N'Pytte',  '2023-05-05', NULL),
(4, 1, N'Mara',   '2018-08-30', '752098100000004'),
(4, 3, N'Roi',    '2017-01-09', NULL);


INSERT INTO VetSpecialty (VetId, SpecialtyId) VALUES
(1, 1),   -- Hanna: Kirurgi
(1, 2),   -- Hanna: Tandvård
(2, 1),   -- Klara: Kirurgi
(3, 3),   -- Johan: Exotiska djur
(4, 2);   -- Zeynap: Tandvård

INSERT INTO Treatment (Name, StandardPrice) VALUES
(N'Vaccination',    450.00),
(N'Tandrengöring', 1200.00),
(N'Hälsokontroll',  550.00),
(N'Kastrering',    2500.00),
(N'Röntgen',       1500.00),
(N'Ormkur',         250.00);


-- Nästa måndag räknas ut från dagens datum (1900-01-01 var en måndag),
-- så att de bokade besöken alltid hamnar nästa vecka.
DECLARE @NextMonday DATETIME2 = DATEADD(DAY,
    7 - (DATEDIFF(DAY, '19000101', CAST(GETDATE() AS DATE)) % 7),
    CAST(CAST(GETDATE() AS DATE) AS DATETIME2));

INSERT INTO Visit (AnimalId, VetId, StartTime, Status) VALUES
(1, 1, '2026-11-05 09:00', 'Completed'),
(1, 2, '2026-11-20 10:30', 'Completed'),
(2, 1, '2026-11-12 14:00', 'Completed'),
(3, 4, '2026-11-18 13:00', 'Cancelled'),
(4, 4, '2026-11-18 13:00', 'Completed'),
(4, 2, '2026-12-01 09:30', 'Completed'),
(6, 3, '2026-12-03 11:00', 'Completed'),
(7, 1, '2026-12-10 15:00', 'Completed'),
(1, 1, DATEADD(MINUTE,  540, @NextMonday), 'Booked'),   -- måndag 09:00
(5, 3, DATEADD(MINUTE, 2040, @NextMonday), 'Booked'),   -- tisdag 10:00
(7, 2, DATEADD(MINUTE, 3690, @NextMonday), 'Booked'),   -- onsdag 13:30
(3, 2, '2026-11-25 08:30', 'Cancelled');


INSERT INTO VisitTreatment (VisitId, TreatmentId, Price) VALUES
(1, 1, 400.00),   -- vaccination, äldre pris (standardpriset är nu 450)
(1, 3, 550.00),
(2, 5, 1500.00),
(3, 1, 450.00),
(3, 2, 1200.00),
(5, 2, 1200.00),
(6, 1, 450.00),
(6, 3, 550.00),
(7, 3, 550.00),
(8, 4, 2500.00),
(8, 1, 450.00);


INSERT INTO Journal (VisitId, Note) VALUES
(1, N'Årlig vaccination och hälsokontroll. Allt normalt.'),
(2, N'Röntgen av vänster framben. Ingen fraktur.'),
(3, N'Vaccination och tandrengöring. Lite tandsten.'),
(5, N'Tandrengöring utan komplikationer.'),
(6, N'Vaccination och hälsokontroll. Bra vikt.'),
(7, N'Hälsokontroll av hamster. Frisk och pigg.');

SELECT COUNT(*) FROM Visit;           -- 12
SELECT COUNT(*) FROM VisitTreatment;  -- 11
SELECT COUNT(*) FROM Journal;         -- 6