USE master;


GO
IF EXISTS (SELECT *
           FROM   sys.databases
           WHERE  name = 'YadnabDB')
    BEGIN
        ALTER DATABASE YadnabDB
            SET SINGLE_USER 
            WITH ROLLBACK IMMEDIATE;
        DROP DATABASE YadnabDB;
    END


GO
CREATE DATABASE YadnabDB;


GO
USE YadnabDB;


GO
-- =============================================
-- 1. Tables Creation
-- =============================================
-- EducationalLevels Table (previously Grades)
CREATE TABLE EducationalLevels (
    Id          INT            IDENTITY (1, 1) PRIMARY KEY,
    Name        NVARCHAR (100) NOT NULL,
    Description NVARCHAR (500),
    CreatedAt   DATETIME2      DEFAULT GETDATE()
);


GO
-- Users Table
CREATE TABLE Users (
    Id                     INT            IDENTITY (1, 1) PRIMARY KEY,
    PhoneNumber            NVARCHAR (20)  NOT NULL UNIQUE,
    FirstName              NVARCHAR (50) ,
    LastName               NVARCHAR (50) ,
    Email                  NVARCHAR (100),
    EducationalLevelId     INT           , -- Foreign Key to EducationalLevels
    RefreshToken           NVARCHAR (500),
    RefreshTokenExpiryTime DATETIME2     ,
    ProfilePicture         NVARCHAR (MAX),
    CreatedAt              DATETIME2      DEFAULT GETDATE(),
    CONSTRAINT FK_Users_EducationalLevels FOREIGN KEY (EducationalLevelId) REFERENCES EducationalLevels (Id)
);


GO
-- =============================================
-- Content Management Roles
-- =============================================
IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.Roles (
            Id   INT            IDENTITY (1, 1) NOT NULL,
            Name NVARCHAR (100) NOT NULL,
            CONSTRAINT PK_Roles PRIMARY KEY (Id),
            CONSTRAINT UQ_Roles_Name UNIQUE (Name)
        );
    END


GO
IF OBJECT_ID(N'dbo.UserRoles', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.UserRoles (
            UserId INT NOT NULL,
            RoleId INT NOT NULL,
            CONSTRAINT PK_UserRoles PRIMARY KEY (UserId, RoleId),
            CONSTRAINT FK_UserRoles_Users FOREIGN KEY (UserId) REFERENCES dbo.Users (Id),
            CONSTRAINT FK_UserRoles_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles (Id)
        );
    END


GO
-- Create the special role if it does not exist.
IF NOT EXISTS (SELECT 1
               FROM   dbo.Roles
               WHERE  Name = N'ContentManager')
    BEGIN
        INSERT  INTO dbo.Roles (
            Name
        )
        VALUES                 (N'ContentManager');
    END


GO
-- =============================================
-- Get special roles assigned to a user
-- =============================================
CREATE OR ALTER PROCEDURE dbo.sp_GetUserRoles
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT   r.Name AS RoleName
    FROM     dbo.UserRoles AS ur
             INNER JOIN
             dbo.Roles AS r
             ON r.Id = ur.RoleId
    WHERE    ur.UserId = @UserId
    ORDER BY r.Name;
END


GO
-- Settings Table
CREATE TABLE Settings (
    Id        INT            IDENTITY (1, 1) PRIMARY KEY,
    UserId    INT           ,
    [Key]     NVARCHAR (100) NOT NULL,
    Value     NVARCHAR (MAX),
    CreatedAt DATETIME2      DEFAULT GETDATE()
);


GO
-- Packages Table (previously Products)
CREATE TABLE Packages (
    Id          INT             IDENTITY (1, 1) PRIMARY KEY,
    Title       NVARCHAR (200)  NOT NULL,
    Description NVARCHAR (MAX) ,
    Category    NVARCHAR (100) , -- e.g. "Grade6", "MathPhysics"
    ImageUrl    NVARCHAR (MAX) ,
    Price       DECIMAL (18, 2) DEFAULT 0 NOT NULL,
    CreatedAt   DATETIME2       DEFAULT GETDATE()
);


GO
-- DifficultyLevels Table
CREATE TABLE DifficultyLevels (
    Id        INT           IDENTITY (1, 1) PRIMARY KEY,
    Name      NVARCHAR (50) NOT NULL, -- e.g. "آسان"
    NameEn    NVARCHAR (50) NOT NULL, -- e.g. "Easy"
    CreatedAt DATETIME2     DEFAULT GETDATE()
);


GO
-- ReviewStatuses Table
CREATE TABLE ReviewStatuses (
    Id          TINYINT        NOT NULL,
    Title       NVARCHAR (50)  NOT NULL,
    TitleEn     VARCHAR (50)   NOT NULL,
    Description NVARCHAR (200) NOT NULL,
    CONSTRAINT PK_ReviewStatuses PRIMARY KEY (Id),
    CONSTRAINT UQ_ReviewStatuses_Title UNIQUE (Title),
    CONSTRAINT UQ_ReviewStatuses_TitleEn UNIQUE (TitleEn)
);


GO
-- Initial Review Statuses
INSERT  INTO ReviewStatuses (
    Id,
    Title,
    TitleEn,
    Description
)
VALUES                      (1, N'بررسی نشده', 'Pending', N'محتوا هنوز بررسی نشده است.'),
                            (2, N'تأیید شده', 'Approved', N'محتوا بررسی شده و مورد تأیید است.'),
                            (3, N'دارای ایراد', 'Rejected', N'محتوا بررسی شده و دارای ایراد است.');


GO
-- EntityTypes Table (Lookup for ContentImages)
CREATE TABLE EntityTypes (
    Id       INT           IDENTITY (1, 1) PRIMARY KEY,
    TypeName NVARCHAR (50) NOT NULL UNIQUE -- 'Question', 'DetailedAnswer', 'EducationContent'
);


GO
-- Seed EntityTypes (Lookup)
SET IDENTITY_INSERT EntityTypes ON;

INSERT  INTO EntityTypes (
    Id,
    TypeName
)
VALUES                   (1, 'Question'),
                         (2, 'DetailedAnswer'),
                         (3, 'EducationContent');

SET IDENTITY_INSERT EntityTypes OFF;


GO
-- ImageTypes Table (Lookup for ContentImages ImageType)
CREATE TABLE ImageTypes (
    Id       INT           IDENTITY (1, 1) PRIMARY KEY,
    TypeName NVARCHAR (50) NOT NULL UNIQUE
);


GO
-- Seed ImageTypes (Lookup)
SET IDENTITY_INSERT ImageTypes ON;

INSERT  INTO ImageTypes (
    Id,
    TypeName
)
VALUES                  (1, 'FullPage'),
                        (2, 'Figure'),
                        (3, 'Chart'),
                        (4, 'Table'),
                        (5, 'Formula'),
                        (6, 'Other');

SET IDENTITY_INSERT ImageTypes OFF;


GO
-- Courses Table
CREATE TABLE Courses (
    Id          INT            IDENTITY (1, 1) PRIMARY KEY,
    Title       NVARCHAR (200) NOT NULL,
    Description NVARCHAR (MAX),
    ImageUrl    NVARCHAR (MAX),
    CreatedAt   DATETIME2      DEFAULT GETDATE()
);


GO
-- PackageCourses Table (Mapping between Packages and Courses)
CREATE TABLE PackageCourses (
    Id        INT IDENTITY (1, 1) PRIMARY KEY,
    PackageId INT NOT NULL,
    CourseId  INT NOT NULL,
    SortOrder INT DEFAULT 0,
    CONSTRAINT FK_PackageCourses_Packages FOREIGN KEY (PackageId) REFERENCES Packages (Id) ON DELETE CASCADE,
    CONSTRAINT FK_PackageCourses_Courses FOREIGN KEY (CourseId) REFERENCES Courses (Id) ON DELETE CASCADE
);


GO
-- Topics Table (Pure deduplicated concepts)
CREATE TABLE Topics (
    Id        INT            IDENTITY (1, 1) PRIMARY KEY,
    Title     NVARCHAR (200) NOT NULL,
    ImageUrl  NVARCHAR (MAX),
    CreatedAt DATETIME2      DEFAULT GETDATE()
);


GO
-- CourseTopics Table (Tree hierarchy of concepts within a Course)
CREATE TABLE CourseTopics (
    Id                  INT IDENTITY (1, 1) PRIMARY KEY,
    CourseId            INT NOT NULL,
    TopicId             INT NOT NULL,
    ParentCourseTopicId INT NULL, -- Self-reference for unlimited hierarchy depth
    SortOrder           INT DEFAULT 0,
    CONSTRAINT FK_CourseTopics_Courses FOREIGN KEY (CourseId) REFERENCES Courses (Id) ON DELETE CASCADE,
    CONSTRAINT FK_CourseTopics_Topics FOREIGN KEY (TopicId) REFERENCES Topics (Id) ON DELETE CASCADE,
    CONSTRAINT FK_CourseTopics_Parent FOREIGN KEY (ParentCourseTopicId) REFERENCES CourseTopics (Id)
);


GO
-- Questions Table
CREATE TABLE Questions (
    Id                INT             IDENTITY (1, 1) PRIMARY KEY,
    TopicId           INT             NOT NULL,
    QuestionText      NVARCHAR (MAX)  NOT NULL,
    Option1           NVARCHAR (MAX)  NOT NULL,
    Option2           NVARCHAR (MAX)  NOT NULL,
    Option3           NVARCHAR (MAX)  NOT NULL,
    Option4           NVARCHAR (MAX)  NOT NULL,
    CorrectOption     INT             NOT NULL,
    QuestionDesigner  NVARCHAR (100) ,
    QuestionYear      INT            ,
    DifficultyLevelId INT             NOT NULL,
    SourceCode        NVARCHAR (150)  NULL, -- Helper key for data import/convert pipeline (e.g. Fizik2_ZipLine_SibeTorsh_Q001)
    ReviewStatusId    TINYINT         CONSTRAINT DF_Questions_ReviewStatusId DEFAULT (1) NOT NULL,
    ReviewNote        NVARCHAR (1000) NULL,
    ContentCode       AS              (CONVERT (VARCHAR (20), 'Q-' + CASE WHEN Id < 1000000 THEN RIGHT('000000' + CONVERT (VARCHAR (10), Id), 6) ELSE CONVERT (VARCHAR (10), Id) END)) PERSISTED,
    CreatedAt         DATETIME2       DEFAULT GETDATE(),
    CONSTRAINT FK_Questions_ReviewStatuses FOREIGN KEY (ReviewStatusId) REFERENCES ReviewStatuses (Id),
    CONSTRAINT FK_Questions_Topics FOREIGN KEY (TopicId) REFERENCES Topics (Id) ON DELETE CASCADE,
    CONSTRAINT FK_Questions_DifficultyLevels FOREIGN KEY (DifficultyLevelId) REFERENCES DifficultyLevels (Id)
);

CREATE INDEX IX_Questions_SourceCode
    ON Questions(SourceCode);


GO
CREATE UNIQUE INDEX UX_Questions_ContentCode
    ON Questions(ContentCode);


GO
-- DetailedAnswers Table (One-to-Many with Questions: supports multiple solutions per question)
CREATE TABLE DetailedAnswers (
    Id             INT             IDENTITY (1, 1) PRIMARY KEY,
    QuestionId     INT             NOT NULL, -- Removed UNIQUE to allow multiple solutions per question
    AnswerText     NVARCHAR (MAX) ,
    AnswerAuthor   NVARCHAR (100) ,
    AnswerYear     INT            ,
    SourceCode     NVARCHAR (150)  NULL, -- Helper key for data import/convert pipeline (e.g. Fizik2_ZipLine_SibeTorsh_A001_01)
    ReviewStatusId TINYINT         CONSTRAINT DF_DetailedAnswers_ReviewStatusId DEFAULT (1) NOT NULL,
    ReviewNote     NVARCHAR (1000) NULL,
    ContentCode    AS              (CONVERT (VARCHAR (20), 'A-' + CASE WHEN Id < 1000000 THEN RIGHT('000000' + CONVERT (VARCHAR (10), Id), 6) ELSE CONVERT (VARCHAR (10), Id) END)) PERSISTED,
    CreatedAt      DATETIME2       DEFAULT GETDATE(),
    CONSTRAINT FK_DetailedAnswers_ReviewStatuses FOREIGN KEY (ReviewStatusId) REFERENCES ReviewStatuses (Id),
    CONSTRAINT FK_DetailedAnswers_Questions FOREIGN KEY (QuestionId) REFERENCES Questions (Id) ON DELETE CASCADE
);

CREATE INDEX IX_DetailedAnswers_SourceCode
    ON DetailedAnswers(SourceCode);


GO
CREATE UNIQUE INDEX UX_DetailedAnswers_ContentCode
    ON DetailedAnswers(ContentCode);


GO
-- EducationContents Table
CREATE TABLE EducationContents (
    Id             INT             IDENTITY (1, 1) PRIMARY KEY,
    TopicId        INT             NOT NULL,
    Title          NVARCHAR (200)  NOT NULL,
    ContentText    NVARCHAR (MAX) ,
    MediaUrl       NVARCHAR (MAX) ,
    MediaType      NVARCHAR (50)  , -- 'Text', 'Image', 'Video'
    TeacherName    NVARCHAR (100) ,
    ReviewStatusId TINYINT         CONSTRAINT DF_EducationContents_ReviewStatusId DEFAULT (1) NOT NULL,
    ReviewNote     NVARCHAR (1000) NULL,
    ContentCode    AS              (CONVERT (VARCHAR (20), 'C-' + CASE WHEN Id < 1000000 THEN RIGHT('000000' + CONVERT (VARCHAR (10), Id), 6) ELSE CONVERT (VARCHAR (10), Id) END)) PERSISTED,
    CreatedAt      DATETIME2       DEFAULT GETDATE(),
    CONSTRAINT FK_EducationContents_ReviewStatuses FOREIGN KEY (ReviewStatusId) REFERENCES ReviewStatuses (Id),
    CONSTRAINT FK_EducationContents_Topics FOREIGN KEY (TopicId) REFERENCES Topics (Id) ON DELETE CASCADE
);

CREATE UNIQUE INDEX UX_EducationContents_ContentCode
    ON EducationContents(ContentCode);


GO
-- ContentImages Table (Polymorphic Images for Questions, DetailedAnswers, EducationContents)
CREATE TABLE ContentImages (
    Id           INT            IDENTITY (1, 1) PRIMARY KEY,
    ImageUrl     NVARCHAR (500) NOT NULL,
    DisplayOrder INT            DEFAULT 0,
    AltText      NVARCHAR (200),
    EntityTypeId INT            NOT NULL,
    EntityId     INT            NOT NULL,
    ImageTypeId  INT            DEFAULT 6 NOT NULL,
    CreatedAt    DATETIME2      DEFAULT GETDATE(),
    CONSTRAINT FK_ContentImages_EntityTypes FOREIGN KEY (EntityTypeId) REFERENCES EntityTypes (Id),
    CONSTRAINT FK_ContentImages_ImageTypes FOREIGN KEY (ImageTypeId) REFERENCES ImageTypes (Id)
);

CREATE INDEX IX_ContentImages_Entity
    ON ContentImages(EntityTypeId, EntityId);

CREATE UNIQUE INDEX IX_ContentImages_FullPage
    ON ContentImages(EntityTypeId, EntityId, ImageTypeId) WHERE ImageTypeId = 1;


GO
-- ContentBlocks Table (Ordered mixed content blocks)
CREATE TABLE ContentBlocks (
    Id             INT            IDENTITY (1, 1) PRIMARY KEY,
    EntityTypeId   INT            NOT NULL,
    EntityId       INT            NOT NULL,
    BlockType      NVARCHAR (20)  NOT NULL,
    DisplayOrder   INT            NOT NULL,
    TextContent    NVARCHAR (MAX) NULL,
    ContentImageId INT            NULL,
    MediaUrl       NVARCHAR (MAX) NULL,
    CreatedAt      DATETIME2      DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_ContentBlocks_EntityTypes FOREIGN KEY (EntityTypeId) REFERENCES EntityTypes (Id),
    CONSTRAINT FK_ContentBlocks_ContentImages FOREIGN KEY (ContentImageId) REFERENCES ContentImages (Id),
    CONSTRAINT CK_ContentBlocks_BlockType CHECK (BlockType IN ('text', 'image', 'latex', 'video')),
    CONSTRAINT CK_ContentBlocks_Content CHECK ((BlockType IN ('text', 'latex')
                                                AND TextContent IS NOT NULL
                                                AND ContentImageId IS NULL
                                                AND MediaUrl IS NULL)
                                               OR (BlockType = 'image'
                                                   AND TextContent IS NULL
                                                   AND ContentImageId IS NOT NULL
                                                   AND MediaUrl IS NULL)
                                               OR (BlockType = 'video'
                                                   AND TextContent IS NULL
                                                   AND ContentImageId IS NULL
                                                   AND MediaUrl IS NOT NULL))
);


GO
CREATE INDEX IX_ContentBlocks_EntityOrder
    ON ContentBlocks(EntityTypeId, EntityId, DisplayOrder);


GO
-- UserLikes Table
CREATE TABLE UserLikes (
    Id         BIGINT    IDENTITY (1, 1) PRIMARY KEY,
    UserId     INT       NOT NULL,
    TargetId   INT       NOT NULL,
    TargetType TINYINT   NOT NULL, -- 1=Question, 2=Answer, 3=EducationContent, 4=Comment
    CreatedAt  DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT FK_UserLikes_Users FOREIGN KEY (UserId) REFERENCES Users (Id) ON DELETE CASCADE
);


GO
CREATE UNIQUE INDEX IX_UserLikes_Unique
    ON UserLikes(UserId, TargetId, TargetType);

CREATE INDEX IX_UserLikes_Target
    ON UserLikes(TargetId, TargetType);


GO
-- Comments Table
CREATE TABLE Comments (
    Id              BIGINT          IDENTITY (1, 1) PRIMARY KEY,
    UserId          INT             NOT NULL,
    TargetId        INT             NOT NULL,
    TargetType      TINYINT         NOT NULL, -- 1=Question, 2=Answer, 3=EducationContent
    ParentCommentId BIGINT         ,
    Content         NVARCHAR (1000) NOT NULL,
    LikeCount       INT             DEFAULT 0,
    IsDeleted       BIT             DEFAULT 0,
    CreatedAt       DATETIME2       DEFAULT GETDATE(),
    CONSTRAINT FK_Comments_Users FOREIGN KEY (UserId) REFERENCES Users (Id) ON DELETE CASCADE,
    CONSTRAINT FK_Comments_Parent FOREIGN KEY (ParentCommentId) REFERENCES Comments (Id)
);


GO
CREATE INDEX IX_Comments_Target
    ON Comments(TargetId, TargetType);


GO
-- =============================================
-- 2. Stored Procedures
-- =============================================
CREATE OR ALTER PROCEDURE sp_GetUserByPhoneNumber
    @PhoneNumber NVARCHAR (20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM   Users
    WHERE  PhoneNumber = @PhoneNumber;
END


GO
CREATE OR ALTER PROCEDURE sp_CreateUser
    @PhoneNumber NVARCHAR (20)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT  INTO Users (
        PhoneNumber,
        CreatedAt
    )
    VALUES             (@PhoneNumber, GETDATE());
    SELECT *
    FROM   Users
    WHERE  Id = SCOPE_IDENTITY();
END


GO
CREATE OR ALTER PROCEDURE sp_UpdateUser
    @Id INT,
    @FirstName NVARCHAR (50),
    @LastName NVARCHAR (50),
    @EducationalLevelId INT,
    @RefreshToken NVARCHAR (500),
    @RefreshTokenExpiryTime DATETIME2
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Users
    SET    FirstName              = @FirstName,
           LastName               = @LastName,
           EducationalLevelId     = @EducationalLevelId,
           RefreshToken           = @RefreshToken,
           RefreshTokenExpiryTime = @RefreshTokenExpiryTime
    WHERE  Id = @Id;
END


GO
CREATE OR ALTER PROCEDURE sp_GetUserByRefreshToken
    @RefreshToken NVARCHAR (500)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM   Users
    WHERE  RefreshToken = @RefreshToken;
END


GO
CREATE OR ALTER PROCEDURE sp_UpdateProfilePicture
    @UserId INT,
    @ProfilePicture NVARCHAR (MAX)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Users
    SET    ProfilePicture = @ProfilePicture
    WHERE  Id = @UserId;
    SELECT *
    FROM   Users
    WHERE  Id = @UserId;
END


GO
CREATE OR ALTER PROCEDURE sp_GetAllPackages
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM   Packages;
END


GO
CREATE OR ALTER PROCEDURE sp_GetPackagesByCategory
    @Category NVARCHAR (100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM   Packages
    WHERE  Category = @Category;
END


GO
CREATE OR ALTER PROCEDURE sp_GetSettingByKey
    @UserId INT,
    @Key NVARCHAR (100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM   Settings
    WHERE  UserId = @UserId
           AND [Key] = @Key;
END


GO
CREATE OR ALTER PROCEDURE sp_UpdateSetting
    @UserId INT,
    @Key NVARCHAR (100),
    @Value NVARCHAR (MAX)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM   Settings
               WHERE  UserId = @UserId
                      AND [Key] = @Key)
        BEGIN
            UPDATE Settings
            SET    Value = @Value
            WHERE  UserId = @UserId
                   AND [Key] = @Key;
        END
    ELSE
        BEGIN
            INSERT  INTO Settings (
                UserId,
                [Key],
                Value
            )
            VALUES                (@UserId, @Key, @Value);
        END
    SELECT *
    FROM   Settings
    WHERE  UserId = @UserId
           AND [Key] = @Key;
END


GO
CREATE OR ALTER PROCEDURE sp_GetTopicsByPackage
    @PackageId INT
AS
BEGIN
    SET NOCOUNT ON;
    CREATE TABLE #TempTree (
        Id        INT           ,
        ParentId  INT            NULL,
        Title     NVARCHAR (200),
        ImageUrl  NVARCHAR (MAX),
        SortOrder INT           
    );
    -- 1. Courses mapped to this Package (Level 1 Root Nodes: Id = 100000 + Course.Id, ParentId = NULL)
    INSERT INTO #TempTree (
        Id,
        ParentId,
        Title,
        ImageUrl,
        SortOrder
    )
    SELECT 100000 + c.Id AS Id,
           CAST (NULL AS INT) AS ParentId,
           c.Title,
           c.ImageUrl,
           pc.SortOrder AS SortOrder
    FROM   Courses AS c
           INNER JOIN
           PackageCourses AS pc
           ON c.Id = pc.CourseId
    WHERE  pc.PackageId = @PackageId;
    -- 2. Non-Leaf CourseTopics (Intermediate Parent Nodes: Id = 200000 + CourseTopic.Id)
    INSERT INTO #TempTree (
        Id,
        ParentId,
        Title,
        ImageUrl,
        SortOrder
    )
    SELECT 200000 + ct.Id AS Id,
           CASE WHEN ct.ParentCourseTopicId IS NULL THEN 100000 + ct.CourseId ELSE 200000 + ct.ParentCourseTopicId END AS ParentId,
           t.Title,
           t.ImageUrl,
           ct.SortOrder
    FROM   CourseTopics AS ct
           INNER JOIN
           Topics AS t
           ON ct.TopicId = t.Id
           INNER JOIN
           PackageCourses AS pc
           ON ct.CourseId = pc.CourseId
    WHERE  pc.PackageId = @PackageId
           AND EXISTS (SELECT 1
                       FROM   CourseTopics AS child
                       WHERE  child.ParentCourseTopicId = ct.Id);
    -- 3. Leaf CourseTopics (Leaf Nodes: Id = Real Topic.Id required by Flutter/Questions)
    INSERT INTO #TempTree (
        Id,
        ParentId,
        Title,
        ImageUrl,
        SortOrder
    )
    SELECT t.Id AS Id,
           CASE WHEN ct.ParentCourseTopicId IS NULL THEN 100000 + ct.CourseId ELSE 200000 + ct.ParentCourseTopicId END AS ParentId,
           t.Title,
           t.ImageUrl,
           ct.SortOrder
    FROM   CourseTopics AS ct
           INNER JOIN
           Topics AS t
           ON ct.TopicId = t.Id
           INNER JOIN
           PackageCourses AS pc
           ON ct.CourseId = pc.CourseId
    WHERE  pc.PackageId = @PackageId
           AND NOT EXISTS (SELECT 1
                           FROM   CourseTopics AS child
                           WHERE  child.ParentCourseTopicId = ct.Id);
    -- Return distinct ordered virtual tree
    SELECT   Id,
             ParentId,
             Title,
             ImageUrl
    FROM     #TempTree
    GROUP BY Id, ParentId, Title, ImageUrl, SortOrder
    ORDER BY ParentId, SortOrder;
    DROP TABLE #TempTree;
