

/* 1. Schema */
IF SCHEMA_ID(N'CW2') IS NULL
    EXEC(N'CREATE SCHEMA CW2');
GO

/* 2. Core tables */
IF OBJECT_ID(N'CW2.MEMBER_PROFILE', N'U') IS NULL
BEGIN
    CREATE TABLE CW2.MEMBER_PROFILE
    (
        MemberID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_MEMBER_PROFILE PRIMARY KEY,
        Username VARCHAR(100) NOT NULL,
        FirstName VARCHAR(50) NOT NULL,
        LastName VARCHAR(50) NOT NULL,
        AboutMe VARCHAR(500) NULL,
        Location VARCHAR(100) NULL,
        Height DECIMAL(5,2) NULL,
        Weight DECIMAL(5,2) NULL,
        Birthday DATE NULL,
        Email VARCHAR(254) NULL,
        Units VARCHAR(10) NOT NULL,
        ActivityTimePreference VARCHAR(10) NOT NULL,
        CONSTRAINT UQ_MEMBER_PROFILE_Username UNIQUE (Username),
        CONSTRAINT CK_MEMBER_PROFILE_Units
            CHECK (Units IN ('Metric', 'Imperial')),
        CONSTRAINT CK_MEMBER_PROFILE_ActivityTimePreference
            CHECK (ActivityTimePreference IN ('Speed', 'Pace'))
    );
END;
GO

/* Add Email to an existing CW2 table if it is not present. */
IF COL_LENGTH(N'CW2.MEMBER_PROFILE', N'Email') IS NULL
    ALTER TABLE CW2.MEMBER_PROFILE ADD Email VARCHAR(254) NULL;
GO

IF OBJECT_ID(N'CW2.ACTIVITY_TYPE', N'U') IS NULL
BEGIN
    CREATE TABLE CW2.ACTIVITY_TYPE
    (
        ActivityID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_ACTIVITY_TYPE PRIMARY KEY,
        ActivityName VARCHAR(100) NOT NULL
            CONSTRAINT UQ_ACTIVITY_TYPE_ActivityName UNIQUE
    );
END;
GO

IF OBJECT_ID(N'CW2.MEMBER_PREFERENCE', N'U') IS NULL
BEGIN
    CREATE TABLE CW2.MEMBER_PREFERENCE
    (
        MemberID INT NOT NULL,
        ActivityID INT NOT NULL,
        CONSTRAINT PK_MEMBER_PREFERENCE PRIMARY KEY (MemberID, ActivityID),
        CONSTRAINT FK_MEMBER_PREFERENCE_MEMBER
            FOREIGN KEY (MemberID) REFERENCES CW2.MEMBER_PROFILE(MemberID),
        CONSTRAINT FK_MEMBER_PREFERENCE_ACTIVITY
            FOREIGN KEY (ActivityID) REFERENCES CW2.ACTIVITY_TYPE(ActivityID)
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'UX_MEMBER_PROFILE_Email'
      AND object_id = OBJECT_ID(N'CW2.MEMBER_PROFILE')
)
BEGIN
    CREATE UNIQUE INDEX UX_MEMBER_PROFILE_Email
        ON CW2.MEMBER_PROFILE(Email)
        WHERE Email IS NOT NULL;
END;
GO

/* 3. Activity sample data */
INSERT INTO CW2.ACTIVITY_TYPE (ActivityName)
SELECT V.ActivityName
FROM (VALUES
    ('Hiking'), ('Walking'), ('Camping'), ('Backpacking'),
    ('Mountain Biking'), ('Road Biking'), ('Birding'), ('Fishing'),
    ('Running'), ('Rock Climbing'), ('Skiing'), ('Snowshoeing'),
    ('Cycling')
) AS V(ActivityName)
WHERE NOT EXISTS
(
    SELECT 1 FROM CW2.ACTIVITY_TYPE A
    WHERE A.ActivityName = V.ActivityName
);
GO

