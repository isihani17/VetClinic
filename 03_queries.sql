USE VetClinic;
GO

-- Fråga 1: Vilka besök har en viss veterinär nästa vecka, med djurets namn och ägarens telefonnummer?
-- Nästa vecka räknas ut från dagens datum (1900-01-01 var en måndag).
DECLARE @VetId INT = 1;
DECLARE @NextMonday DATE = DATEADD(DAY,
    7 - (DATEDIFF(DAY, '19000101', CAST(GETDATE() AS DATE)) % 7),
    CAST(GETDATE() AS DATE));

SELECT v.StartTime, a.Name AS AnimalName, o.Phone AS OwnerPhone
FROM Visit v
INNER JOIN Animal a ON a.AnimalId = v.AnimalId
INNER JOIN Owner o  ON o.OwnerId  = a.OwnerId
WHERE v.VetId = @VetId
  AND v.StartTime >= @NextMonday AND v.StartTime < DATEADD(DAY, 7, @NextMonday)
  AND v.Status <> 'Cancelled'
ORDER BY v.StartTime;


-- Fråga 2: Visa hela besökshistoriken för ett visst djur, med datum, veterinär och behandlingar.
DECLARE @AnimalId INT = 1;

SELECT v.StartTime, v.Status,
       vet.FirstName + N' ' + vet.LastName AS Vet,
       t.Name AS Treatment
FROM Visit v
INNER JOIN Vet vet ON vet.VetId = v.VetId
LEFT JOIN VisitTreatment vt ON vt.VisitId = v.VisitId
LEFT JOIN Treatment t ON t.TreatmentId = vt.TreatmentId
WHERE v.AnimalId = @AnimalId
ORDER BY v.StartTime;


-- Fråga 3: Vilka djurägare har mer än ett djur?
SELECT o.OwnerId, o.FirstName, o.LastName, COUNT(a.AnimalId) AS NumberOfAnimals
FROM Owner o
INNER JOIN Animal a ON a.OwnerId = o.OwnerId
GROUP BY o.OwnerId, o.FirstName, o.LastName
HAVING COUNT(a.AnimalId) > 1
ORDER BY NumberOfAnimals DESC;


-- Fråga 4: Hur mycket har varje djurägare betalat totalt för genomförda besök?
SELECT o.FirstName, o.LastName, ISNULL(SUM(vt.Price), 0) AS TotalPaid
FROM Owner o
LEFT JOIN Animal a ON a.OwnerId = o.OwnerId
LEFT JOIN Visit v ON v.AnimalId = a.AnimalId AND v.Status = 'Completed'
LEFT JOIN VisitTreatment vt ON vt.VisitId = v.VisitId
GROUP BY o.OwnerId, o.FirstName, o.LastName
ORDER BY TotalPaid DESC, o.LastName;


-- Fråga 5: Vilka veterinärer har specialiteten kirurgi?
SELECT v.FirstName, v.LastName
FROM Vet v
INNER JOIN VetSpecialty vs ON vs.VetId = v.VetId
INNER JOIN Specialty s ON s.SpecialtyId = vs.SpecialtyId
WHERE s.Name = N'Kirurgi'
ORDER BY v.LastName;


-- Fråga 6: Vilka djur har aldrig besökt kliniken?
-- Ett djur räknas som besökt när det har minst ett genomfört besök.
SELECT a.AnimalId, a.Name
FROM Animal a
LEFT JOIN Visit v ON v.AnimalId = a.AnimalId AND v.Status = 'Completed'
WHERE v.VisitId IS NULL;


-- Fråga 7: Vilka är de tre vanligaste behandlingarna?
SELECT TOP (3) t.Name, COUNT(*) AS TimesPerformed
FROM Treatment t
INNER JOIN VisitTreatment vt ON vt.TreatmentId = t.TreatmentId
GROUP BY t.TreatmentId, t.Name
ORDER BY TimesPerformed DESC;


-- Fråga 8: Hur många genomförda besök har varje veterinär haft, och hur många avbokningar?
SELECT vet.FirstName, vet.LastName,
       COUNT(CASE WHEN v.Status = 'Completed' THEN 1 END) AS CompletedVisits,
       COUNT(CASE WHEN v.Status = 'Cancelled' THEN 1 END) AS CancelledVisits
FROM Vet vet
LEFT JOIN Visit v ON v.VetId = vet.VetId
GROUP BY vet.VetId, vet.FirstName, vet.LastName
ORDER BY CompletedVisits DESC, vet.LastName;


-- Extra: Vilka veterinärer arbetar fortfarande på kliniken?
SELECT VetId, FirstName, LastName
FROM Vet
WHERE IsActive = 1
ORDER BY LastName;



-- CRUD, INSERT: Boka ett nytt besök för Roi hos Daniel.
INSERT INTO Visit (AnimalId, VetId, StartTime)
VALUES (8, 5, '2027-06-01 09:00');


-- CRUD, UPDATE: Avboka besök 10. Besöket raderas inte, bara statusen ändras.
UPDATE Visit
SET Status = 'Cancelled'
WHERE VisitId = 10;


-- CRUD, DELETE: Behandlingen Ormkur lades till på besök 8 av misstag och tas bort.
INSERT INTO VisitTreatment (VisitId, TreatmentId, Price)
VALUES (8, 6, 250.00);

DELETE FROM VisitTreatment
WHERE VisitId = 8 AND TreatmentId = 6;



-- Tester av reglerna (ta bort -- för att prova, båda ska ge fel):

-- Ska misslyckas: Daniel är redan bokad 2027-06-01 09:00 (unikt index).
-- INSERT INTO Visit (AnimalId, VetId, StartTime) VALUES (2, 5, '2027-06-01 09:00');

-- Ska misslyckas: ägaren har djur (främmande nyckel).
-- DELETE FROM Owner WHERE OwnerId = 1;