END


GO
CREATE OR ALTER PROCEDURE sp_GetQuestionsByTopicId
    @TopicId INT,
    @CurrentUserId INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    /* =========================================
       Result Set 1: Questions (unique rows)
       ========================================= */
    SELECT q.Id,
           q.TopicId,
           q.QuestionText,
           q.Option1,
           q.Option2,
           q.Option3,
           q.Option4,
           q.CorrectOption,
           q.QuestionDesigner,
           q.QuestionYear,
           q.DifficultyLevelId,
           dl.Name AS DifficultyLevelName,
           dl.NameEn AS DifficultyLevelNameEn,
           CAST (CASE WHEN EXISTS (SELECT 1
                                   FROM   UserLikes AS ul
                                   WHERE  ul.TargetId = q.Id
                                          AND ul.TargetType = 1
                                          AND ul.UserId = @CurrentUserId) THEN 1 ELSE 0 END AS BIT) AS IsLiked
    INTO   #TempQuestions
    FROM   Questions AS q
           LEFT OUTER JOIN
           DifficultyLevels AS dl
           ON q.DifficultyLevelId = dl.Id
    WHERE  q.TopicId = @TopicId;
    SELECT   *
    FROM     #TempQuestions
    ORDER BY Id;
    /* =========================================
       Result Set 2: All Detailed Answers
       ========================================= */
    SELECT da.Id,
           da.QuestionId,
           da.AnswerText,
           da.AnswerAuthor,
           da.AnswerYear,
           CAST (CASE WHEN EXISTS (SELECT 1
                                   FROM   UserLikes AS ul
                                   WHERE  ul.TargetId = da.Id
                                          AND ul.TargetType = 2
                                          AND ul.UserId = @CurrentUserId) THEN 1 ELSE 0 END AS BIT) AS IsLiked
    INTO   #TempAnswers
    FROM   DetailedAnswers AS da
           INNER JOIN
           #TempQuestions AS tq
           ON tq.Id = da.QuestionId;
    SELECT   *
    FROM     #TempAnswers
    ORDER BY QuestionId, Id;
    /* =========================================
       Result Set 3: Images
       EntityTypeId = 1: Question
       EntityTypeId = 2: DetailedAnswer
       ========================================= */
    SELECT   ci.*
    FROM     ContentImages AS ci
    WHERE    (ci.EntityTypeId = 1
              AND EXISTS (SELECT 1
                          FROM   #TempQuestions AS tq
                          WHERE  tq.Id = ci.EntityId))
             OR (ci.EntityTypeId = 2
                 AND EXISTS (SELECT 1
                             FROM   #TempAnswers AS ta
                             WHERE  ta.Id = ci.EntityId))
    ORDER BY ci.EntityTypeId, ci.EntityId, ci.DisplayOrder;
    /* =========================================
       Result Set 4: Content Blocks
       EntityTypeId = 1: Question
       EntityTypeId = 2: DetailedAnswer
       ========================================= */
    SELECT   cb.*
    FROM     ContentBlocks AS cb
    WHERE    (cb.EntityTypeId = 1
              AND EXISTS (SELECT 1
                          FROM   #TempQuestions AS tq
                          WHERE  tq.Id = cb.EntityId))
             OR (cb.EntityTypeId = 2
                 AND EXISTS (SELECT 1
                             FROM   #TempAnswers AS ta
                             WHERE  ta.Id = cb.EntityId))
    ORDER BY cb.EntityTypeId, cb.EntityId, cb.DisplayOrder;
    DROP TABLE #TempAnswers;
    DROP TABLE #TempQuestions;
END


GO
CREATE OR ALTER PROCEDURE sp_GetQuestionById
    @QuestionId INT,
    @CurrentUserId INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    /* =========================================
       Result Set 1: Question
       ========================================= */
    SELECT q.Id,
           q.TopicId,
           q.QuestionText,
           q.Option1,
           q.Option2,
           q.Option3,
           q.Option4,
           q.CorrectOption,
           q.QuestionDesigner,
           q.QuestionYear,
           q.DifficultyLevelId,
           dl.Name AS DifficultyLevelName,
           dl.NameEn AS DifficultyLevelNameEn,
           CAST (CASE WHEN EXISTS (SELECT 1
                                   FROM   UserLikes AS ul
                                   WHERE  ul.TargetId = q.Id
                                          AND ul.TargetType = 1
                                          AND ul.UserId = @CurrentUserId) THEN 1 ELSE 0 END AS BIT) AS IsLiked
    INTO   #TempQuestionById
    FROM   Questions AS q
           LEFT OUTER JOIN
           DifficultyLevels AS dl
           ON q.DifficultyLevelId = dl.Id
    WHERE  q.Id = @QuestionId;
    SELECT *
    FROM   #TempQuestionById;
    /* =========================================
       Result Set 2: All Detailed Answers
       ========================================= */
    SELECT da.Id,
           da.QuestionId,
           da.AnswerText,
           da.AnswerAuthor,
           da.AnswerYear,
           CAST (CASE WHEN EXISTS (SELECT 1
                                   FROM   UserLikes AS ul
                                   WHERE  ul.TargetId = da.Id
                                          AND ul.TargetType = 2
                                          AND ul.UserId = @CurrentUserId) THEN 1 ELSE 0 END AS BIT) AS IsLiked
    INTO   #TempAnswersById
    FROM   DetailedAnswers AS da
           INNER JOIN
           #TempQuestionById AS tq
           ON tq.Id = da.QuestionId;
    SELECT   *
    FROM     #TempAnswersById
    ORDER BY QuestionId, Id;
    /* =========================================
       Result Set 3: Images
       ========================================= */
    SELECT   ci.*
    FROM     ContentImages AS ci
    WHERE    (ci.EntityTypeId = 1
              AND EXISTS (SELECT 1
                          FROM   #TempQuestionById AS tq
                          WHERE  tq.Id = ci.EntityId))
             OR (ci.EntityTypeId = 2
                 AND EXISTS (SELECT 1
                             FROM   #TempAnswersById AS ta
                             WHERE  ta.Id = ci.EntityId))
    ORDER BY ci.EntityTypeId, ci.EntityId, ci.DisplayOrder;
    /* =========================================
       Result Set 4: Content Blocks
       ========================================= */
    SELECT   cb.*
    FROM     ContentBlocks AS cb
    WHERE    (cb.EntityTypeId = 1
              AND EXISTS (SELECT 1
                          FROM   #TempQuestionById AS tq
                          WHERE  tq.Id = cb.EntityId))
             OR (cb.EntityTypeId = 2
                 AND EXISTS (SELECT 1
                             FROM   #TempAnswersById AS ta
                             WHERE  ta.Id = cb.EntityId))
    ORDER BY cb.EntityTypeId, cb.EntityId, cb.DisplayOrder;
    DROP TABLE #TempAnswersById;
    DROP TABLE #TempQuestionById;
END