/* 4. Sample profiles.
   These are profile records only. Passwords remain with the University Authenticator. */
INSERT INTO CW2.MEMBER_PROFILE
    (Username, FirstName, LastName, AboutMe, Location, Units,
     ActivityTimePreference, Email)
SELECT V.Username, V.FirstName, V.LastName, V.AboutMe, V.Location,
       V.Units, V.ActivityTimePreference, V.Email
FROM (VALUES
    ('demo_user', 'Alex', 'Taylor', 'Enjoys exploring the outdoors.',
     'Plymouth', 'Metric', 'Pace', CAST(NULL AS VARCHAR(254))),
    ('grace_hopper', 'Grace', 'Hopper', 'Enjoys exploring walking trails.',
     'Plymouth', 'Metric', 'Pace', 'grace@plymouth.ac.uk'),
    ('tim_berners_lee', 'Tim', 'Berners-Lee', 'Interested in outdoor adventures.',
     'Sheffield', 'Metric', 'Speed', 'tim@plymouth.ac.uk'),
    ('ada_lovelace', 'Ada', 'Lovelace', 'Enjoys walking and exploring nature.',
     'Bristol', 'Imperial', 'Pace', 'ada@plymouth.ac.uk')
) AS V(Username, FirstName, LastName, AboutMe, Location, Units,
       ActivityTimePreference, Email)
WHERE NOT EXISTS
(
    SELECT 1 FROM CW2.MEMBER_PROFILE P
    WHERE P.Username = V.Username
       OR (V.Email IS NOT NULL AND P.Email = V.Email)
);
GO

/* 5. Sample preferences. Add only missing member/activity pairs. */
INSERT INTO CW2.MEMBER_PREFERENCE (MemberID, ActivityID)
SELECT P.MemberID, A.ActivityID
FROM (VALUES
    ('grace_hopper', 'Hiking'),
    ('grace_hopper', 'Camping'),
    ('tim_berners_lee', 'Walking'),
    ('tim_berners_lee', 'Mountain Biking'),
    ('ada_lovelace', 'Walking'),
    ('ada_lovelace', 'Birding'),
    ('demo_user', 'Hiking'),
    ('demo_user', 'Cycling')
) V(Username, ActivityName)
JOIN CW2.MEMBER_PROFILE P ON P.Username = V.Username
JOIN CW2.ACTIVITY_TYPE A ON A.ActivityName = V.ActivityName
WHERE NOT EXISTS
(
    SELECT 1 FROM CW2.MEMBER_PREFERENCE MP
    WHERE MP.MemberID = P.MemberID AND MP.ActivityID = A.ActivityID
);
GO

/* 6. Profile view. LEFT JOIN keeps profiles visible even with no preferences. */
CREATE OR ALTER VIEW CW2.vw_MemberProfile
AS
SELECT
    P.MemberID,
    P.Username,
    P.FirstName,
    P.LastName,
    P.AboutMe,
    P.Location,
    P.Height,
    P.Weight,
    P.Birthday,
    P.Email,
    P.Units,
    P.ActivityTimePreference,
    A.ActivityName
FROM CW2.MEMBER_PROFILE AS P
LEFT JOIN CW2.MEMBER_PREFERENCE AS MP ON MP.MemberID = P.MemberID
LEFT JOIN CW2.ACTIVITY_TYPE AS A ON A.ActivityID = MP.ActivityID;
GO

/* 7. CRUD stored procedures */
CREATE OR ALTER PROCEDURE CW2.usp_CreateMemberProfile
    @Username VARCHAR(100),
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @Units VARCHAR(10),
    @ActivityTimePreference VARCHAR(10),
    @AboutMe VARCHAR(500) = NULL,
    @Location VARCHAR(100) = NULL,
    @Height DECIMAL(5,2) = NULL,
    @Weight DECIMAL(5,2) = NULL,
    @Birthday DATE = NULL,
    @Email VARCHAR(254) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO CW2.MEMBER_PROFILE
        (Username, FirstName, LastName, AboutMe, Location, Height, Weight,
         Birthday, Email, Units, ActivityTimePreference)
    VALUES
        (@Username, @FirstName, @LastName, @AboutMe, @Location, @Height, @Weight,
         @Birthday, @Email, @Units, @ActivityTimePreference);

    SELECT * FROM CW2.MEMBER_PROFILE WHERE MemberID = SCOPE_IDENTITY();
