-- 04_security.sql
-- En login och en databasanvändare för en tänkt app (receptionens bokningsapp),
-- med bara de rättigheter den behöver.

USE master;
GO

-- Lösenordet är bara ett exempel. I verkligheten ska det inte stå i koden.
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'VetClinicReception')
    CREATE LOGIN VetClinicReception
        WITH PASSWORD = 'ChangeMe_Str0ng!Pass1', CHECK_POLICY = ON;
GO

USE VetClinic;
GO

CREATE USER VetClinicReception FOR LOGIN VetClinicReception;
GO

CREATE ROLE ReceptionRole;
CREATE ROLE VetRole;
GO

ALTER ROLE ReceptionRole ADD MEMBER VetClinicReception;
GO

-- Receptionen: läsa referensdata
GRANT SELECT ON Species      TO ReceptionRole;
GRANT SELECT ON Breed        TO ReceptionRole;
GRANT SELECT ON Treatment    TO ReceptionRole;
GRANT SELECT ON Specialty    TO ReceptionRole;
GRANT SELECT ON Vet          TO ReceptionRole;
GRANT SELECT ON VetSpecialty TO ReceptionRole;

-- Receptionen: läsa, skapa och ändra ägare, djur och besök (inget DELETE)
GRANT SELECT, INSERT, UPDATE ON Owner          TO ReceptionRole;
GRANT SELECT, INSERT, UPDATE ON Animal         TO ReceptionRole;
GRANT SELECT, INSERT, UPDATE ON Visit          TO ReceptionRole;
GRANT SELECT, INSERT, UPDATE ON VisitTreatment TO ReceptionRole;

-- Journal: bara veterinärer
GRANT SELECT, INSERT, UPDATE ON Journal TO VetRole;
GRANT SELECT ON Visit  TO VetRole;
GRANT SELECT ON Animal TO VetRole;
GO


-- Test: receptionen ska kunna läsa Owner men inte Journal
EXECUTE AS USER = 'VetClinicReception';

SELECT COUNT(*) AS OwnersVisibleToReception FROM Owner;

BEGIN TRY
    SELECT * FROM Journal;
END TRY
BEGIN CATCH
    PRINT 'Förväntat fel: ' + ERROR_MESSAGE();
END CATCH;

REVERT;
GO