GO
CREATE OR ALTER PROCEDURE sp_GetEducationContentsByTopicId
    @TopicId INT,
    @CurrentUserId INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- 1. Get Education Contents
    SELECT ec.*,
           CAST (CASE WHEN ul.Id IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS IsLiked
    INTO   #TempContents
    FROM   EducationContents AS ec
           LEFT OUTER JOIN
           UserLikes AS ul
           ON ec.Id = ul.TargetId
              AND ul.TargetType = 3
              AND ul.UserId = @CurrentUserId
    WHERE  ec.TopicId = @TopicId;
    SELECT *
    FROM   #TempContents;
    -- 2. Get Images (EntityTypeId = 3)
    SELECT   ci.*
    FROM     ContentImages AS ci
             INNER JOIN
             #TempContents AS tc
             ON ci.EntityId = tc.Id
    WHERE    ci.EntityTypeId = 3
    ORDER BY ci.EntityId, ci.DisplayOrder;
    -- 3. Get ordered ContentBlocks
    SELECT   cb.*
    FROM     ContentBlocks AS cb
             INNER JOIN
             #TempContents AS tc
             ON cb.EntityTypeId = 3
                AND cb.EntityId = tc.Id
    ORDER BY cb.EntityId, cb.DisplayOrder;
    DROP TABLE #TempContents;
END


GO
CREATE OR ALTER PROCEDURE sp_GetEducationContentById
    @Id INT,
    @CurrentUserId INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- 1. Get Education Content
    SELECT ec.*,
           CAST (CASE WHEN ul.Id IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS IsLiked
    INTO   #TempContent
    FROM   EducationContents AS ec
           LEFT OUTER JOIN
           UserLikes AS ul
           ON ec.Id = ul.TargetId
              AND ul.TargetType = 3
              AND ul.UserId = @CurrentUserId
    WHERE  ec.Id = @Id;
    SELECT *
    FROM   #TempContent;
    -- 2. Get Images (EntityTypeId = 3)
    SELECT   ci.*
    FROM     ContentImages AS ci
             INNER JOIN
             #TempContent AS tc
             ON ci.EntityId = tc.Id
    WHERE    ci.EntityTypeId = 3
    ORDER BY ci.DisplayOrder;
    -- 3. Get ordered ContentBlocks
    SELECT   cb.*
    FROM     ContentBlocks AS cb
             INNER JOIN
             #TempContent AS tc
             ON cb.EntityTypeId = 3
                AND cb.EntityId = tc.Id
    ORDER BY cb.EntityId, cb.DisplayOrder;
    DROP TABLE #TempContent;
END


GO
CREATE OR ALTER PROCEDURE sp_GetContentImages
    @EntityTypeId INT,
    @EntityId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT   ci.Id,
             ci.ImageUrl,
             ci.DisplayOrder,
             ci.AltText,
             ci.EntityTypeId,
             ci.EntityId,
             ci.ImageTypeId
    FROM     ContentImages AS ci
    WHERE    ci.EntityTypeId = @EntityTypeId
             AND ci.EntityId = @EntityId
    ORDER BY ci.DisplayOrder;
END


GO
CREATE OR ALTER PROCEDURE sp_SearchEntities
    @EntityTypeId INT,
    @SearchText NVARCHAR (100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- 1 = Question
    IF @EntityTypeId = 1
        BEGIN
            SELECT   TOP 50 Id,
                            LEFT(QuestionText, 100) AS Title,
                            (SELECT TOP 1 ImageUrl
                             FROM   ContentImages
                             WHERE  EntityTypeId = 1
                                    AND EntityId = Questions.Id) AS ExistingImageUrl
            FROM     Questions
            WHERE    (@SearchText IS NULL
                      OR QuestionText LIKE N'%' + @SearchText + N'%')
            ORDER BY Id DESC;
        END
    ELSE
        -- 2 = DetailedAnswer
        IF @EntityTypeId = 2
            BEGIN
                SELECT   TOP 50 da.Id,
                                N'پاسخ سوال: ' + LEFT(q.QuestionText, 50) + '...' AS Title,
                                (SELECT TOP 1 ImageUrl
                                 FROM   ContentImages
                                 WHERE  EntityTypeId = 2
                                        AND EntityId = da.Id) AS ExistingImageUrl
                FROM     DetailedAnswers AS da
                         INNER JOIN
                         Questions AS q
                         ON da.QuestionId = q.Id
                WHERE    (@SearchText IS NULL
                          OR q.QuestionText LIKE N'%' + @SearchText + N'%')
                ORDER BY da.Id DESC;
            END
        ELSE
            -- 3 = EducationContent
            IF @EntityTypeId = 3
                BEGIN
                    SELECT   TOP 50 Id,
                                    Title,
                                    (SELECT TOP 1 ImageUrl
                                     FROM   ContentImages
                                     WHERE  EntityTypeId = 3
                                            AND EntityId = EducationContents.Id) AS ExistingImageUrl
                    FROM     EducationContents
                    WHERE    (@SearchText IS NULL
                              OR Title LIKE N'%' + @SearchText + N'%')
                    ORDER BY Id DESC;
                END
END


GO
CREATE OR ALTER PROCEDURE sp_AddContentImage
    @EntityTypeId INT,
    @EntityId INT,
    @ImageUrl NVARCHAR (500),
    @AltText NVARCHAR (200)=NULL,
    @DisplayOrder INT=0,
    @ImageTypeId INT=6
AS
BEGIN
    SET NOCOUNT ON;
    INSERT  INTO ContentImages (
        EntityTypeId,
        EntityId,
        ImageUrl,
        AltText,
        DisplayOrder,
        ImageTypeId
    )
    VALUES                     (@EntityTypeId, @EntityId, @ImageUrl, @AltText, @DisplayOrder, @ImageTypeId);
    SELECT *
    FROM   ContentImages
    WHERE  Id = SCOPE_IDENTITY();
END


GO
CREATE OR ALTER PROCEDURE sp_ToggleLike
    @UserId INT,
    @TargetId INT,
    @TargetType TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM   UserLikes
               WHERE  UserId = @UserId
                      AND TargetId = @TargetId
                      AND TargetType = @TargetType)
        BEGIN
            -- Unlike
            DELETE UserLikes
            WHERE  UserId = @UserId
                   AND TargetId = @TargetId
                   AND TargetType = @TargetType;
            SELECT CAST (0 AS BIT) AS IsLiked;
        END
    ELSE
        BEGIN
            -- Like
            INSERT  INTO UserLikes (
                UserId,
                TargetId,
                TargetType,
                CreatedAt
            )
            VALUES                 (@UserId, @TargetId, @TargetType, GETDATE());
            SELECT CAST (1 AS BIT) AS IsLiked;
        END
END


GO
CREATE OR ALTER PROCEDURE sp_AddComment
    @UserId INT,
    @TargetId INT,
    @TargetType TINYINT,
    @ParentCommentId BIGINT=NULL,
    @Content NVARCHAR (1000)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT  INTO Comments (
        UserId,
        TargetId,
        TargetType,
        ParentCommentId,
        Content,
        CreatedAt
    )
    VALUES                (@UserId, @TargetId, @TargetType, @ParentCommentId, @Content, GETDATE());
    SELECT *
    FROM   Comments
    WHERE  Id = SCOPE_IDENTITY();
END


GO
CREATE OR ALTER PROCEDURE sp_GetCommentsByTargetId
    @TargetId INT,
    @TargetType TINYINT,
    @CurrentUserId INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT   c.Id,
             c.UserId,
             c.TargetId,
             c.TargetType,
             c.ParentCommentId,
             c.Content,
             c.CreatedAt,
             c.IsDeleted,
             u.FirstName + ' ' + u.LastName AS UserDisplayName,
             u.ProfilePicture AS UserAvatar,
             CAST (CASE WHEN ul.Id IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS IsLikedByCurrentUser,
             (SELECT COUNT(*)
              FROM   UserLikes
              WHERE  TargetId = c.Id
                     AND TargetType = 4) AS LikeCount
    FROM     Comments AS c
             INNER JOIN
             Users AS u
             ON c.UserId = u.Id
             LEFT OUTER JOIN
             UserLikes AS ul
             ON c.Id = ul.TargetId
                AND ul.TargetType = 4
                AND ul.UserId = @CurrentUserId
    WHERE    c.TargetId = @TargetId
             AND c.TargetType = @TargetType
             AND c.IsDeleted = 0
    ORDER BY c.CreatedAt ASC;
END


GO
CREATE OR ALTER PROCEDURE sp_DeleteComment
    @Id BIGINT,
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Comments
    SET    IsDeleted = 1
    WHERE  Id = @Id
           AND UserId = @UserId;
END


GO
/* =========================================================
   Create Question + Images + Content Blocks
   EntityTypeId = 1
   ========================================================= */
CREATE OR ALTER PROCEDURE dbo.sp_CreateQuestionWithBlocks
    @TopicId INT,
    @QuestionText NVARCHAR (MAX),
    @Option1 NVARCHAR (MAX),
    @Option2 NVARCHAR (MAX),
    @Option3 NVARCHAR (MAX),
    @Option4 NVARCHAR (MAX),
    @CorrectOption INT,
    @DifficultyLevelId INT,
    @QuestionDesigner NVARCHAR (100)=NULL,
    @QuestionYear INT=NULL,
    @ImagesJson NVARCHAR (MAX)=N'[]',
    @BlocksJson NVARCHAR (MAX)=N'[]'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @CorrectOption NOT BETWEEN 1 AND 4
        THROW 50001, 'CorrectOption must be between 1 and 4.', 1;
    IF ISJSON(@ImagesJson) <> 1
       OR LEFT(LTRIM(@ImagesJson), 1) <> '['
        THROW 50002, 'ImagesJson must be a valid JSON array.', 1;
    IF ISJSON(@BlocksJson) <> 1
       OR LEFT(LTRIM(@BlocksJson), 1) <> '['
        THROW 50003, 'BlocksJson must be a valid JSON array.', 1;
    DECLARE @Images TABLE (
        FileKey      NVARCHAR (100) NOT NULL,
        ImageUrl     NVARCHAR (500) NOT NULL,
        AltText      NVARCHAR (200) NULL,
        DisplayOrder INT            NOT NULL,
        ImageTypeId  INT            NOT NULL);
    DECLARE @Blocks TABLE (
        BlockType    NVARCHAR (20)  NOT NULL,
        DisplayOrder INT            NOT NULL,
        TextContent  NVARCHAR (MAX) NULL,
        FileKey      NVARCHAR (100) NULL,
        MediaUrl     NVARCHAR (MAX) NULL);
    DECLARE @ImageMap TABLE (
        FileKey        NVARCHAR (100) NOT NULL,
        ContentImageId INT            NOT NULL);
    INSERT INTO @Images (
        FileKey,
        ImageUrl,
        AltText,
        DisplayOrder,
        ImageTypeId
    )
    SELECT FileKey,
           ImageUrl,
           AltText,
           DisplayOrder,
           ISNULL(ImageTypeId, 6)
    FROM   OPENJSON (@ImagesJson) WITH (FileKey NVARCHAR (100) '$.fileKey', ImageUrl NVARCHAR (500) '$.imageUrl', AltText NVARCHAR (200) '$.altText', DisplayOrder INT '$.displayOrder', ImageTypeId INT '$.imageTypeId');
    INSERT INTO @Blocks (
        BlockType,
        DisplayOrder,
        TextContent,
        FileKey,
        MediaUrl
    )
    SELECT BlockType,
           DisplayOrder,
           TextContent,
           FileKey,
           MediaUrl
    FROM   OPENJSON (@BlocksJson) WITH (BlockType NVARCHAR (20) '$.blockType', DisplayOrder INT '$.displayOrder', TextContent NVARCHAR (MAX) '$.textContent', FileKey NVARCHAR (100) '$.fileKey', MediaUrl NVARCHAR (MAX) '$.mediaUrl');
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  FileKey IS NULL
                      OR ImageUrl IS NULL
                      OR LTRIM(RTRIM(ImageUrl)) = ''
                      OR DisplayOrder < 0)
        THROW 50004, 'Invalid image data.', 1;
    IF EXISTS (SELECT   FileKey
               FROM     @Images
               GROUP BY FileKey
               HAVING   COUNT(*) > 1)
        THROW 50005, 'Duplicate image fileKey.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  BlockType NOT IN ('text', 'latex', 'image', 'video')
                      OR DisplayOrder < 0
                      OR (BlockType IN ('text', 'latex')
                          AND (TextContent IS NULL
                               OR FileKey IS NOT NULL
                               OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'image'
                          AND (FileKey IS NULL
                               OR TextContent IS NOT NULL
                               OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'video'
                          AND (MediaUrl IS NULL
                               OR TextContent IS NOT NULL
                               OR FileKey IS NOT NULL)))
        THROW 50006, 'Invalid content block data.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks AS B
               WHERE  B.BlockType = 'image'
                      AND NOT EXISTS (SELECT 1
                                      FROM   @Images AS I
                                      WHERE  I.FileKey = B.FileKey))
        THROW 50007, 'An image block references an unknown fileKey.', 1;
    DECLARE @QuestionId AS INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT  INTO dbo.Questions (
            TopicId,
            QuestionText,
            Option1,
            Option2,
            Option3,
            Option4,
            CorrectOption,
            DifficultyLevelId,
            QuestionDesigner,
            QuestionYear
        )
        VALUES                     (@TopicId, @QuestionText, @Option1, @Option2, @Option3, @Option4, @CorrectOption, @DifficultyLevelId, @QuestionDesigner, @QuestionYear);
        SET @QuestionId = CONVERT (INT, SCOPE_IDENTITY());
        MERGE INTO dbo.ContentImages
         AS Target
        USING @Images AS Source ON 1 = 0
        WHEN NOT MATCHED THEN INSERT (
            ImageUrl,
            DisplayOrder,
            AltText,
            EntityTypeId,
            EntityId,
            ImageTypeId
        ) VALUES (Source.ImageUrl, Source.DisplayOrder, Source.AltText, 1, @QuestionId, Source.ImageTypeId)
        OUTPUT Source.FileKey, INSERTED.Id INTO @ImageMap (FileKey, ContentImageId);
        INSERT INTO dbo.ContentBlocks (
            EntityTypeId,
            EntityId,
            BlockType,
            DisplayOrder,
            TextContent,
            ContentImageId,
            MediaUrl
        )
        SELECT 1,
               @QuestionId,
               B.BlockType,
               B.DisplayOrder,
               B.TextContent,
               M.ContentImageId,
               B.MediaUrl
        FROM   @Blocks AS B
               LEFT OUTER JOIN
               @ImageMap AS M
               ON M.FileKey = B.FileKey;
        COMMIT TRANSACTION;
        SELECT @QuestionId AS Id;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


GO
/* =========================================================
   Create Detailed Answer + Images + Content Blocks
   EntityTypeId = 2
   ========================================================= */
CREATE OR ALTER PROCEDURE dbo.sp_CreateDetailedAnswerWithBlocks
    @QuestionId INT,
    @AnswerText NVARCHAR (MAX)=NULL,
    @AnswerAuthor NVARCHAR (100)=NULL,
    @AnswerYear INT=NULL,
    @ImagesJson NVARCHAR (MAX)=N'[]',
    @BlocksJson NVARCHAR (MAX)=N'[]'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF ISJSON(@ImagesJson) <> 1
       OR LEFT(LTRIM(@ImagesJson), 1) <> '['
        THROW 50101, 'ImagesJson must be a valid JSON array.', 1;
    IF ISJSON(@BlocksJson) <> 1
       OR LEFT(LTRIM(@BlocksJson), 1) <> '['
        THROW 50102, 'BlocksJson must be a valid JSON array.', 1;
    DECLARE @Images TABLE (
        FileKey      NVARCHAR (100) NOT NULL,
        ImageUrl     NVARCHAR (500) NOT NULL,
        AltText      NVARCHAR (200) NULL,
        DisplayOrder INT            NOT NULL,
        ImageTypeId  INT            NOT NULL);
    DECLARE @Blocks TABLE (
        BlockType    NVARCHAR (20)  NOT NULL,
        DisplayOrder INT            NOT NULL,
        TextContent  NVARCHAR (MAX) NULL,
        FileKey      NVARCHAR (100) NULL,
        MediaUrl     NVARCHAR (MAX) NULL);
    DECLARE @ImageMap TABLE (
        FileKey        NVARCHAR (100) NOT NULL,
        ContentImageId INT            NOT NULL);
    INSERT INTO @Images (
        FileKey,
        ImageUrl,
        AltText,
        DisplayOrder,
        ImageTypeId
    )
    SELECT FileKey,
           ImageUrl,
           AltText,
           DisplayOrder,
           ISNULL(ImageTypeId, 6)
    FROM   OPENJSON (@ImagesJson) WITH (FileKey NVARCHAR (100) '$.fileKey', ImageUrl NVARCHAR (500) '$.imageUrl', AltText NVARCHAR (200) '$.altText', DisplayOrder INT '$.displayOrder', ImageTypeId INT '$.imageTypeId');
    INSERT INTO @Blocks (
        BlockType,
        DisplayOrder,
        TextContent,
        FileKey,
        MediaUrl
    )
    SELECT BlockType,
           DisplayOrder,
           TextContent,
           FileKey,
           MediaUrl
    FROM   OPENJSON (@BlocksJson) WITH (BlockType NVARCHAR (20) '$.blockType', DisplayOrder INT '$.displayOrder', TextContent NVARCHAR (MAX) '$.textContent', FileKey NVARCHAR (100) '$.fileKey', MediaUrl NVARCHAR (MAX) '$.mediaUrl');
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  FileKey IS NULL
                      OR ImageUrl IS NULL
                      OR LTRIM(RTRIM(ImageUrl)) = ''
                      OR DisplayOrder < 0)
        THROW 50103, 'Invalid image data.', 1;
    IF EXISTS (SELECT   FileKey
               FROM     @Images
               GROUP BY FileKey
               HAVING   COUNT(*) > 1)
        THROW 50104, 'Duplicate image fileKey.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  BlockType NOT IN ('text', 'latex', 'image', 'video')
                      OR DisplayOrder < 0
                      OR (BlockType IN ('text', 'latex')
                          AND (TextContent IS NULL
                               OR FileKey IS NOT NULL
                               OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'image'
                          AND (FileKey IS NULL
                               OR TextContent IS NOT NULL
                               OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'video'
                          AND (MediaUrl IS NULL
                               OR TextContent IS NOT NULL
                               OR FileKey IS NOT NULL)))
        THROW 50105, 'Invalid content block data.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks AS B
               WHERE  B.BlockType = 'image'
                      AND NOT EXISTS (SELECT 1
                                      FROM   @Images AS I
                                      WHERE  I.FileKey = B.FileKey))
        THROW 50106, 'An image block references an unknown fileKey.', 1;
    DECLARE @AnswerId AS INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT  INTO dbo.DetailedAnswers (
            QuestionId,
            AnswerText,
            AnswerAuthor,
            AnswerYear
        )
        VALUES                           (@QuestionId, @AnswerText, @AnswerAuthor, @AnswerYear);
        SET @AnswerId = CONVERT (INT, SCOPE_IDENTITY());
        MERGE INTO dbo.ContentImages
         AS Target
        USING @Images AS Source ON 1 = 0
        WHEN NOT MATCHED THEN INSERT (
            ImageUrl,
            DisplayOrder,
            AltText,
            EntityTypeId,
            EntityId,
            ImageTypeId
        ) VALUES (Source.ImageUrl, Source.DisplayOrder, Source.AltText, 2, @AnswerId, Source.ImageTypeId)
        OUTPUT Source.FileKey, INSERTED.Id INTO @ImageMap (FileKey, ContentImageId);
        INSERT INTO dbo.ContentBlocks (
            EntityTypeId,
            EntityId,
            BlockType,
            DisplayOrder,
            TextContent,
            ContentImageId,
            MediaUrl
        )
        SELECT 2,
               @AnswerId,
               B.BlockType,
               B.DisplayOrder,
               B.TextContent,
               M.ContentImageId,
               B.MediaUrl
        FROM   @Blocks AS B
               LEFT OUTER JOIN
               @ImageMap AS M
               ON M.FileKey = B.FileKey;
        COMMIT TRANSACTION;
        SELECT @AnswerId AS Id;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


GO
/* =========================================================
   Create Education Content + Images + Content Blocks
   EntityTypeId = 3
   ========================================================= */
CREATE OR ALTER PROCEDURE dbo.sp_CreateEducationContentWithBlocks
    @TopicId INT,
    @Title NVARCHAR (200),
    @ContentText NVARCHAR (MAX)=NULL,
    @MediaUrl NVARCHAR (MAX)=NULL,
    @MediaType NVARCHAR (50)=NULL,
    @TeacherName NVARCHAR (100)=NULL,
    @ImagesJson NVARCHAR (MAX)=N'[]',
    @BlocksJson NVARCHAR (MAX)=N'[]'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF ISJSON(@ImagesJson) <> 1
       OR LEFT(LTRIM(@ImagesJson), 1) <> '['
        THROW 50201, 'ImagesJson must be a valid JSON array.', 1;
    IF ISJSON(@BlocksJson) <> 1
       OR LEFT(LTRIM(@BlocksJson), 1) <> '['
        THROW 50202, 'BlocksJson must be a valid JSON array.', 1;
    DECLARE @Images TABLE (
        FileKey      NVARCHAR (100) NOT NULL,
        ImageUrl     NVARCHAR (500) NOT NULL,
        AltText      NVARCHAR (200) NULL,
        DisplayOrder INT            NOT NULL,
        ImageTypeId  INT            NOT NULL);
    DECLARE @Blocks TABLE (
        BlockType    NVARCHAR (20)  NOT NULL,
        DisplayOrder INT            NOT NULL,
        TextContent  NVARCHAR (MAX) NULL,
        FileKey      NVARCHAR (100) NULL,
        MediaUrl     NVARCHAR (MAX) NULL);
    DECLARE @ImageMap TABLE (
        FileKey        NVARCHAR (100) NOT NULL,
        ContentImageId INT            NOT NULL);
    INSERT INTO @Images (
        FileKey,
        ImageUrl,
        AltText,
        DisplayOrder,
        ImageTypeId
    )
    SELECT FileKey,
           ImageUrl,
           AltText,
           DisplayOrder,
           ISNULL(ImageTypeId, 6)
    FROM   OPENJSON (@ImagesJson) WITH (FileKey NVARCHAR (100) '$.fileKey', ImageUrl NVARCHAR (500) '$.imageUrl', AltText NVARCHAR (200) '$.altText', DisplayOrder INT '$.displayOrder', ImageTypeId INT '$.imageTypeId');
    INSERT INTO @Blocks (
        BlockType,
        DisplayOrder,
        TextContent,
        FileKey,
        MediaUrl
    )
    SELECT BlockType,
           DisplayOrder,
           TextContent,
           FileKey,
           MediaUrl
    FROM   OPENJSON (@BlocksJson) WITH (BlockType NVARCHAR (20) '$.blockType', DisplayOrder INT '$.displayOrder', TextContent NVARCHAR (MAX) '$.textContent', FileKey NVARCHAR (100) '$.fileKey', MediaUrl NVARCHAR (MAX) '$.mediaUrl');
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  FileKey IS NULL
                      OR ImageUrl IS NULL
                      OR LTRIM(RTRIM(ImageUrl)) = ''
                      OR DisplayOrder < 0)
        THROW 50203, 'Invalid image data.', 1;
    IF EXISTS (SELECT   FileKey
               FROM     @Images
               GROUP BY FileKey
               HAVING   COUNT(*) > 1)
        THROW 50204, 'Duplicate image fileKey.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  BlockType NOT IN ('text', 'latex', 'image', 'video')
                      OR DisplayOrder < 0
                      OR (BlockType IN ('text', 'latex')
                          AND (TextContent IS NULL
                               OR FileKey IS NOT NULL
                               OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'image'
                          AND (FileKey IS NULL
                               OR TextContent IS NOT NULL
                               OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'video'
                          AND (MediaUrl IS NULL
                               OR TextContent IS NOT NULL
                               OR FileKey IS NOT NULL)))
        THROW 50205, 'Invalid content block data.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks AS B
               WHERE  B.BlockType = 'image'
                      AND NOT EXISTS (SELECT 1
                                      FROM   @Images AS I
                                      WHERE  I.FileKey = B.FileKey))
        THROW 50206, 'An image block references an unknown fileKey.', 1;
    DECLARE @EducationContentId AS INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT  INTO dbo.EducationContents (
            TopicId,
            Title,
            ContentText,
            MediaUrl,
            MediaType,
            TeacherName
        )
        VALUES                             (@TopicId, @Title, @ContentText, @MediaUrl, @MediaType, @TeacherName);
        SET @EducationContentId = CONVERT (INT, SCOPE_IDENTITY());
        MERGE INTO dbo.ContentImages
         AS Target
        USING @Images AS Source ON 1 = 0
        WHEN NOT MATCHED THEN INSERT (
            ImageUrl,
            DisplayOrder,
            AltText,
            EntityTypeId,
            EntityId,
            ImageTypeId
        ) VALUES (Source.ImageUrl, Source.DisplayOrder, Source.AltText, 3, @EducationContentId, Source.ImageTypeId)
        OUTPUT Source.FileKey, INSERTED.Id INTO @ImageMap (FileKey, ContentImageId);
        INSERT INTO dbo.ContentBlocks (
            EntityTypeId,
            EntityId,
            BlockType,
            DisplayOrder,
            TextContent,
            ContentImageId,
            MediaUrl
        )
        SELECT 3,
               @EducationContentId,
               B.BlockType,
               B.DisplayOrder,
               B.TextContent,
               M.ContentImageId,
               B.MediaUrl
        FROM   @Blocks AS B
               LEFT OUTER JOIN
               @ImageMap AS M
               ON M.FileKey = B.FileKey;
        COMMIT TRANSACTION;
        SELECT @EducationContentId AS Id;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


