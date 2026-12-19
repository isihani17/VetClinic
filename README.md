Djurkliniken Tassen – databas (Case A)
Namn: Ismete Hani

1. Så kör man skripten

Kör filerna i den här ordningen på en tom SQL Server:

01_create.sql – skapar databasen VetClinic och alla tabeller
02_seed.sql – lägger in testdata
03_queries.sql – svar på frågorna i caset, plus INSERT, UPDATE och DELETE
04_security.sql – skapar en login, en användare och roller

Jag har testat på SQL Server 2022 Express i SSMS. Kör hela filen med F5. Om man vill köra om allt måste man först ta bort databasen med DROP DATABASE VetClinic.

2. ER-diagram

ER-diagram

Jag har elva tabeller:

Species och Breed: en art har många raser. Ett djur har en ras. Jag sparar inte arten i Animal, för man hittar den via rasen.
Owner och Animal: en ägare kan ha flera djur. Varje djur har en ägare.
Vet, Specialty och VetSpecialty: en veterinär kan ha flera specialiteter, och flera veterinärer kan ha samma. Därför har jag en kopplingstabell, VetSpecialty. Vet har också IsActive, som visar om veterinären fortfarande arbetar på kliniken.
Visit: ett besök är ett djur hos en veterinär på en viss tid.
Treatment och VisitTreatment: ett besök kan ha flera behandlingar, och en behandling kan vara med på många besök. Därför har jag en kopplingstabell, VisitTreatment. Där sparar jag också priset.
Journal: en anteckning per besök.

I diagrammet står decimal(10_2) med understreck, för Mermaid tillåter inte kommatecken. I SQL är det decimal(10,2).

3. Antaganden
Ett djur har "besökt kliniken" när det har minst ett genomfört besök (Completed).
E-posten är unik för varje ägare. Det är mitt eget val.
Priset sparas på varje besök, eftersom standardpriset kan ändras.
Om ett djur byter ägare ändrar man OwnerId. Jag sparar inte gamla ägare.
Avbokade besök tas inte bort. De får status Cancelled.
Ett besök kan sakna journal, till exempel om det inte är genomfört än.
En veterinär som slutat tas inte bort, eftersom gamla besök pekar på henne eller honom. I stället sätts IsActive till 0.
"Nästa vecka" i fråga 1 räknas ut från dagens datum (måndag till söndag veckan efter). De bokade besöken i testdatan läggs också på nästa vecka, så frågan ger svar vilken dag man än kör skripten.
4. Ändringar efter den muntliga redovisningen

Jag har gjort två ändringar efter redovisningen:

Ny kolumn IsActive i Vet (BIT NOT NULL DEFAULT 1). Syftet är att man ska kunna sluta använda en veterinär som slutat utan att radera henne eller honom, eftersom gamla besök pekar på veterinären. Jag la också in en inaktiv veterinär i testdatan. Diagrammet är uppdaterat.
Fråga 1 räknar ut nästa vecka från dagens datum i stället för fasta datum, och de bokade besöken i testdatan följer samma regel. På så sätt blir resultatet inte tomt om man kör skripten en annan vecka.
5. Regler i databasen
Regel i caset	Så gör jag
Chipnumret är unikt	Unikt index på ChipNumber, men bara när det inte är NULL (alla djur har inte chip)
En veterinär kan inte ha två besök samma tid	Unikt index på VetId och StartTime, men inte för avbokade besök, så att tiden kan bokas igen
Avbokade besök ska finnas kvar	Status har en CHECK: Booked, Completed eller Cancelled
Priset som gällde ska stå kvar	Kolumnen Price i VisitTreatment
Varje djur har en ägare	OwnerId är NOT NULL och en främmande nyckel
Legitimationsnumret är unikt	UNIQUE på LicenseNumber
En veterinär som slutat ska inte raderas	IsActive i Vet (0 = arbetar inte längre)
Tester

Jag har testat reglerna. Båda ska ge fel. De ligger som kommentarer längst ner i 03_queries.sql.

sql
-- Samma veterinär, samma tid: Msg 2601 (unikt index)
INSERT INTO Visit (AnimalId, VetId, StartTime) VALUES (2, 5, '2027-06-01 09:00');

-- Ta bort en ägare som har djur: Msg 547 (främmande nyckel)
DELETE FROM Owner WHERE OwnerId = 1;

Det första testet ger fel först efter att INSERT-satsen i 03_queries.sql har bokat Daniel (VetId 5) den tiden.

6. Säkerhet

Känsliga uppgifter. Journalen (Journal.Note) är känslig, för där står information om djurets hälsa. Ägarnas namn, telefon, e-post och adress är personuppgifter. Databasen har inga lösenord, för caset har ingen inloggning.

Behörigheter. I 04_security.sql har jag skapat en login, VetClinicReception, och två roller:

ReceptionRole får läsa de flesta tabeller och skapa och ändra ägare, djur och besök. Den får inte se Journal.
VetRole får läsa och skriva Journal.

Ingen får radera (DELETE), för kliniken tar inte bort data. Jag har testat att receptionen får "permission denied" på Journal.

Anslutning utan lösenord i koden. Lösenordet i skriptet är bara ett exempel. En app ska inte ha lösenordet i koden eller på GitHub. Den kan läsa det från en miljövariabel eller använda Windows-inloggning.

SQL-injektion. Appen ska använda parametrar (till exempel @VetId) och inte klistra ihop SQL med text från användaren. Då räknas indata alltid som data och inte som kod.

7. Reflektion

Resultat. Alla åtta frågor i caset går att svara på, och jag har kört alla fyra skripten i ordning på en tom databas. Jag har testat att reglerna fungerar: dubbelbokning av en veterinär och radering av en ägare med djur ger fel som de ska, och receptionen får inte läsa Journal.

Designval. Det svåraste var att en veterinär inte kan ha två besök samtidigt. Jag tänkte först på ett vanligt UNIQUE på VetId och StartTime. Men då går det inte att boka om en tid som är avbokad. Jag kunde också använda en trigger, men det är mer kod. Jag valde ett unikt index med filter, för det är enkelt och databasen skyddar regeln själv. Jag valde också text med CHECK för Status i stället för en egen tabell, eftersom det bara finns tre värden. Journal ligger i en egen tabell så att jag kan styra vem som får läsa den. För veterinärer som slutar övervägde jag att radera dem eller att lägga till IsActive. Jag valde IsActive, eftersom gamla besök och journaler annars skulle tappa sin veterinär.

Risker. Journalen är känslig. Behörigheterna hindrar receptionen, men datan är inte krypterad och en administratör kan läsa allt. En annan risk är att man inte kan ta bort en ägare som har djur. Det är med flit, men det betyder att fel i registreringen måste rättas till för hand. IsActive hindrar inte i sig att någon bokar ett besök hos en inaktiv veterinär. Det måste appen kontrollera, eller så behövs en trigger. Exempellösenordet i skriptet måste bytas i en riktig miljö.

Bygga vidare. Jag har redan byggt vidare på två saker efter redovisningen: IsActive och att fråga 1 räknar ut nästa vecka från dagens datum. Nästa steg skulle vara att spara historik över tidigare ägare till ett djur (en egen tabell med datum från och till), att kryptera journalanteckningarna och att logga vem som har läst en journal. Jag har inte gjort det nu, eftersom det blir mycket mer att underhålla och jag vill kunna förklara allt jag lämnar in.