END;
GO

CREATE OR ALTER PROCEDURE CW2.usp_ReadMemberProfile
    @Username VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM CW2.MEMBER_PROFILE WHERE Username = @Username;
END;
GO

CREATE OR ALTER PROCEDURE CW2.usp_UpdateMemberProfile
    @Username VARCHAR(100),
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @Units VARCHAR(10),
    @ActivityTimePreference VARCHAR(10),
    @AboutMe VARCHAR(500) = NULL,
    @Location VARCHAR(100) = NULL,
    @Height DECIMAL(5,2) = NULL,
    @Weight DECIMAL(5,2) = NULL,
    @Birthday DATE = NULL,
    @Email VARCHAR(254) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE CW2.MEMBER_PROFILE
    SET FirstName = @FirstName,
        LastName = @LastName,
        AboutMe = @AboutMe,
        Location = @Location,
        Height = @Height,
        Weight = @Weight,
        Birthday = @Birthday,
        Email = @Email,
        Units = @Units,
        ActivityTimePreference = @ActivityTimePreference
    WHERE Username = @Username;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO

CREATE OR ALTER PROCEDURE CW2.usp_DeleteMemberProfile
    @Username VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @MemberID INT;
        SELECT @MemberID = MemberID
        FROM CW2.MEMBER_PROFILE WITH (UPDLOCK, HOLDLOCK)
        WHERE Username = @Username;

        IF @MemberID IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 0 AS RowsAffected;
            RETURN;
        END;

        DELETE FROM CW2.MEMBER_PREFERENCE WHERE MemberID = @MemberID;
        DELETE FROM CW2.MEMBER_PROFILE WHERE MemberID = @MemberID;
        COMMIT TRANSACTION;
        SELECT 1 AS RowsAffected;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

/* 8. Profile creation audit log and trigger */
IF OBJECT_ID(N'CW2.MEMBER_PROFILE_LOG', N'U') IS NULL
BEGIN
    CREATE TABLE CW2.MEMBER_PROFILE_LOG
    (
        LogID INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_MEMBER_PROFILE_LOG PRIMARY KEY,
        MemberID INT NULL,
        Username VARCHAR(100) NOT NULL,
        FirstName VARCHAR(50) NOT NULL,
        LastName VARCHAR(50) NOT NULL,
        Location VARCHAR(100) NULL,
        DateAdded DATETIME2 NOT NULL
            CONSTRAINT DF_MEMBER_PROFILE_LOG_DateAdded DEFAULT SYSDATETIME()
    );
END;
GO

CREATE OR ALTER TRIGGER CW2.trg_LogNewMember
ON CW2.MEMBER_PROFILE
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO CW2.MEMBER_PROFILE_LOG
        (MemberID, Username, FirstName, LastName, Location, DateAdded)
    SELECT MemberID, Username, FirstName, LastName, Location, SYSDATETIME()
    FROM inserted;
END;
GO

/* 9. Verification queries */
SELECT MemberID, Username, FirstName, LastName, Email
FROM CW2.MEMBER_PROFILE
ORDER BY MemberID;
GO

SELECT * FROM CW2.ACTIVITY_TYPE ORDER BY ActivityName;
GO

SELECT Username, ActivityName
FROM CW2.vw_MemberProfile
ORDER BY Username, ActivityName;
GO

SELECT TOP (20) *
FROM CW2.MEMBER_PROFILE_LOG
ORDER BY DateAdded DESC;
GO