GO
/* =========================================================
   Update Education Content + Images + Content Blocks
   EntityTypeId = 3
   ========================================================= */
CREATE OR ALTER PROCEDURE dbo.sp_UpdateEducationContentWithBlocks
    @EducationContentId INT,
    @TopicId INT,
    @Title NVARCHAR (200),
    @ContentText NVARCHAR (MAX)=NULL,
    @MediaUrl NVARCHAR (MAX)=NULL,
    @MediaType NVARCHAR (50)=NULL,
    @TeacherName NVARCHAR (100)=NULL,
    @ImagesJson NVARCHAR (MAX)=N'[]',
    @BlocksJson NVARCHAR (MAX)=N'[]'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    /* =============================================
       1. Validate JSON
       ============================================= */
    IF @ImagesJson IS NULL
       OR ISJSON(@ImagesJson) <> 1
       OR LEFT(LTRIM(@ImagesJson), 1) <> '['
        BEGIN
            THROW 50301, 'ImagesJson must be a valid JSON array.', 1;
        END
    IF @BlocksJson IS NULL
       OR ISJSON(@BlocksJson) <> 1
       OR LEFT(LTRIM(@BlocksJson), 1) <> '['
        BEGIN
            THROW 50302, 'BlocksJson must be a valid JSON array.', 1;
        END
    /* =============================================
       2. Temporary tables
       ============================================= */
    DECLARE @Images TABLE (
        ContentImageId INT            NULL,
        FileKey        NVARCHAR (100) NULL,
        ImageUrl       NVARCHAR (500) NULL,
        AltText        NVARCHAR (200) NULL,
        DisplayOrder   INT            NOT NULL,
        ImageTypeId    INT            NOT NULL);
    DECLARE @Blocks TABLE (
        BlockType      NVARCHAR (20)  NOT NULL,
        DisplayOrder   INT            NOT NULL,
        TextContent    NVARCHAR (MAX) NULL,
        ContentImageId INT            NULL,
        FileKey        NVARCHAR (100) NULL,
        MediaUrl       NVARCHAR (MAX) NULL);
    DECLARE @ImageMap TABLE (
        ContentImageId INT            NOT NULL,
        FileKey        NVARCHAR (100) NULL);
    DECLARE @RemovedImages TABLE (
        Id       INT            PRIMARY KEY,
        ImageUrl NVARCHAR (500) NOT NULL);
    DECLARE @RemovedImageUrls TABLE (
        ImageUrl NVARCHAR (500) NOT NULL);
    /* =============================================
       3. Parse images JSON
       ============================================= */
    INSERT INTO @Images (
        ContentImageId,
        FileKey,
        ImageUrl,
        AltText,
        DisplayOrder,
        ImageTypeId
    )
    SELECT ContentImageId,
           FileKey,
           ImageUrl,
           AltText,
           DisplayOrder,
           ISNULL(ImageTypeId, 6)
    FROM   OPENJSON (@ImagesJson) WITH (ContentImageId INT '$.contentImageId', FileKey NVARCHAR (100) '$.fileKey', ImageUrl NVARCHAR (500) '$.imageUrl', AltText NVARCHAR (200) '$.altText', DisplayOrder INT '$.displayOrder', ImageTypeId INT '$.imageTypeId');
    /* =============================================
       4. Parse blocks JSON
       ============================================= */
    INSERT INTO @Blocks (
        BlockType,
        DisplayOrder,
        TextContent,
        ContentImageId,
        FileKey,
        MediaUrl
    )
    SELECT BlockType,
           DisplayOrder,
           TextContent,
           ContentImageId,
           FileKey,
           MediaUrl
    FROM   OPENJSON (@BlocksJson) WITH (BlockType NVARCHAR (20) '$.blockType', DisplayOrder INT '$.displayOrder', TextContent NVARCHAR (MAX) '$.textContent', ContentImageId INT '$.contentImageId', FileKey NVARCHAR (100) '$.fileKey', MediaUrl NVARCHAR (MAX) '$.mediaUrl');
    /* =============================================
       5. Validate images
       ============================================= */
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  DisplayOrder < 0
                      OR ImageTypeId NOT BETWEEN 1 AND 6
                      OR (ContentImageId IS NOT NULL
                          AND (FileKey IS NOT NULL
                               OR ImageUrl IS NOT NULL))
                      OR (ContentImageId IS NULL
                          AND (NULLIF (LTRIM(RTRIM(FileKey)), N'') IS NULL
                               OR NULLIF (LTRIM(RTRIM(ImageUrl)), N'') IS NULL)))
        BEGIN
            THROW 50303, 'Invalid image data.', 1;
        END
    IF EXISTS (SELECT   ContentImageId
               FROM     @Images
               WHERE    ContentImageId IS NOT NULL
               GROUP BY ContentImageId
               HAVING   COUNT(*) > 1)
        BEGIN
            THROW 50304, 'Duplicate contentImageId.', 1;
        END
    IF EXISTS (SELECT   FileKey
               FROM     @Images
               WHERE    FileKey IS NOT NULL
               GROUP BY FileKey
               HAVING   COUNT(*) > 1)
        BEGIN
            THROW 50305, 'Duplicate image fileKey.', 1;
        END
    IF (SELECT COUNT(*)
        FROM   @Images
        WHERE  ImageTypeId = 1) > 1
        BEGIN
            THROW 50306, 'Only one full-page image is allowed.', 1;
        END
    /* =============================================
       6. Validate blocks
       ============================================= */
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  BlockType NOT IN ('text', 'latex', 'image', 'video')
                      OR DisplayOrder < 0
                      OR (BlockType IN ('text', 'latex')
                          AND (TextContent IS NULL
                               OR ContentImageId IS NOT NULL
                               OR FileKey IS NOT NULL
                               OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'image'
                          AND (TextContent IS NOT NULL
                               OR MediaUrl IS NOT NULL
                               OR (ContentImageId IS NULL
                                   AND FileKey IS NULL)
                               OR (ContentImageId IS NOT NULL
                                   AND FileKey IS NOT NULL)))
                      OR (BlockType = 'video'
                          AND (MediaUrl IS NULL
                               OR LTRIM(RTRIM(MediaUrl)) = ''
                               OR TextContent IS NOT NULL
                               OR ContentImageId IS NOT NULL
                               OR FileKey IS NOT NULL)))
        BEGIN
            THROW 50307, 'Invalid content block data.', 1;
        END
    /* =============================================
       7. Validate image block references
       ============================================= */
    IF EXISTS (SELECT 1
               FROM   @Blocks AS B
               WHERE  B.BlockType = 'image'
                      AND ((B.ContentImageId IS NOT NULL
                            AND NOT EXISTS (SELECT 1
                                            FROM   @Images AS I
                                            WHERE  I.ContentImageId = B.ContentImageId))
                           OR (B.FileKey IS NOT NULL
                               AND NOT EXISTS (SELECT 1
                                               FROM   @Images AS I
                                               WHERE  I.FileKey = B.FileKey))))
        BEGIN
            THROW 50308, 'An image block references an unknown image.', 1;
        END
    /* =============================================
       8. Update transaction
       ============================================= */
    DECLARE @ExistingEducationContentId AS INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        /* Lock and verify the target content */
        SELECT @ExistingEducationContentId = Id
        FROM   dbo.EducationContents WITH (UPDLOCK, HOLDLOCK)
        WHERE  Id = @EducationContentId;
        IF @ExistingEducationContentId IS NULL
            BEGIN
                THROW 50309, 'Education content not found.', 1;
            END
        /* =============================================
           9. Verify ownership of existing images
           ============================================= */
        IF EXISTS (SELECT 1
                   FROM   @Images AS I
                   WHERE  I.ContentImageId IS NOT NULL
                          AND NOT EXISTS (SELECT 1
                                          FROM   dbo.ContentImages AS CI WITH (UPDLOCK, HOLDLOCK)
                                          WHERE  CI.Id = I.ContentImageId
                                                 AND CI.EntityTypeId = 3
                                                 AND CI.EntityId = @EducationContentId))
            BEGIN
                THROW 50310, 'An image does not belong to this education content.', 1;
            END
        /* =============================================
           10. Collect images that will be removed
           ============================================= */
        INSERT INTO @RemovedImages (
            Id,
            ImageUrl
        )
        SELECT CI.Id,
               CI.ImageUrl
        FROM   dbo.ContentImages AS CI
        WHERE  CI.EntityTypeId = 3
               AND CI.EntityId = @EducationContentId
               AND NOT EXISTS (SELECT 1
                               FROM   @Images AS I
                               WHERE  I.ContentImageId = CI.Id);
        /* =============================================
           11. Delete old blocks
           ============================================= */
        DELETE dbo.ContentBlocks
        WHERE  EntityTypeId = 3
               AND EntityId = @EducationContentId;
        /* =============================================
           12. Delete omitted images
           ============================================= */
        DELETE CI
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @RemovedImages AS R
               ON R.Id = CI.Id
        WHERE  CI.EntityTypeId = 3
               AND CI.EntityId = @EducationContentId;
        /* =============================================
           13. Release old full-page image constraint
           ============================================= */
        UPDATE CI
        SET    ImageTypeId = I.ImageTypeId
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @Images AS I
               ON I.ContentImageId = CI.Id
        WHERE  CI.EntityTypeId = 3
               AND CI.EntityId = @EducationContentId
               AND CI.ImageTypeId = 1
               AND I.ImageTypeId <> 1;
        /* =============================================
           14. Update existing images
           ============================================= */
        UPDATE CI
        SET    AltText      = I.AltText,
               DisplayOrder = I.DisplayOrder,
               ImageTypeId  = I.ImageTypeId
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @Images AS I
               ON I.ContentImageId = CI.Id
        WHERE  CI.EntityTypeId = 3
               AND CI.EntityId = @EducationContentId;
        /* =============================================
           15. Map existing images
           ============================================= */
        INSERT INTO @ImageMap (
            ContentImageId,
            FileKey
        )
        SELECT ContentImageId,
               NULL
        FROM   @Images
        WHERE  ContentImageId IS NOT NULL;
        /* =============================================
           16. Insert new images and map FileKeys
           ============================================= */
        MERGE INTO dbo.ContentImages
         AS Target
        USING (SELECT FileKey,
                      ImageUrl,
                      AltText,
                      DisplayOrder,
                      ImageTypeId
               FROM   @Images
               WHERE  ContentImageId IS NULL) AS Source ON 1 = 0
        WHEN NOT MATCHED THEN INSERT (
            ImageUrl,
            DisplayOrder,
            AltText,
            EntityTypeId,
            EntityId,
            ImageTypeId
        ) VALUES (Source.ImageUrl, Source.DisplayOrder, Source.AltText, 3, @EducationContentId, Source.ImageTypeId)
        OUTPUT INSERTED.Id, Source.FileKey INTO @ImageMap (ContentImageId, FileKey);
        IF EXISTS (SELECT 1
                   FROM   @Blocks AS B
                          LEFT OUTER JOIN
                          @ImageMap AS M
                          ON (B.ContentImageId IS NOT NULL
                              AND M.ContentImageId = B.ContentImageId)
                             OR (B.FileKey IS NOT NULL
                                 AND M.FileKey = B.FileKey)
                   WHERE  B.BlockType = 'image'
                          AND M.ContentImageId IS NULL)
            THROW 50311, 'An image block could not be mapped to a content image.', 1;
        /* =============================================
           17. Update education content information
           ============================================= */
        UPDATE dbo.EducationContents
        SET    TopicId        = @TopicId,
               Title          = @Title,
               ContentText    = @ContentText,
               MediaUrl       = @MediaUrl,
               MediaType      = @MediaType,
               TeacherName    = @TeacherName,
               ReviewStatusId = 1,
               ReviewNote     = NULL
        WHERE  Id = @EducationContentId;
        /* =============================================
           18. Insert new blocks
           ============================================= */
        INSERT INTO dbo.ContentBlocks (
            EntityTypeId,
            EntityId,
            BlockType,
            DisplayOrder,
            TextContent,
            ContentImageId,
            MediaUrl
        )
        SELECT 3,
               @EducationContentId,
               B.BlockType,
               B.DisplayOrder,
               B.TextContent,
               M.ContentImageId,
               B.MediaUrl
        FROM   @Blocks AS B
               LEFT OUTER JOIN
               @ImageMap AS M
               ON (B.ContentImageId IS NOT NULL
                   AND M.ContentImageId = B.ContentImageId)
                  OR (B.FileKey IS NOT NULL
                      AND M.FileKey = B.FileKey);
        /* =============================================
           19. Find URLs no longer referenced
           ============================================= */
        INSERT INTO @RemovedImageUrls (
            ImageUrl
        )
        SELECT DISTINCT R.ImageUrl
        FROM   @RemovedImages AS R
        WHERE  NOT EXISTS (SELECT 1
                           FROM   dbo.ContentImages AS CI WITH (UPDLOCK, HOLDLOCK)
                           WHERE  CI.ImageUrl = R.ImageUrl);
        COMMIT TRANSACTION;
        /* =============================================
           20. Return results
           ============================================= */
        SELECT @EducationContentId AS EducationContentId;
        SELECT   ImageUrl
        FROM     @RemovedImageUrls
        ORDER BY ImageUrl;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


GO
/* =========================================================
   Update Question  + Images + Content Blocks
   EntityTypeId = 1
   ========================================================= */
