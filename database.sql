
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'CW2'
)
BEGIN
    EXEC('CREATE SCHEMA CW2');
END;
GO

CREATE TABLE CW2.MEMBER_PROFILE (
    MemberID INT IDENTITY(1,1) PRIMARY KEY,
    Username VARCHAR(100) NOT NULL UNIQUE,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    AboutMe VARCHAR(500) NULL,
    Location VARCHAR(100) NULL,
    Height DECIMAL(5,2) NULL,
    Weight DECIMAL(5,2) NULL,
    Birthday DATE NULL,
    Email VARCHAR(254) NULL,

    Units VARCHAR(10) NOT NULL
        CONSTRAINT CK_MEMBER_PROFILE_Units
        CHECK (Units IN ('Imperial', 'Metric')),

    ActivityTimePreference VARCHAR(10) NOT NULL
        CONSTRAINT CK_MEMBER_PROFILE_ActivityTimePreference
        CHECK (ActivityTimePreference IN ('Speed', 'Pace'))
);
GO

CREATE UNIQUE INDEX UX_MEMBER_PROFILE_Email
ON CW2.MEMBER_PROFILE (Email)
WHERE Email IS NOT NULL;
GO


CREATE TABLE CW2.ACTIVITY_TYPE (
    ActivityID INT IDENTITY(1,1) PRIMARY KEY,
    ActivityName VARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE CW2.MEMBER_PREFERENCE (
    MemberID INT NOT NULL,
    ActivityID INT NOT NULL,

    CONSTRAINT PK_MEMBER_PREFERENCE
        PRIMARY KEY (MemberID, ActivityID),

    CONSTRAINT FK_MEMBER_PREFERENCE_MEMBER
        FOREIGN KEY (MemberID)
        REFERENCES CW2.MEMBER_PROFILE(MemberID),

    CONSTRAINT FK_MEMBER_PREFERENCE_ACTIVITY
        FOREIGN KEY (ActivityID)
        REFERENCES CW2.ACTIVITY_TYPE(ActivityID)
);
GO

INSERT INTO CW2.ACTIVITY_TYPE (ActivityName)
VALUES
    ('Hiking'),
    ('Running'),
    ('Cycling'),
    ('Walking'),
    ('Mountain Biking');
GO

INSERT INTO CW2.MEMBER_PROFILE (
    Username,
    FirstName,
    LastName,
    AboutMe,
    Location,
    Height,
    Weight,
    Birthday,
    Email,
    Units,
    ActivityTimePreference
)
VALUES (
    'demo_user',
    'Alex',
    'Taylor',
    'Enjoys exploring the outdoors.',
    'Plymouth',
    175.00,
    70.00,
    '2000-05-15',
    NULL,
    'Metric',
    'Pace'
);
GO

INSERT INTO CW2.MEMBER_PREFERENCE (MemberID, ActivityID)
SELECT
    M.MemberID,
    A.ActivityID
FROM CW2.MEMBER_PROFILE M
CROSS JOIN CW2.ACTIVITY_TYPE A
WHERE M.Username = 'demo_user'
AND A.ActivityName IN ('Hiking', 'Cycling');
GO

SELECT *
FROM CW2.MEMBER_PROFILE;
GO

SELECT *
FROM CW2.ACTIVITY_TYPE;
GO

SELECT
    M.Username,
    A.ActivityName
FROM CW2.MEMBER_PREFERENCE MP
JOIN CW2.MEMBER_PROFILE M
    ON MP.MemberID = M.MemberID
JOIN CW2.ACTIVITY_TYPE A
    ON MP.ActivityID = A.ActivityID;
GO