CREATE OR ALTER PROCEDURE dbo.sp_UpdateQuestionWithBlocks
    @QuestionId INT,
    @TopicId INT,
    @QuestionText NVARCHAR (MAX),
    @Option1 NVARCHAR (MAX),
    @Option2 NVARCHAR (MAX),
    @Option3 NVARCHAR (MAX),
    @Option4 NVARCHAR (MAX),
    @CorrectOption INT,
    @DifficultyLevelId INT,
    @QuestionDesigner NVARCHAR (100)=NULL,
    @QuestionYear INT=NULL,
    @ImagesJson NVARCHAR (MAX),
    @BlocksJson NVARCHAR (MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    /* =============================================
       1. Validate question data
       ============================================= */
    IF @QuestionId <= 0
        THROW 50401, 'Invalid question ID.', 1;
    IF @TopicId <= 0
       OR @DifficultyLevelId <= 0
        THROW 50402, 'Invalid topic or difficulty level.', 1;
    IF NULLIF (LTRIM(RTRIM(@QuestionText)), N'') IS NULL
       OR NULLIF (LTRIM(RTRIM(@Option1)), N'') IS NULL
       OR NULLIF (LTRIM(RTRIM(@Option2)), N'') IS NULL
       OR NULLIF (LTRIM(RTRIM(@Option3)), N'') IS NULL
       OR NULLIF (LTRIM(RTRIM(@Option4)), N'') IS NULL
        THROW 50403, 'Question text and all options are required.', 1;
    IF @CorrectOption NOT BETWEEN 1 AND 4
        THROW 50404, 'Correct option must be between 1 and 4.', 1;
    IF LEN(@QuestionDesigner) > 100
        THROW 50405, 'Question designer is too long.', 1;
    /* =============================================
       2. Validate JSON arrays
       ============================================= */
    IF ISJSON(@ImagesJson) <> 1
       OR LEFT(LTRIM(@ImagesJson), 1) <> N'['
        THROW 50406, 'ImagesJson must be a valid JSON array.', 1;
    IF ISJSON(@BlocksJson) <> 1
       OR LEFT(LTRIM(@BlocksJson), 1) <> N'['
        THROW 50407, 'BlocksJson must be a valid JSON array.', 1;
    /* =============================================
       3. Prepare temporary data
       ============================================= */
    DECLARE @Images TABLE (
        ContentImageId INT            NULL,
        FileKey        NVARCHAR (100) NULL,
        ImageUrl       NVARCHAR (500) NULL,
        AltText        NVARCHAR (200) NULL,
        DisplayOrder   INT            NOT NULL,
        ImageTypeId    INT            NOT NULL);
    DECLARE @Blocks TABLE (
        BlockType      NVARCHAR (20)  NOT NULL,
        DisplayOrder   INT            NOT NULL,
        TextContent    NVARCHAR (MAX) NULL,
        ContentImageId INT            NULL,
        FileKey        NVARCHAR (100) NULL,
        MediaUrl       NVARCHAR (MAX) NULL);
    DECLARE @ImageMap TABLE (
        ContentImageId INT            NOT NULL,
        FileKey        NVARCHAR (100) NULL);
    DECLARE @RemovedImages TABLE (
        Id       INT            PRIMARY KEY,
        ImageUrl NVARCHAR (500) NOT NULL);
    DECLARE @RemovedImageUrls TABLE (
        ImageUrl NVARCHAR (500) NOT NULL);
    /* =============================================
       4. Read images JSON
       ============================================= */
    INSERT INTO @Images (
        ContentImageId,
        FileKey,
        ImageUrl,
        AltText,
        DisplayOrder,
        ImageTypeId
    )
    SELECT ContentImageId,
           FileKey,
           ImageUrl,
           AltText,
           DisplayOrder,
           ISNULL(ImageTypeId, 6)
    FROM   OPENJSON (@ImagesJson) WITH (ContentImageId INT '$.contentImageId', FileKey NVARCHAR (100) '$.fileKey', ImageUrl NVARCHAR (500) '$.imageUrl', AltText NVARCHAR (200) '$.altText', DisplayOrder INT '$.displayOrder', ImageTypeId INT '$.imageTypeId');
    /* =============================================
       5. Read blocks JSON
       ============================================= */
    INSERT INTO @Blocks (
        BlockType,
        DisplayOrder,
        TextContent,
        ContentImageId,
        FileKey,
        MediaUrl
    )
    SELECT BlockType,
           DisplayOrder,
           TextContent,
           ContentImageId,
           FileKey,
           MediaUrl
    FROM   OPENJSON (@BlocksJson) WITH (BlockType NVARCHAR (20) '$.blockType', DisplayOrder INT '$.displayOrder', TextContent NVARCHAR (MAX) '$.textContent', ContentImageId INT '$.contentImageId', FileKey NVARCHAR (100) '$.fileKey', MediaUrl NVARCHAR (MAX) '$.mediaUrl');
    /* =============================================
       6. Validate images
       ============================================= */
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  DisplayOrder < 0
                      OR ImageTypeId NOT BETWEEN 1 AND 6)
        THROW 50408, 'Invalid image display order or image type.', 1;
    IF EXISTS (SELECT   ContentImageId
               FROM     @Images
               WHERE    ContentImageId IS NOT NULL
               GROUP BY ContentImageId
               HAVING   COUNT(*) > 1)
        THROW 50409, 'Duplicate ContentImageId.', 1;
    IF EXISTS (SELECT   FileKey
               FROM     @Images
               WHERE    FileKey IS NOT NULL
               GROUP BY FileKey
               HAVING   COUNT(*) > 1)
        THROW 50410, 'Duplicate image FileKey.', 1;
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  (ContentImageId IS NOT NULL
                       AND (FileKey IS NOT NULL
                            OR ImageUrl IS NOT NULL))
                      OR (ContentImageId IS NULL
                          AND (NULLIF (LTRIM(RTRIM(FileKey)), N'') IS NULL
                               OR NULLIF (LTRIM(RTRIM(ImageUrl)), N'') IS NULL)))
        THROW 50411, 'Invalid existing or new image data.', 1;
    IF (SELECT COUNT(*)
        FROM   @Images
        WHERE  ImageTypeId = 1) > 1
        THROW 50412, 'Only one full-page image is allowed.', 1;
    /* =============================================
       7. Validate blocks
       ============================================= */
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  DisplayOrder < 0
                      OR BlockType NOT IN ('text', 'image', 'latex', 'video'))
        THROW 50413, 'Invalid block type or display order.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  (BlockType IN ('text', 'latex')
                       AND (TextContent IS NULL
                            OR ContentImageId IS NOT NULL
                            OR FileKey IS NOT NULL
                            OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'image'
                          AND (TextContent IS NOT NULL
                               OR MediaUrl IS NOT NULL
                               OR (ContentImageId IS NULL
                                   AND FileKey IS NULL)
                               OR (ContentImageId IS NOT NULL
                                   AND FileKey IS NOT NULL)))
                      OR (BlockType = 'video'
                          AND (TextContent IS NOT NULL
                               OR ContentImageId IS NOT NULL
                               OR FileKey IS NOT NULL
                               OR NULLIF (LTRIM(RTRIM(MediaUrl)), N'') IS NULL)))
        THROW 50414, 'Invalid block content.', 1;
    /* Every image block must reference an image in the final list */
    IF EXISTS (SELECT 1
               FROM   @Blocks AS B
               WHERE  B.BlockType = 'image'
                      AND ((B.ContentImageId IS NOT NULL
                            AND NOT EXISTS (SELECT 1
                                            FROM   @Images AS I
                                            WHERE  I.ContentImageId = B.ContentImageId))
                           OR (B.FileKey IS NOT NULL
                               AND NOT EXISTS (SELECT 1
                                               FROM   @Images AS I
                                               WHERE  I.FileKey = B.FileKey))))
        THROW 50415, 'An image block references an unknown image.', 1;
    /* =============================================
       8. Update transaction
       ============================================= */
    DECLARE @ExistingQuestionId AS INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        /* Lock and verify the question */
        SELECT @ExistingQuestionId = Id
        FROM   dbo.Questions WITH (UPDLOCK, HOLDLOCK)
        WHERE  Id = @QuestionId;
        IF @ExistingQuestionId IS NULL
            THROW 50416, 'Question not found.', 1;
        /* =============================================
           9. Verify image ownership
           ============================================= */
        IF EXISTS (SELECT 1
                   FROM   @Images AS I
                   WHERE  I.ContentImageId IS NOT NULL
                          AND NOT EXISTS (SELECT 1
                                          FROM   dbo.ContentImages AS CI WITH (UPDLOCK, HOLDLOCK)
                                          WHERE  CI.Id = I.ContentImageId
                                                 AND CI.EntityTypeId = 1
                                                 AND CI.EntityId = @QuestionId))
            THROW 50417, 'An image does not belong to this question.', 1;
        /* =============================================
           10. Collect omitted images
           ============================================= */
        INSERT INTO @RemovedImages (
            Id,
            ImageUrl
        )
        SELECT CI.Id,
               CI.ImageUrl
        FROM   dbo.ContentImages AS CI
        WHERE  CI.EntityTypeId = 1
               AND CI.EntityId = @QuestionId
               AND NOT EXISTS (SELECT 1
                               FROM   @Images AS I
                               WHERE  I.ContentImageId = CI.Id);
        /* =============================================
           11. Delete old blocks
           ============================================= */
        DELETE dbo.ContentBlocks
        WHERE  EntityTypeId = 1
               AND EntityId = @QuestionId;
        /* =============================================
           12. Delete omitted images
           ============================================= */
        DELETE CI
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @RemovedImages AS R
               ON R.Id = CI.Id
        WHERE  CI.EntityTypeId = 1
               AND CI.EntityId = @QuestionId;
        /* =============================================
           12.5 Release filtered unique index
           ============================================= */
        UPDATE CI
        SET    ImageTypeId = I.ImageTypeId
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @Images AS I
               ON I.ContentImageId = CI.Id
        WHERE  CI.EntityTypeId = 1
               AND CI.EntityId = @QuestionId
               AND CI.ImageTypeId = 1
               AND I.ImageTypeId <> 1;
        /* =============================================
           13. Update existing images
           ============================================= */
        UPDATE CI
        SET    AltText      = I.AltText,
               DisplayOrder = I.DisplayOrder,
               ImageTypeId  = I.ImageTypeId
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @Images AS I
               ON I.ContentImageId = CI.Id
        WHERE  CI.EntityTypeId = 1
               AND CI.EntityId = @QuestionId;
        /* =============================================
           14. Map existing images
           ============================================= */
        INSERT INTO @ImageMap (
            ContentImageId,
            FileKey
        )
        SELECT ContentImageId,
               NULL
        FROM   @Images
        WHERE  ContentImageId IS NOT NULL;
        /* =============================================
           15. Insert new images
           ============================================= */
        MERGE INTO dbo.ContentImages
         AS Target
        USING (SELECT FileKey,
                      ImageUrl,
                      AltText,
                      DisplayOrder,
                      ImageTypeId
               FROM   @Images
               WHERE  ContentImageId IS NULL) AS Source ON 1 = 0
        WHEN NOT MATCHED THEN INSERT (
            ImageUrl,
            DisplayOrder,
            AltText,
            EntityTypeId,
            EntityId,
            ImageTypeId
        ) VALUES (Source.ImageUrl, Source.DisplayOrder, Source.AltText, 1, @QuestionId, Source.ImageTypeId)
        OUTPUT INSERTED.Id, Source.FileKey INTO @ImageMap (ContentImageId, FileKey);
        IF EXISTS (SELECT 1
                   FROM   @Blocks AS B
                          LEFT OUTER JOIN
                          @ImageMap AS M
                          ON (B.ContentImageId IS NOT NULL
                              AND M.ContentImageId = B.ContentImageId)
                             OR (B.FileKey IS NOT NULL
                                 AND M.FileKey = B.FileKey)
                   WHERE  B.BlockType = 'image'
                          AND M.ContentImageId IS NULL)
            THROW 50418, 'An image block could not be mapped to a content image.', 1;
        /* =============================================
           16. Update question information
           ============================================= */
        UPDATE dbo.Questions
        SET    TopicId           = @TopicId,
               QuestionText      = @QuestionText,
               Option1           = @Option1,
               Option2           = @Option2,
               Option3           = @Option3,
               Option4           = @Option4,
               CorrectOption     = @CorrectOption,
               DifficultyLevelId = @DifficultyLevelId,
               QuestionDesigner  = @QuestionDesigner,
               QuestionYear      = @QuestionYear,
               ReviewStatusId    = 1,
               ReviewNote        = NULL
        WHERE  Id = @QuestionId;
        /* =============================================
           17. Insert new blocks
           ============================================= */
        INSERT INTO dbo.ContentBlocks (
            EntityTypeId,
            EntityId,
            BlockType,
            DisplayOrder,
            TextContent,
            ContentImageId,
            MediaUrl
        )
        SELECT 1,
               @QuestionId,
               B.BlockType,
               B.DisplayOrder,
               B.TextContent,
               M.ContentImageId,
               B.MediaUrl
        FROM   @Blocks AS B
               LEFT OUTER JOIN
               @ImageMap AS M
               ON (B.ContentImageId IS NOT NULL
                   AND M.ContentImageId = B.ContentImageId)
                  OR (B.FileKey IS NOT NULL
                      AND M.FileKey = B.FileKey);
        /* =============================================
           18. Find URLs no longer referenced
           ============================================= */
        INSERT INTO @RemovedImageUrls (
            ImageUrl
        )
        SELECT DISTINCT R.ImageUrl
        FROM   @RemovedImages AS R
        WHERE  NOT EXISTS (SELECT 1
                           FROM   dbo.ContentImages AS CI WITH (UPDLOCK, HOLDLOCK)
                           WHERE  CI.ImageUrl = R.ImageUrl);
        COMMIT TRANSACTION;
        /* =============================================
           19. Return results
           ============================================= */
        SELECT @QuestionId AS EntityId;
        SELECT   ImageUrl
        FROM     @RemovedImageUrls
        ORDER BY ImageUrl;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


GO
CREATE OR ALTER PROCEDURE dbo.sp_UpdateDetailedAnswerWithBlocks
    @DetailedAnswerId INT,
    @AnswerText NVARCHAR (MAX)=NULL,
    @AnswerAuthor NVARCHAR (100)=NULL,
    @AnswerYear INT=NULL,
    @ImagesJson NVARCHAR (MAX),
    @BlocksJson NVARCHAR (MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    /* =============================================
       1. Validate detailed answer data
       ============================================= */
    IF @DetailedAnswerId <= 0
        THROW 50501, 'Invalid detailed answer ID.', 1;
    IF LEN(@AnswerAuthor) > 100
        THROW 50502, 'Answer author is too long.', 1;
    /* =============================================
       2. Validate JSON arrays
       ============================================= */
    IF ISJSON(@ImagesJson) <> 1
       OR LEFT(LTRIM(@ImagesJson), 1) <> N'['
        THROW 50503, 'ImagesJson must be a valid JSON array.', 1;
    IF ISJSON(@BlocksJson) <> 1
       OR LEFT(LTRIM(@BlocksJson), 1) <> N'['
        THROW 50504, 'BlocksJson must be a valid JSON array.', 1;
    /* =============================================
       3. Prepare temporary data
       ============================================= */
    DECLARE @Images TABLE (
        ContentImageId INT            NULL,
        FileKey        NVARCHAR (100) NULL,
        ImageUrl       NVARCHAR (500) NULL,
        AltText        NVARCHAR (200) NULL,
        DisplayOrder   INT            NOT NULL,
        ImageTypeId    INT            NOT NULL);
    DECLARE @Blocks TABLE (
        BlockType      NVARCHAR (20)  NOT NULL,
        DisplayOrder   INT            NOT NULL,
        TextContent    NVARCHAR (MAX) NULL,
        ContentImageId INT            NULL,
        FileKey        NVARCHAR (100) NULL,
        MediaUrl       NVARCHAR (MAX) NULL);
    DECLARE @ImageMap TABLE (
        ContentImageId INT            NOT NULL,
        FileKey        NVARCHAR (100) NULL);
    DECLARE @RemovedImages TABLE (
        Id       INT            PRIMARY KEY,
        ImageUrl NVARCHAR (500) NOT NULL);
    DECLARE @RemovedImageUrls TABLE (
        ImageUrl NVARCHAR (500) NOT NULL);
    /* =============================================
       4. Read images JSON
       ============================================= */
    INSERT INTO @Images (
        ContentImageId,
        FileKey,
        ImageUrl,
        AltText,
        DisplayOrder,
        ImageTypeId
    )
    SELECT ContentImageId,
           FileKey,
           ImageUrl,
           AltText,
           DisplayOrder,
           ISNULL(ImageTypeId, 6)
    FROM   OPENJSON (@ImagesJson) WITH (ContentImageId INT '$.contentImageId', FileKey NVARCHAR (100) '$.fileKey', ImageUrl NVARCHAR (500) '$.imageUrl', AltText NVARCHAR (200) '$.altText', DisplayOrder INT '$.displayOrder', ImageTypeId INT '$.imageTypeId');
    /* =============================================
       5. Read blocks JSON
       ============================================= */
    INSERT INTO @Blocks (
        BlockType,
        DisplayOrder,
        TextContent,
        ContentImageId,
        FileKey,
        MediaUrl
    )
    SELECT BlockType,
           DisplayOrder,
           TextContent,
           ContentImageId,
           FileKey,
           MediaUrl
    FROM   OPENJSON (@BlocksJson) WITH (BlockType NVARCHAR (20) '$.blockType', DisplayOrder INT '$.displayOrder', TextContent NVARCHAR (MAX) '$.textContent', ContentImageId INT '$.contentImageId', FileKey NVARCHAR (100) '$.fileKey', MediaUrl NVARCHAR (MAX) '$.mediaUrl');
    /* =============================================
       6. Validate answer content
       ============================================= */
    IF NULLIF (LTRIM(RTRIM(@AnswerText)), N'') IS NULL
       AND NOT EXISTS (SELECT 1
                       FROM   @Blocks)
        THROW 50505, 'Answer text or at least one block is required.', 1;
    /* =============================================
       7. Validate images
       ============================================= */
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  DisplayOrder < 0
                      OR ImageTypeId NOT BETWEEN 1 AND 6)
        THROW 50506, 'Invalid image display order or image type.', 1;
    IF EXISTS (SELECT   ContentImageId
               FROM     @Images
               WHERE    ContentImageId IS NOT NULL
               GROUP BY ContentImageId
               HAVING   COUNT(*) > 1)
        THROW 50507, 'Duplicate ContentImageId.', 1;
    IF EXISTS (SELECT   FileKey
               FROM     @Images
               WHERE    FileKey IS NOT NULL
               GROUP BY FileKey
               HAVING   COUNT(*) > 1)
        THROW 50508, 'Duplicate image FileKey.', 1;
    IF EXISTS (SELECT 1
               FROM   @Images
               WHERE  (ContentImageId IS NOT NULL
                       AND (FileKey IS NOT NULL
                            OR ImageUrl IS NOT NULL))
                      OR (ContentImageId IS NULL
                          AND (NULLIF (LTRIM(RTRIM(FileKey)), N'') IS NULL
                               OR NULLIF (LTRIM(RTRIM(ImageUrl)), N'') IS NULL)))
        THROW 50509, 'Invalid existing or new image data.', 1;
    IF (SELECT COUNT(*)
        FROM   @Images
        WHERE  ImageTypeId = 1) > 1
        THROW 50510, 'Only one full-page image is allowed.', 1;
    /* =============================================
       8. Validate blocks
       ============================================= */
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  DisplayOrder < 0
                      OR BlockType NOT IN ('text', 'image', 'latex', 'video'))
        THROW 50511, 'Invalid block type or display order.', 1;
    IF EXISTS (SELECT 1
               FROM   @Blocks
               WHERE  (BlockType IN ('text', 'latex')
                       AND (TextContent IS NULL
                            OR ContentImageId IS NOT NULL
                            OR FileKey IS NOT NULL
                            OR MediaUrl IS NOT NULL))
                      OR (BlockType = 'image'
                          AND (TextContent IS NOT NULL
                               OR MediaUrl IS NOT NULL
                               OR (ContentImageId IS NULL
                                   AND FileKey IS NULL)
                               OR (ContentImageId IS NOT NULL
                                   AND FileKey IS NOT NULL)))
                      OR (BlockType = 'video'
                          AND (TextContent IS NOT NULL
                               OR ContentImageId IS NOT NULL
                               OR FileKey IS NOT NULL
                               OR NULLIF (LTRIM(RTRIM(MediaUrl)), N'') IS NULL)))
        THROW 50512, 'Invalid block content.', 1;
    /* Every image block must reference an image in the final list */
    IF EXISTS (SELECT 1
               FROM   @Blocks AS B
               WHERE  B.BlockType = 'image'
                      AND ((B.ContentImageId IS NOT NULL
                            AND NOT EXISTS (SELECT 1
                                            FROM   @Images AS I
                                            WHERE  I.ContentImageId = B.ContentImageId))
                           OR (B.FileKey IS NOT NULL
                               AND NOT EXISTS (SELECT 1
                                               FROM   @Images AS I
                                               WHERE  I.FileKey = B.FileKey))))
        THROW 50513, 'An image block references an unknown image.', 1;
    /* =============================================
       9. Update transaction
       ============================================= */
    DECLARE @ExistingDetailedAnswerId AS INT;
    BEGIN TRY
        BEGIN TRANSACTION;
        /* Lock and verify the detailed answer */
        SELECT @ExistingDetailedAnswerId = Id
        FROM   dbo.DetailedAnswers WITH (UPDLOCK, HOLDLOCK)
        WHERE  Id = @DetailedAnswerId;
        IF @ExistingDetailedAnswerId IS NULL
            THROW 50514, 'Detailed answer not found.', 1;
        /* =============================================
           10. Verify image ownership
           ============================================= */
        IF EXISTS (SELECT 1
                   FROM   @Images AS I
                   WHERE  I.ContentImageId IS NOT NULL
                          AND NOT EXISTS (SELECT 1
                                          FROM   dbo.ContentImages AS CI WITH (UPDLOCK, HOLDLOCK)
                                          WHERE  CI.Id = I.ContentImageId
                                                 AND CI.EntityTypeId = 2
                                                 AND CI.EntityId = @DetailedAnswerId))
            THROW 50515, 'An image does not belong to this detailed answer.', 1;
        /* =============================================
           11. Collect omitted images
           ============================================= */
        INSERT INTO @RemovedImages (
            Id,
            ImageUrl
        )
        SELECT CI.Id,
               CI.ImageUrl
        FROM   dbo.ContentImages AS CI
        WHERE  CI.EntityTypeId = 2
               AND CI.EntityId = @DetailedAnswerId
               AND NOT EXISTS (SELECT 1
                               FROM   @Images AS I
                               WHERE  I.ContentImageId = CI.Id);
        /* =============================================
           12. Delete old blocks
           ============================================= */
        DELETE dbo.ContentBlocks
        WHERE  EntityTypeId = 2
               AND EntityId = @DetailedAnswerId;
        /* =============================================
           13. Delete omitted images
           ============================================= */
        DELETE CI
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @RemovedImages AS R
               ON R.Id = CI.Id
        WHERE  CI.EntityTypeId = 2
               AND CI.EntityId = @DetailedAnswerId;
        /* =============================================
           14. Release filtered unique index
           ============================================= */
        UPDATE CI
        SET    ImageTypeId = I.ImageTypeId
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @Images AS I
               ON I.ContentImageId = CI.Id
        WHERE  CI.EntityTypeId = 2
               AND CI.EntityId = @DetailedAnswerId
               AND CI.ImageTypeId = 1
               AND I.ImageTypeId <> 1;
        /* =============================================
           15. Update existing images
           ============================================= */
        UPDATE CI
        SET    AltText      = I.AltText,
               DisplayOrder = I.DisplayOrder,
               ImageTypeId  = I.ImageTypeId
        FROM   dbo.ContentImages AS CI
               INNER JOIN
               @Images AS I
               ON I.ContentImageId = CI.Id
        WHERE  CI.EntityTypeId = 2
               AND CI.EntityId = @DetailedAnswerId;
        /* =============================================
           16. Map existing images
           ============================================= */
        INSERT INTO @ImageMap (
            ContentImageId,
            FileKey
        )
        SELECT ContentImageId,
               NULL
        FROM   @Images
        WHERE  ContentImageId IS NOT NULL;
        /* =============================================
           17. Insert new images
           ============================================= */
        MERGE INTO dbo.ContentImages
         AS Target
        USING (SELECT FileKey,
                      ImageUrl,
                      AltText,
                      DisplayOrder,
                      ImageTypeId
               FROM   @Images
               WHERE  ContentImageId IS NULL) AS Source ON 1 = 0
        WHEN NOT MATCHED THEN INSERT (
            ImageUrl,
            DisplayOrder,
            AltText,
            EntityTypeId,
            EntityId,
            ImageTypeId
        ) VALUES (Source.ImageUrl, Source.DisplayOrder, Source.AltText, 2, @DetailedAnswerId, Source.ImageTypeId)
        OUTPUT INSERTED.Id, Source.FileKey INTO @ImageMap (ContentImageId, FileKey);
        /* Every image block must be mapped successfully */
        IF EXISTS (SELECT 1
                   FROM   @Blocks AS B
                          LEFT OUTER JOIN
                          @ImageMap AS M
                          ON (B.ContentImageId IS NOT NULL
                              AND M.ContentImageId = B.ContentImageId)
                             OR (B.FileKey IS NOT NULL
                                 AND M.FileKey = B.FileKey)
                   WHERE  B.BlockType = 'image'
                          AND M.ContentImageId IS NULL)
            THROW 50516, 'An image block could not be mapped to a content image.', 1;
        /* =============================================
           18. Update detailed answer information
           ============================================= */
        UPDATE dbo.DetailedAnswers
        SET    AnswerText     = @AnswerText,
               AnswerAuthor   = @AnswerAuthor,
               AnswerYear     = @AnswerYear,
               ReviewStatusId = 1,
               ReviewNote     = NULL
        WHERE  Id = @DetailedAnswerId;
        /* =============================================
           19. Insert new blocks
           ============================================= */
        INSERT INTO dbo.ContentBlocks (
            EntityTypeId,
            EntityId,
            BlockType,
            DisplayOrder,
            TextContent,
            ContentImageId,
            MediaUrl
        )
        SELECT 2,
               @DetailedAnswerId,
               B.BlockType,
               B.DisplayOrder,
               B.TextContent,
               M.ContentImageId,
               B.MediaUrl
        FROM   @Blocks AS B
               LEFT OUTER JOIN
               @ImageMap AS M
               ON (B.ContentImageId IS NOT NULL
                   AND M.ContentImageId = B.ContentImageId)
                  OR (B.FileKey IS NOT NULL
                      AND M.FileKey = B.FileKey);
        /* =============================================
           20. Find URLs no longer referenced
           ============================================= */
        INSERT INTO @RemovedImageUrls (
            ImageUrl
        )
        SELECT DISTINCT R.ImageUrl
        FROM   @RemovedImages AS R
        WHERE  NOT EXISTS (SELECT 1
                           FROM   dbo.ContentImages AS CI WITH (UPDLOCK, HOLDLOCK)
                           WHERE  CI.ImageUrl = R.ImageUrl);
        /* =============================================
           21. Commit transaction
           ============================================= */
        COMMIT TRANSACTION;
        /* =============================================
           22. Return results
           ============================================= */
        SELECT @DetailedAnswerId AS EntityId;
        SELECT   ImageUrl
        FROM     @RemovedImageUrls
        ORDER BY ImageUrl;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


GO
CREATE OR ALTER PROCEDURE dbo.sp_UpdateContentReviewStatus
    @EntityTypeId TINYINT,
    @EntityId INT,
    @ReviewStatusId TINYINT,
    @ReviewNote NVARCHAR (1000)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    -- Validate entity type
    IF @EntityTypeId IS NULL
       OR @EntityTypeId NOT IN (1, 2, 3)
        THROW 50401, 'Invalid entity type.', 1;
    -- Validate entity ID
    IF @EntityId IS NULL
       OR @EntityId <= 0
        THROW 50402, 'Invalid entity ID.', 1;
    -- Validate review status
    IF @ReviewStatusId IS NULL
       OR @ReviewStatusId NOT IN (1, 2, 3)
        THROW 50403, 'Invalid review status.', 1;
    -- Questions
    IF @EntityTypeId = 1
        BEGIN
            UPDATE dbo.Questions
            SET    ReviewStatusId = @ReviewStatusId,
                   ReviewNote     = CASE WHEN @ReviewStatusId = 3 THEN @ReviewNote ELSE NULL END
            WHERE  Id = @EntityId;
        END
    ELSE
        -- DetailedAnswers
        IF @EntityTypeId = 2
            BEGIN
                UPDATE dbo.DetailedAnswers
                SET    ReviewStatusId = @ReviewStatusId,
                       ReviewNote     = CASE WHEN @ReviewStatusId = 3 THEN @ReviewNote ELSE NULL END
                WHERE  Id = @EntityId;
            END
        ELSE
            -- EducationContents
            IF @EntityTypeId = 3
                BEGIN
                    UPDATE dbo.EducationContents
                    SET    ReviewStatusId = @ReviewStatusId,
                           ReviewNote     = CASE WHEN @ReviewStatusId = 3 THEN @ReviewNote ELSE NULL END
                    WHERE  Id = @EntityId;
                END
    IF @@ROWCOUNT = 0
        THROW 50404, 'Content not found.', 1;
END


GO
CREATE OR ALTER PROCEDURE dbo.sp_GetEducationContentsGrid
    @Page INT=1,
    @PageSize INT=20,
    @Search NVARCHAR (200)=NULL,
    @PackageName NVARCHAR (400)=NULL,
    @TopicTitle NVARCHAR (400)=NULL,
    @Title NVARCHAR (400)=NULL,
    @TeacherName NVARCHAR (200)=NULL,
    @CreatedFrom DATETIME2=NULL,
    @CreatedTo DATETIME2=NULL,
    @ReviewStatusId TINYINT=0,
    @SortBy NVARCHAR (50)=N'createdAt',
    @SortDirection NVARCHAR (4)=N'DESC'
AS
BEGIN
    SET NOCOUNT ON;
    --------------------------------------------------
    -- 1. Validate and normalize parameters
    --------------------------------------------------
    IF @Page IS NULL
       OR @Page < 1
        SET @Page = 1;
    IF @PageSize IS NULL
       OR @PageSize < 1
        SET @PageSize = 20;
    IF @PageSize > 100
        SET @PageSize = 100;
    SET @Search = NULLIF (LTRIM(RTRIM(@Search)), N'');
    SET @PackageName = NULLIF (LTRIM(RTRIM(@PackageName)), N'');
    SET @TopicTitle = NULLIF (LTRIM(RTRIM(@TopicTitle)), N'');
    SET @Title = NULLIF (LTRIM(RTRIM(@Title)), N'');
    SET @TeacherName = NULLIF (LTRIM(RTRIM(@TeacherName)), N'');
    SET @SortBy = LOWER(LTRIM(RTRIM(ISNULL(@SortBy, N''))));
    SET @SortDirection = UPPER(LTRIM(RTRIM(ISNULL(@SortDirection, N''))));
    IF @SortBy NOT IN (N'packagename', N'topictitle', N'title', N'teachername', N'createdat')
        SET @SortBy = N'createdat';
    IF @SortDirection NOT IN (N'ASC', N'DESC')
        SET @SortDirection = N'DESC';
    --------------------------------------------------
    -- 2. Build unique EducationContent / Package pairs
    --------------------------------------------------
    SELECT DISTINCT ec.Id AS EducationContentId,
                    pc.PackageId,
                    ec.TopicId
    INTO   #GridBase
    FROM   dbo.EducationContents AS ec
           INNER JOIN
           dbo.CourseTopics AS ct
           ON ct.TopicId = ec.TopicId
           INNER JOIN
           dbo.PackageCourses AS pc
           ON pc.CourseId = ct.CourseId;
    --------------------------------------------------
    -- 3. Build filtered grid
    --------------------------------------------------
    SELECT gb.EducationContentId,
           gb.PackageId,
           gb.TopicId,
           p.Title AS PackageName,
           t.Title AS TopicTitle,
           ec.Title,
           ec.TeacherName,
           ec.ContentText AS ContentSummary,
           CAST (N'نامشخص' AS NVARCHAR (200)) AS CreatedByName,
           ec.CreatedAt,
           ec.ContentCode,
           ec.ReviewStatusId,
           ec.ReviewNote
    INTO   #FilteredGrid
    FROM   #GridBase AS gb
           INNER JOIN
           dbo.EducationContents AS ec
           ON ec.Id = gb.EducationContentId
           INNER JOIN
           dbo.Topics AS t
           ON t.Id = gb.TopicId
           INNER JOIN
           dbo.Packages AS p
           ON p.Id = gb.PackageId
    WHERE  (@Search IS NULL
            OR CHARINDEX(@Search, p.Title) > 0
            OR CHARINDEX(@Search, t.Title) > 0
            OR CHARINDEX(@Search, ec.Title) > 0
            OR CHARINDEX(@Search, ISNULL(ec.TeacherName, N'')) > 0
            OR CHARINDEX(@Search, ISNULL(ec.ContentText, N'')) > 0
            OR CHARINDEX(@Search, ec.ContentCode) > 0)
           AND (@PackageName IS NULL
                OR CHARINDEX(@PackageName, p.Title) > 0)
           AND (@TopicTitle IS NULL
                OR CHARINDEX(@TopicTitle, t.Title) > 0)
           AND (@Title IS NULL
                OR CHARINDEX(@Title, ec.Title) > 0)
           AND (@TeacherName IS NULL
                OR CHARINDEX(@TeacherName, ISNULL(ec.TeacherName, N'')) > 0)
           AND (@CreatedFrom IS NULL
                OR ec.CreatedAt >= CONVERT (DATE, @CreatedFrom))
           AND (@CreatedTo IS NULL
                OR ec.CreatedAt < DATEADD(DAY, 1, CONVERT (DATE, @CreatedTo)))
           AND (@ReviewStatusId = 0
                OR ec.ReviewStatusId = @ReviewStatusId);
    --------------------------------------------------
    -- 4. Return total filtered count
    --------------------------------------------------
    SELECT COUNT(*) AS TotalCount
    FROM   #FilteredGrid;
    --------------------------------------------------
    -- 5. Return requested page
    --------------------------------------------------
    DECLARE @Offset AS BIGINT = (CONVERT (BIGINT, @Page) - 1) * @PageSize;
    SELECT   EducationContentId,
             PackageId,
             TopicId,
             PackageName,
             TopicTitle,
             Title,
             TeacherName,
             ContentSummary,
             CreatedByName,
             CreatedAt,
             ContentCode,
             ReviewStatusId,
             ReviewNote
    FROM     #FilteredGrid
    ORDER BY CASE WHEN @SortBy = N'packagename'
                       AND @SortDirection = N'ASC' THEN PackageName END ASC, CASE WHEN @SortBy = N'packagename'
                                                                                       AND @SortDirection = N'DESC' THEN PackageName END DESC, CASE WHEN @SortBy = N'topictitle'
                                                                                                                                                         AND @SortDirection = N'ASC' THEN TopicTitle END ASC, CASE WHEN @SortBy = N'topictitle'
                                                                                                                                                                                                                        AND @SortDirection = N'DESC' THEN TopicTitle END DESC, CASE WHEN @SortBy = N'title'
                                                                                                                                                                                                                                                                                         AND @SortDirection = N'ASC' THEN Title END ASC, CASE WHEN @SortBy = N'title'
                                                                                                                                                                                                                                                                                                                                                   AND @SortDirection = N'DESC' THEN Title END DESC, CASE WHEN @SortBy = N'teachername'
                                                                                                                                                                                                                                                                                                                                                                                                               AND @SortDirection = N'ASC' THEN TeacherName END ASC, CASE WHEN @SortBy = N'teachername'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                               AND @SortDirection = N'DESC' THEN TeacherName END DESC, CASE WHEN @SortBy = N'createdat'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 AND @SortDirection = N'ASC' THEN CreatedAt END ASC, CASE WHEN @SortBy = N'createdat'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               AND @SortDirection = N'DESC' THEN CreatedAt END DESC, EducationContentId ASC, PackageId ASC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
    --------------------------------------------------
    -- 6. Cleanup
    --------------------------------------------------
    DROP TABLE #FilteredGrid;
    DROP TABLE #GridBase;
END


GO
CREATE OR ALTER PROCEDURE dbo.sp_GetQuestionsGrid
    @Page INT=1,
    @PageSize INT=20,
    @Search NVARCHAR (200)=NULL,
    @PackageName NVARCHAR (400)=NULL,
    @TopicTitle NVARCHAR (400)=NULL,
    @QuestionText NVARCHAR (400)=NULL,
    @QuestionDesigner NVARCHAR (200)=NULL,
    @DifficultyLevelId INT=NULL,
    @QuestionYear INT=NULL,
    @CreatedFrom DATETIME2=NULL,
    @CreatedTo DATETIME2=NULL,
    @ReviewStatusId TINYINT=0,
    @SortBy NVARCHAR (50)=N'createdAt',
    @SortDirection NVARCHAR (4)=N'DESC'
AS
BEGIN
    SET NOCOUNT ON;
    --------------------------------------------------
    -- 1. Validate and normalize parameters
    --------------------------------------------------
    IF @Page IS NULL
       OR @Page < 1
        SET @Page = 1;
    IF @PageSize IS NULL
       OR @PageSize < 1
        SET @PageSize = 20;
    IF @PageSize > 100
        SET @PageSize = 100;
    SET @Search = NULLIF (LTRIM(RTRIM(@Search)), N'');
    SET @PackageName = NULLIF (LTRIM(RTRIM(@PackageName)), N'');
    SET @TopicTitle = NULLIF (LTRIM(RTRIM(@TopicTitle)), N'');
    SET @QuestionText = NULLIF (LTRIM(RTRIM(@QuestionText)), N'');
    SET @QuestionDesigner = NULLIF (LTRIM(RTRIM(@QuestionDesigner)), N'');
    SET @SortBy = LOWER(LTRIM(RTRIM(ISNULL(@SortBy, N''))));
    SET @SortDirection = UPPER(LTRIM(RTRIM(ISNULL(@SortDirection, N''))));
    IF @SortBy NOT IN (N'packagename', N'topictitle', N'questiontext', N'questiondesigner', N'questionyear', N'difficultylevel', N'answercount', N'createdat')
        SET @SortBy = N'createdat';
    IF @SortDirection NOT IN (N'ASC', N'DESC')
        SET @SortDirection = N'DESC';
    --------------------------------------------------
    -- 2. Find unique Question-Package relationships
    --------------------------------------------------
    SELECT DISTINCT q.Id AS QuestionId,
                    p.Id AS PackageId
    INTO   #QuestionPackagePairs
    FROM   dbo.Questions AS q
           INNER JOIN
           dbo.Topics AS t
           ON t.Id = q.TopicId
           INNER JOIN
           dbo.CourseTopics AS ct
           ON ct.TopicId = t.Id
           INNER JOIN
           dbo.Courses AS c
           ON c.Id = ct.CourseId
           INNER JOIN
           dbo.PackageCourses AS pc
           ON pc.CourseId = c.Id
           INNER JOIN
           dbo.Packages AS p
           ON p.Id = pc.PackageId
    OPTION (RECOMPILE);
    --------------------------------------------------
    -- 3. Build filtered rows
    --    Detailed answer count is NOT calculated here
    --------------------------------------------------
    SELECT q.Id AS QuestionId,
           p.Id AS PackageId,
           p.Title AS PackageName,
           t.Id AS TopicId,
           t.Title AS TopicTitle,
           q.QuestionText,
           q.QuestionDesigner,
           q.QuestionYear,
           q.DifficultyLevelId,
           dl.Name AS DifficultyLevelName,
           dl.NameEn AS DifficultyLevelNameEn,
           CONVERT (INT, 0) AS DetailedAnswerCount,
           q.CreatedAt,
           q.ContentCode,
           q.ReviewStatusId,
           q.ReviewNote
    INTO   #QuestionGrid
    FROM   #QuestionPackagePairs AS pairs
           INNER JOIN
           dbo.Questions AS q
           ON q.Id = pairs.QuestionId
           INNER JOIN
           dbo.Packages AS p
           ON p.Id = pairs.PackageId
           INNER JOIN
           dbo.Topics AS t
           ON t.Id = q.TopicId
           INNER JOIN
           dbo.DifficultyLevels AS dl
           ON dl.Id = q.DifficultyLevelId
    WHERE  (@Search IS NULL
            OR q.QuestionText LIKE N'%' + @Search + N'%'
            OR q.Option1 LIKE N'%' + @Search + N'%'
            OR q.Option2 LIKE N'%' + @Search + N'%'
            OR q.Option3 LIKE N'%' + @Search + N'%'
            OR q.Option4 LIKE N'%' + @Search + N'%'
            OR q.QuestionDesigner LIKE N'%' + @Search + N'%'
            OR q.SourceCode LIKE N'%' + @Search + N'%'
            OR t.Title LIKE N'%' + @Search + N'%'
            OR p.Title LIKE N'%' + @Search + N'%'
            OR dl.Name LIKE N'%' + @Search + N'%'
            OR dl.NameEn LIKE N'%' + @Search + N'%'
            OR CONVERT (NVARCHAR (20), q.QuestionYear) LIKE N'%' + @Search + N'%'
            OR q.ContentCode LIKE N'%' + @Search + N'%')
           AND (@PackageName IS NULL
                OR p.Title LIKE N'%' + @PackageName + N'%')
           AND (@TopicTitle IS NULL
                OR t.Title LIKE N'%' + @TopicTitle + N'%')
           AND (@QuestionText IS NULL
                OR q.QuestionText LIKE N'%' + @QuestionText + N'%')
           AND (@QuestionDesigner IS NULL
                OR q.QuestionDesigner LIKE N'%' + @QuestionDesigner + N'%')
           AND (@DifficultyLevelId IS NULL
                OR q.DifficultyLevelId = @DifficultyLevelId)
           AND (@QuestionYear IS NULL
                OR q.QuestionYear = @QuestionYear)
           AND (@CreatedFrom IS NULL
                OR q.CreatedAt >= @CreatedFrom)
           AND (@CreatedTo IS NULL
                OR q.CreatedAt <= @CreatedTo)
           AND (@ReviewStatusId = 0
                OR q.ReviewStatusId = @ReviewStatusId)
    OPTION (RECOMPILE);
    --------------------------------------------------
    -- 4. Return total count
    --------------------------------------------------
    SELECT COUNT(*) AS TotalCount
    FROM   #QuestionGrid;
    --------------------------------------------------
    -- 5. Calculate answer counts only when needed
    --    for sorting by answerCount
    --------------------------------------------------
    IF @SortBy = N'answercount'
        BEGIN
            UPDATE g
            SET    g.DetailedAnswerCount = ISNULL(a.AnswerCount, 0)
            FROM   #QuestionGrid AS g
                   LEFT OUTER JOIN
                   (SELECT   da.QuestionId,
                             COUNT(*) AS AnswerCount
                    FROM     dbo.DetailedAnswers AS da
                             INNER JOIN
                             (SELECT DISTINCT QuestionId
                              FROM   #QuestionGrid) AS q
                             ON q.QuestionId = da.QuestionId
                    GROUP BY da.QuestionId) AS a
                   ON a.QuestionId = g.QuestionId;
        END; --------------------------------------------------
    -- 6. Paginate first, then calculate answer counts
    --    only for the selected page
    --------------------------------------------------
    WITH     OrderedRows
    AS       (SELECT g.*,
                     ROW_NUMBER() OVER (ORDER BY CASE WHEN @SortBy = N'packagename'
                                                           AND @SortDirection = N'ASC' THEN g.PackageName END ASC, CASE WHEN @SortBy = N'packagename'
                                                                                                                             AND @SortDirection = N'DESC' THEN g.PackageName END DESC, CASE WHEN @SortBy = N'topictitle'
                                                                                                                                                                                                 AND @SortDirection = N'ASC' THEN g.TopicTitle END ASC, CASE WHEN @SortBy = N'topictitle'
                                                                                                                                                                                                                                                                  AND @SortDirection = N'DESC' THEN g.TopicTitle END DESC, CASE WHEN @SortBy = N'questiontext'
                                                                                                                                                                                                                                                                                                                                     AND @SortDirection = N'ASC' THEN CONVERT (NVARCHAR (4000), g.QuestionText) END ASC, CASE WHEN @SortBy = N'questiontext'
                                                                                                                                                                                                                                                                                                                                                                                                                                   AND @SortDirection = N'DESC' THEN CONVERT (NVARCHAR (4000), g.QuestionText) END DESC, CASE WHEN @SortBy = N'questiondesigner'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   AND @SortDirection = N'ASC' THEN g.QuestionDesigner END ASC, CASE WHEN @SortBy = N'questiondesigner'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          AND @SortDirection = N'DESC' THEN g.QuestionDesigner END DESC, CASE WHEN @SortBy = N'difficultylevel'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   AND @SortDirection = N'ASC' THEN g.DifficultyLevelName END ASC, CASE WHEN @SortBy = N'difficultylevel'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             AND @SortDirection = N'DESC' THEN g.DifficultyLevelName END DESC, CASE WHEN @SortBy = N'questionyear'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         AND @SortDirection = N'ASC' THEN g.QuestionYear END ASC, CASE WHEN @SortBy = N'questionyear'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            AND @SortDirection = N'DESC' THEN g.QuestionYear END DESC, CASE WHEN @SortBy = N'answercount'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 AND @SortDirection = N'ASC' THEN g.DetailedAnswerCount END ASC, CASE WHEN @SortBy = N'answercount'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           AND @SortDirection = N'DESC' THEN g.DetailedAnswerCount END DESC, CASE WHEN @SortBy = N'createdat'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       AND @SortDirection = N'ASC' THEN g.CreatedAt END ASC, CASE WHEN @SortBy = N'createdat'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       AND @SortDirection = N'DESC' THEN g.CreatedAt END DESC, g.QuestionId ASC, g.PackageId ASC) AS RowNum
              FROM   #QuestionGrid AS g),
             PageRows
    AS       (SELECT *
              FROM   OrderedRows
              WHERE  RowNum BETWEEN ((CONVERT (BIGINT, @Page) - 1) * @PageSize) + 1 AND (CONVERT (BIGINT, @Page) * @PageSize))
    SELECT   pg.QuestionId,
             pg.PackageId,
             pg.PackageName,
             pg.TopicId,
             pg.TopicTitle,
             pg.QuestionText,
             pg.QuestionDesigner,
             pg.QuestionYear,
             pg.DifficultyLevelId,
             pg.DifficultyLevelName,
             pg.DifficultyLevelNameEn,
             CASE WHEN @SortBy = N'answercount' THEN pg.DetailedAnswerCount ELSE ISNULL(answerCounts.AnswerCount, 0) END AS DetailedAnswerCount,
             pg.CreatedAt,
             pg.ContentCode,
             pg.ReviewStatusId,
             pg.ReviewNote
    FROM     PageRows AS pg
             OUTER APPLY (SELECT COUNT(*) AS AnswerCount
                          FROM   dbo.DetailedAnswers AS da
                          WHERE  da.QuestionId = pg.QuestionId) AS answerCounts
    ORDER BY pg.RowNum;
    --------------------------------------------------
    -- 7. Cleanup
    --------------------------------------------------
    DROP TABLE #QuestionGrid;
    DROP TABLE #QuestionPackagePairs;
END


GO
CREATE OR ALTER PROCEDURE dbo.sp_GetDetailedAnswersGrid
    @Page INT=1,
    @PageSize INT=20,
    @Search NVARCHAR (200)=NULL,
    @PackageName NVARCHAR (400)=NULL,
    @TopicTitle NVARCHAR (400)=NULL,
    @QuestionText NVARCHAR (400)=NULL,
    @AnswerText NVARCHAR (400)=NULL,
    @AnswerAuthor NVARCHAR (200)=NULL,
    @AnswerYear INT=NULL,
    @CreatedFrom DATETIME2=NULL,
    @CreatedTo DATETIME2=NULL,
    @ReviewStatusId TINYINT=0,
    @SortBy NVARCHAR (50)=N'createdAt',
    @SortDirection NVARCHAR (4)=N'DESC'
AS
BEGIN
    SET NOCOUNT ON;
    --------------------------------------------------
    -- 1. Validate and normalize parameters
    --------------------------------------------------
    IF @Page IS NULL
       OR @Page < 1
        SET @Page = 1;
    IF @PageSize IS NULL
       OR @PageSize < 1
        SET @PageSize = 20;
    IF @PageSize > 100
        SET @PageSize = 100;
    SET @Search = NULLIF (LTRIM(RTRIM(@Search)), N'');
    SET @PackageName = NULLIF (LTRIM(RTRIM(@PackageName)), N'');
    SET @TopicTitle = NULLIF (LTRIM(RTRIM(@TopicTitle)), N'');
    SET @QuestionText = NULLIF (LTRIM(RTRIM(@QuestionText)), N'');
    SET @AnswerText = NULLIF (LTRIM(RTRIM(@AnswerText)), N'');
    SET @AnswerAuthor = NULLIF (LTRIM(RTRIM(@AnswerAuthor)), N'');
    SET @SortBy = LOWER(LTRIM(RTRIM(ISNULL(@SortBy, N''))));
    SET @SortDirection = UPPER(LTRIM(RTRIM(ISNULL(@SortDirection, N''))));
    IF @SortBy NOT IN (N'packagename', N'topictitle', N'questiontext', N'answertext', N'answerauthor', N'answeryear', N'createdat')
        SET @SortBy = N'createdat';
    IF @SortDirection NOT IN (N'ASC', N'DESC')
        SET @SortDirection = N'DESC';
    --------------------------------------------------
    -- 2. Build unique Answer-Package relationships
    --------------------------------------------------
    SELECT DISTINCT da.Id AS DetailedAnswerId,
                    p.Id AS PackageId
    INTO   #AnswerPackagePairs
    FROM   dbo.DetailedAnswers AS da
           INNER JOIN
           dbo.Questions AS q
           ON q.Id = da.QuestionId
           INNER JOIN
           dbo.Topics AS t
           ON t.Id = q.TopicId
           INNER JOIN
           dbo.CourseTopics AS ct
           ON ct.TopicId = t.Id
           INNER JOIN
           dbo.Courses AS c
           ON c.Id = ct.CourseId
           INNER JOIN
           dbo.PackageCourses AS pc
           ON pc.CourseId = c.Id
           INNER JOIN
           dbo.Packages AS p
           ON p.Id = pc.PackageId
    OPTION (RECOMPILE);
    --------------------------------------------------
    -- 3. Build filtered grid
    --------------------------------------------------
    SELECT da.Id AS DetailedAnswerId,
           da.QuestionId,
           p.Id AS PackageId,
           p.Title AS PackageName,
           t.Id AS TopicId,
           t.Title AS TopicTitle,
           q.QuestionText,
           da.AnswerText,
           da.AnswerAuthor,
           da.AnswerYear,
           da.SourceCode,
           da.CreatedAt,
           da.ContentCode,
           q.ContentCode AS QuestionContentCode,
           da.ReviewStatusId,
           da.ReviewNote
    INTO   #AnswerGrid
    FROM   #AnswerPackagePairs AS pairs
           INNER JOIN
           dbo.DetailedAnswers AS da
           ON da.Id = pairs.DetailedAnswerId
           INNER JOIN
           dbo.Questions AS q
           ON q.Id = da.QuestionId
           INNER JOIN
           dbo.Packages AS p
           ON p.Id = pairs.PackageId
           INNER JOIN
           dbo.Topics AS t
           ON t.Id = q.TopicId
    WHERE  (@Search IS NULL
            OR da.AnswerText LIKE N'%' + @Search + N'%'
            OR q.QuestionText LIKE N'%' + @Search + N'%'
            OR da.AnswerAuthor LIKE N'%' + @Search + N'%'
            OR da.SourceCode LIKE N'%' + @Search + N'%'
            OR t.Title LIKE N'%' + @Search + N'%'
            OR p.Title LIKE N'%' + @Search + N'%'
            OR CONVERT (NVARCHAR (20), da.AnswerYear) LIKE N'%' + @Search + N'%'
            OR da.ContentCode LIKE N'%' + @Search + N'%'
            OR q.ContentCode LIKE N'%' + @Search + N'%')
           AND (@PackageName IS NULL
                OR p.Title LIKE N'%' + @PackageName + N'%')
           AND (@TopicTitle IS NULL
                OR t.Title LIKE N'%' + @TopicTitle + N'%')
           AND (@QuestionText IS NULL
                OR q.QuestionText LIKE N'%' + @QuestionText + N'%')
           AND (@AnswerText IS NULL
                OR da.AnswerText LIKE N'%' + @AnswerText + N'%')
           AND (@AnswerAuthor IS NULL
                OR da.AnswerAuthor LIKE N'%' + @AnswerAuthor + N'%')
           AND (@AnswerYear IS NULL
                OR da.AnswerYear = @AnswerYear)
           AND (@CreatedFrom IS NULL
                OR da.CreatedAt >= @CreatedFrom)
           AND (@CreatedTo IS NULL
                OR da.CreatedAt < DATEADD(DAY, 1, CONVERT (DATE, @CreatedTo)))
           AND (@ReviewStatusId = 0
                OR da.ReviewStatusId = @ReviewStatusId)
    OPTION (RECOMPILE);
    --------------------------------------------------
    -- 4. Return total count
    --------------------------------------------------
    SELECT COUNT(*) AS TotalCount
    FROM   #AnswerGrid;
    --------------------------------------------------
    -- 5. Sort and paginate
    --------------------------------------------------
    WITH     OrderedRows
    AS       (SELECT g.*,
                     ROW_NUMBER() OVER (ORDER BY CASE WHEN @SortBy = N'packagename'
                                                           AND @SortDirection = N'ASC' THEN g.PackageName END ASC, CASE WHEN @SortBy = N'packagename'
                                                                                                                             AND @SortDirection = N'DESC' THEN g.PackageName END DESC, CASE WHEN @SortBy = N'topictitle'
                                                                                                                                                                                                 AND @SortDirection = N'ASC' THEN g.TopicTitle END ASC, CASE WHEN @SortBy = N'topictitle'
                                                                                                                                                                                                                                                                  AND @SortDirection = N'DESC' THEN g.TopicTitle END DESC, CASE WHEN @SortBy = N'questiontext'
                                                                                                                                                                                                                                                                                                                                     AND @SortDirection = N'ASC' THEN g.QuestionText END ASC, CASE WHEN @SortBy = N'questiontext'
                                                                                                                                                                                                                                                                                                                                                                                                        AND @SortDirection = N'DESC' THEN g.QuestionText END DESC, CASE WHEN @SortBy = N'answertext'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                             AND @SortDirection = N'ASC' THEN g.AnswerText END ASC, CASE WHEN @SortBy = N'answertext'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              AND @SortDirection = N'DESC' THEN g.AnswerText END DESC, CASE WHEN @SortBy = N'answerauthor'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 AND @SortDirection = N'ASC' THEN g.AnswerAuthor END ASC, CASE WHEN @SortBy = N'answerauthor'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    AND @SortDirection = N'DESC' THEN g.AnswerAuthor END DESC, CASE WHEN @SortBy = N'answeryear'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         AND @SortDirection = N'ASC' THEN g.AnswerYear END ASC, CASE WHEN @SortBy = N'answeryear'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          AND @SortDirection = N'DESC' THEN g.AnswerYear END DESC, CASE WHEN @SortBy = N'createdat'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             AND @SortDirection = N'ASC' THEN g.CreatedAt END ASC, CASE WHEN @SortBy = N'createdat'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             AND @SortDirection = N'DESC' THEN g.CreatedAt END DESC, g.DetailedAnswerId ASC, g.PackageId ASC) AS RowNum
              FROM   #AnswerGrid AS g)
    SELECT   DetailedAnswerId,
             QuestionId,
             PackageId,
             PackageName,
             TopicId,
             TopicTitle,
             QuestionText,
             AnswerText,
             AnswerAuthor,
             AnswerYear,
             SourceCode,
             CreatedAt,
             ContentCode,
             QuestionContentCode,
             ReviewStatusId,
             ReviewNote
    FROM     OrderedRows
    WHERE    RowNum BETWEEN ((@Page - 1) * @PageSize) + 1 AND (@Page * @PageSize)
    ORDER BY RowNum;
    --------------------------------------------------
    -- 6. Cleanup
    --------------------------------------------------
    DROP TABLE IF EXISTS #AnswerGrid;
    DROP TABLE IF EXISTS #AnswerPackagePairs;
END


GO
-- =============================================
-- 3. Seed Data
-- =============================================
-- Seed Difficulty Levels
INSERT  INTO DifficultyLevels (
    Name,
    NameEn
)
VALUES                        (N'آسان', 'Easy'),
                              (N'متوسط', 'Medium'),
                              (N'سخت', 'Hard');


GO
-- Seed Educational Levels
INSERT  INTO EducationalLevels (
    Name,
    Description
)
VALUES                         (N'پایه ششم', N'توضیحات مربوط به پایه ششم'),
                               (N'پایه هفتم', N'توضیحات مربوط به پایه هفتم'),
                               (N'دوازدهم تجربی', N'پکیج جامع سال دوازدهم تجربی');


GO
-- Seed Packages
INSERT  INTO Packages (
    Title,
    Description,
    Price,
    Category
)
VALUES                (N'پکیج جامع دوازدهم تجربی کنکور', N'پکیج کامل دروس اختصاصی کنکور تجربی', 1200000, 'Grade12Tajrobi'),
                      (N'پکیج جامع دوازدهم ریاضی کنکور', N'پکیج کامل دروس اختصاصی کنکور ریاضی', 1200000, 'Grade12Math'),
                      (N'پکیج جامع پایه ششم', N'پکیج کامل دروس هوش و استعداد ششم', 500000, 'Grade6');


GO
-- Seed Courses
INSERT  INTO Courses (
    Title,
    Description
)
VALUES               (N'فیزیک ۳ دوازدهم تجربی', N'درس فیزیک پایه دوازدهم رشته تجربی'),
                     (N'فیزیک ۳ دوازدهم ریاضی', N'درس فیزیک پایه دوازدهم رشته ریاضی'),
                     (N'هوش و استعداد ششم', N'درس هوش و استعداد تحلیلی پایه ششم');


GO
-- Seed PackageCourses
DECLARE @PkgTajrobi AS INT = (SELECT Id
                              FROM   Packages
                              WHERE  Category = 'Grade12Tajrobi');

DECLARE @PkgMath AS INT = (SELECT Id
                           FROM   Packages
                           WHERE  Category = 'Grade12Math');

DECLARE @PkgGrade6 AS INT = (SELECT Id
                             FROM   Packages
                             WHERE  Category = 'Grade6');

DECLARE @CoursePhysTajrobi AS INT = (SELECT Id
                                     FROM   Courses
                                     WHERE  Title = N'فیزیک ۳ دوازدهم تجربی');

DECLARE @CoursePhysMath AS INT = (SELECT Id
                                  FROM   Courses
                                  WHERE  Title = N'فیزیک ۳ دوازدهم ریاضی');

DECLARE @CourseGrade6 AS INT = (SELECT Id
                                FROM   Courses
                                WHERE  Title = N'هوش و استعداد ششم');

INSERT  INTO PackageCourses (
    PackageId,
    CourseId,
    SortOrder
)
VALUES                      (@PkgTajrobi, @CoursePhysTajrobi, 1),
                            (@PkgMath, @CoursePhysMath, 1),
                            (@PkgGrade6, @CourseGrade6, 1);


GO
-- Seed Topics (Pure Deduplicated Concepts)
INSERT  INTO Topics (
    Title,
    ImageUrl
)
VALUES              (N'هوش کلامی', 'assets/images/topics/verbal.png'),
                    (N'هوش ریاضی', 'assets/images/topics/math.png'),
                    (N'هوش تصویری', 'assets/images/topics/visual.png'),
                    (N'فیزیک', 'assets/images/topics/physics.png'),
                    (N'زیست شناسی', 'assets/images/topics/biology.png'),
                    (N'شیمی', 'assets/images/topics/chemistry.png'),
                    (N'ریاضیات', 'assets/images/topics/math_tajrobi.png'),
                    (N'سلول', 'assets/images/topics/cell.png'),
                    (N'ژنتیک', 'assets/images/topics/genetics.png'),
                    (N'اندامک‌ها', 'assets/images/topics/organelles.png'),
                    (N'غشا', 'assets/images/topics/membrane.png'),
                    (N'نوسان و موج', 'assets/images/topics/physics.png'),
                    (N'برهم‌کنش‌های موج', 'assets/images/topics/physics.png'),
                    (N'موج', 'assets/images/topics/physics.png'),
                    (N'ویژگی‌های موج', 'assets/images/topics/physics.png'),
                    (N'بازتاب موج', 'assets/images/topics/physics.png');


GO
-- Seed CourseTopics
DECLARE @CoursePhysTajrobi AS INT = (SELECT Id
                                     FROM   Courses
                                     WHERE  Title = N'فیزیک ۳ دوازدهم تجربی');

DECLARE @CoursePhysMath AS INT = (SELECT Id
                                  FROM   Courses
                                  WHERE  Title = N'فیزیک ۳ دوازدهم ریاضی');

DECLARE @CourseGrade6 AS INT = (SELECT Id
                                FROM   Courses
                                WHERE  Title = N'هوش و استعداد ششم');

DECLARE @T_Verbal AS INT = (SELECT Id
                            FROM   Topics
                            WHERE  Title = N'هوش کلامی');

DECLARE @T_Math AS INT = (SELECT Id
                          FROM   Topics
                          WHERE  Title = N'هوش ریاضی');

DECLARE @T_Visual AS INT = (SELECT Id
                            FROM   Topics
                            WHERE  Title = N'هوش تصویری');

DECLARE @T_Novasan AS INT = (SELECT Id
                             FROM   Topics
                             WHERE  Title = N'نوسان و موج');

DECLARE @T_BerhamKonesh AS INT = (SELECT Id
                                  FROM   Topics
                                  WHERE  Title = N'برهم‌کنش‌های موج');

DECLARE @T_Mooj AS INT = (SELECT Id
                          FROM   Topics
                          WHERE  Title = N'موج');

DECLARE @T_Veyzegi AS INT = (SELECT Id
                             FROM   Topics
                             WHERE  Title = N'ویژگی‌های موج');

DECLARE @T_Baztab AS INT = (SELECT Id
                            FROM   Topics
                            WHERE  Title = N'بازتاب موج');

-- 1. CourseTopics for Grade 6
INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CourseGrade6, @T_Verbal, NULL, 1),
                          (@CourseGrade6, @T_Math, NULL, 2),
                          (@CourseGrade6, @T_Visual, NULL, 3);

-- 2. CourseTopics for Physics 3 Tajrobi (فیزیک ۳ دوازدهم تجربی)
-- نوسان و موج -> موج -> ویژگی‌های موج -> بازتاب موج
INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysTajrobi, @T_Novasan, NULL, 1);

DECLARE @CT_Novasan_Tajrobi AS INT = SCOPE_IDENTITY();

INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysTajrobi, @T_Mooj, @CT_Novasan_Tajrobi, 1);

DECLARE @CT_Mooj_Tajrobi AS INT = SCOPE_IDENTITY();

INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysTajrobi, @T_Veyzegi, @CT_Mooj_Tajrobi, 1);

DECLARE @CT_Veyzegi_Tajrobi AS INT = SCOPE_IDENTITY();

INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysTajrobi, @T_Baztab, @CT_Veyzegi_Tajrobi, 1);

-- 3. CourseTopics for Physics 3 Math (فیزیک ۳ دوازدهم ریاضی)
-- برهم‌کنش‌های موج -> موج -> ویژگی‌های موج -> بازتاب موج
INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysMath, @T_BerhamKonesh, NULL, 1);

DECLARE @CT_BerhamKonesh_Math AS INT = SCOPE_IDENTITY();

INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysMath, @T_Mooj, @CT_BerhamKonesh_Math, 1);

DECLARE @CT_Mooj_Math AS INT = SCOPE_IDENTITY();

INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysMath, @T_Veyzegi, @CT_Mooj_Math, 1);

DECLARE @CT_Veyzegi_Math AS INT = SCOPE_IDENTITY();

INSERT  INTO CourseTopics (
    CourseId,
    TopicId,
    ParentCourseTopicId,
    SortOrder
)
VALUES                    (@CoursePhysMath, @T_Baztab, @CT_Veyzegi_Math, 1);


GO
-- Seed Questions
DECLARE @VerbalId AS INT = (SELECT Id
                            FROM   Topics
                            WHERE  Title = N'هوش کلامی');

DECLARE @DiffEasy AS INT = (SELECT Id
                            FROM   DifficultyLevels
                            WHERE  NameEn = 'Easy');

DECLARE @DiffMed AS INT = (SELECT Id
                           FROM   DifficultyLevels
                           WHERE  NameEn = 'Medium');

-- Question 1
INSERT  INTO Questions (
    TopicId,
    QuestionText,
    Option1,
    Option2,
    Option3,
    Option4,
    CorrectOption,
    QuestionYear,
    DifficultyLevelId
)
VALUES                 (@VerbalId, N'نسبت "شب" به "روز" مانند نسبت "سرد" است به ...؟', N'گرم', N'برف', N'یخ', N'تاریکی', 1, 1402, @DiffEasy);

-- Question 2
INSERT  INTO Questions (
    TopicId,
    QuestionText,
    Option1,
    Option2,
    Option3,
    Option4,
    CorrectOption,
    QuestionYear,
    DifficultyLevelId
)
VALUES                 (@VerbalId, N'معنای واژه "سامان" چیست؟', N'نظم', N'آرامش', N'آراستگی', N'همه', 4, 1403, @DiffEasy);

-- Question 3 (Biology - Konkur)
DECLARE @BiologyId AS INT = (SELECT Id
                             FROM   Topics
                             WHERE  Title = N'زیست شناسی');

INSERT  INTO Questions (
    TopicId,
    QuestionText,
    Option1,
    Option2,
    Option3,
    Option4,
    CorrectOption,
    QuestionYear,
    DifficultyLevelId
)
VALUES                 (@BiologyId, N'کدام اندامک یاخته‌ای مسئول تولید انرژی است؟', N'هسته', N'میتوکندری', N'ریبوپلاست', N'لیزوزوم', 2, 1402, @DiffEasy);


GO
-- Seed Detailed Answers
DECLARE @Q1Id AS INT = (SELECT Id
                        FROM   Questions
                        WHERE  QuestionText LIKE N'نسبت "شب"%');

INSERT  INTO DetailedAnswers (
    QuestionId,
    AnswerText,
    AnswerAuthor,
    AnswerYear
)
VALUES                       (@Q1Id, N'شب و روز متضاد هم هستند، پس متضاد کلمه سرد، گرم است.', N'استاد مرادی', 1402);

-- Answer for Bio Q
DECLARE @BioQId AS INT = (SELECT Id
                          FROM   Questions
                          WHERE  QuestionText LIKE N'کدام اندامک%');

INSERT  INTO DetailedAnswers (
    QuestionId,
    AnswerText,
    AnswerAuthor,
    AnswerYear
)
VALUES                       (@BioQId, N'میتوکندری با تنفس سلولی منبع اصلی تولید ATP یا همان انرژی سلول است.', N'دکتر رضایی', 1402);


GO
-- Seed Education Contents
DECLARE @VerbalId_Edu AS INT = (SELECT Id
                                FROM   Topics
                                WHERE  Title = N'هوش کلامی');

DECLARE @BiologyId AS INT = (SELECT Id
                             FROM   Topics
                             WHERE  Title = N'زیست شناسی');

INSERT  INTO EducationContents (
    TopicId,
    Title,
    ContentText,
    MediaUrl,
    MediaType,
    TeacherName
)
VALUES                         (@VerbalId_Edu, N'مفاهیم اولیه هوش کلامی', N'در این درس به بررسی تناسب کلمات می‌پردازیم...', 'https://example.com/verbal-lesson-1.mp4', 'Video', N'استاد مرادی'),
                               (@VerbalId_Edu, N'تکنیک‌های درک مطلب', N'۱. دقت به آرایه‌ها ۲. خلاصه‌نویسی...', NULL, 'Text', N'استاد مرادی'),
                               (@BiologyId, N'مقدمه‌ای بر یاخته شناسی', N'یاخته کوچکترین واحد ساختاری و عملکردی حیات است...', NULL, 'Text', N'دکتر رضایی');


GO
-- Seed Users (Test User with ID 3)
DECLARE @Grade6LevelId AS INT = (SELECT Id
                                 FROM   EducationalLevels
                                 WHERE  Name = N'پایه ششم');

SET IDENTITY_INSERT Users ON;

IF NOT EXISTS (SELECT 1
               FROM   Users
               WHERE  Id = 3)
    BEGIN
        INSERT  INTO Users (
            Id,
            PhoneNumber,
            FirstName,
            LastName,
            EducationalLevelId,
            CreatedAt
        )
        VALUES             (3, '09351881491', N'حمید', N'مرادی', @Grade6LevelId, GETDATE());
    END

SET IDENTITY_INSERT Users OFF;

INSERT  INTO Users (
    PhoneNumber,
    FirstName,
    LastName,
    EducationalLevelId
)
VALUES             ('09123456789', N'محمد', N'رضا تازیان', @Grade6LevelId);

DECLARE @TestUserId AS INT = SCOPE_IDENTITY();

-- Seed Comments (for Question 1)
DECLARE @Q1_Id AS INT = (SELECT TOP 1 Id
                         FROM   Questions);

INSERT  INTO Comments (
    UserId,
    TargetId,
    TargetType,
    Content
)
VALUES                (@TestUserId, @Q1_Id, 1, N'سوال بسیار عالی و استانداری بود!');

DECLARE @ParentCommId AS BIGINT = SCOPE_IDENTITY();

INSERT  INTO Comments (
    UserId,
    TargetId,
    TargetType,
    ParentCommentId,
    Content
)
VALUES                (@TestUserId, @Q1_Id, 1, @ParentCommId, N'پاسخ استاد هم بسیار عالی بود...');


GO
-- Seed Questions with Images
DECLARE @BioTopicId AS INT = (SELECT Id
                              FROM   Topics
                              WHERE  Title = N'زیست شناسی');

INSERT  INTO Questions (
    TopicId,
    QuestionText,
    Option1,
    Option2,
    Option3,
    Option4,
    CorrectOption,
    QuestionYear,
    DifficultyLevelId
)
VALUES                 (@BioTopicId, N'کدام اندامک مسئول ساخت ATP است؟', N'هسته', N'میتوکندری', N'دستگاه گلژی', N'شبکه آندوپلاسمی', 2, 1402, 1);

DECLARE @BioQId2 AS INT = SCOPE_IDENTITY();

INSERT  INTO DetailedAnswers (
    QuestionId,
    AnswerText,
    AnswerAuthor,
    AnswerYear
)
VALUES                       (@BioQId2, N'میتوکندری انرژی مورد نیاز را تولید می‌کند.', N'دکتر رضایی', 1402);

DECLARE @BioDAId AS INT = SCOPE_IDENTITY();

-- Question with 2 Images (Math)
DECLARE @MathTopicId2 AS INT = (SELECT Id
                                FROM   Topics
                                WHERE  Title = N'هوش ریاضی');

INSERT  INTO Questions (
    TopicId,
    QuestionText,
    Option1,
    Option2,
    Option3,
    Option4,
    CorrectOption,
    QuestionYear,
    DifficultyLevelId
)
VALUES                 (@MathTopicId2, N'در شکل زیر مقدار x را بیابید:', N'۱۰', N'۲۰', N'۳۰', N'۴۰', 3, 1403, 2);

DECLARE @MathQId AS INT = SCOPE_IDENTITY();

INSERT  INTO DetailedAnswers (
    QuestionId,
    AnswerText,
    AnswerAuthor,
    AnswerYear
)
VALUES                       (@MathQId, N'با استفاده از رابطه فیثاغورس x به دست می‌آید.', N'استاد احمدی', 1403);

-- Seed Content Images for Questions & Answers
DECLARE @VerbalQ1Id AS INT = (SELECT Id
                              FROM   Questions
                              WHERE  QuestionText LIKE N'نسبت "شب"%');

DECLARE @VerbalDA1Id AS INT = (SELECT Id
                               FROM   DetailedAnswers
                               WHERE  QuestionId = @VerbalQ1Id);

INSERT  INTO ContentImages (
    ImageUrl,
    DisplayOrder,
    AltText,
    EntityTypeId,
    EntityId,
    ImageTypeId
)
VALUES                     ('/images/questionsImageFile/001.png', 0, N'تصویر کامل سوال هوش کلامی', 1, @VerbalQ1Id, 1),
                           ('/images/answersImageFile/001.png', 0, N'تصویر کامل پاسخ تشریحی هوش کلامی', 2, @VerbalDA1Id, 1),
                           ('/images/questions/mitochondria.svg', 0, N'میتوکندری', 1, @BioQId2, 6),
                           ('/images/questions/math_p1.svg', 0, N'شکل ۱', 1, @MathQId, 6),
                           ('/images/questions/math_p2.svg', 1, N'شکل ۲', 1, @MathQId, 6),
                           ('/images/questions/mitochondria_diagram.svg', 0, N'دیاگرام', 2, @BioDAId, 6);


GO
-- Seed Education Contents for Organelles
DECLARE @OrganellesTopicId AS INT = (SELECT Id
                                     FROM   Topics
                                     WHERE  Title = N'اندامک‌ها');

IF @OrganellesTopicId IS NULL
    BEGIN
        SET @OrganellesTopicId = (SELECT TOP 1 Id
                                  FROM   Topics
                                  WHERE  Title LIKE N'%اندامک%');
    END

INSERT  INTO EducationContents (
    TopicId,
    Title,
    ContentText,
    MediaUrl,
    MediaType,
    TeacherName
)
VALUES                         (@OrganellesTopicId, N'ساختار و عملکرد میتوکندری', N'میتوکندری یکی از مهم‌ترین اندامک‌های سلول است...', NULL, 'Text', N'دکتر رضایی'),
                               (@OrganellesTopicId, N'شبکه آندوپلاسمی', N'شبکه آندوپلاسمی به دو صورت زبر و صاف وجود دارد...', NULL, 'Text', N'دکتر رضایی');

DECLARE @EduContentId1 AS INT = (SELECT Id
                                 FROM   EducationContents
                                 WHERE  Title = N'ساختار و عملکرد میتوکندری');

DECLARE @EduContentId2 AS INT = (SELECT Id
                                 FROM   EducationContents
                                 WHERE  Title = N'شبکه آندوپلاسمی');

INSERT  INTO ContentImages (
    ImageUrl,
    DisplayOrder,
    AltText,
    EntityTypeId,
    EntityId
)
VALUES                     ('/images/questions/mitochondria.svg', 0, N'نمای میتوکندری', 3, @EduContentId1),
                           ('/images/questions/mitochondria_diagram.svg', 1, N'تصویر یاخته', 3, @EduContentId1),
                           ('/images/questions/mitochondria_diagram.svg', 0, N'شبکه آندوپلاسمی', 3, @EduContentId2);


GO
-- =============================================
-- Assign initial ContentManager
-- =============================================
DECLARE @ManagerPhoneNumber AS NVARCHAR (20) = N'09351881492';

DECLARE @ManagerUserId AS INT;

DECLARE @ContentManagerRoleId AS INT;

SELECT @ManagerUserId = Id
FROM   dbo.Users
WHERE  PhoneNumber = @ManagerPhoneNumber;

IF @ManagerUserId IS NULL
    BEGIN
        THROW 51001, 'Initial ContentManager user was not found. No user was created.', 1;
    END

SELECT @ContentManagerRoleId = Id
FROM   dbo.Roles
WHERE  Name = N'ContentManager';

IF @ContentManagerRoleId IS NULL
    BEGIN
        THROW 51002, 'ContentManager role was not found.', 1;
    END

IF NOT EXISTS (SELECT 1
               FROM   dbo.UserRoles
               WHERE  UserId = @ManagerUserId
                      AND RoleId = @ContentManagerRoleId)
    BEGIN
        INSERT  INTO dbo.UserRoles (
            UserId,
            RoleId
        )
        VALUES                     (@ManagerUserId, @ContentManagerRoleId);
    END

PRINT 'ContentManager role assigned successfully.';


GO
PRINT 'Database setup completed successfully.';