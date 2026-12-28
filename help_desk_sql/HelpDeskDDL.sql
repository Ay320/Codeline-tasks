CREATE DATABASE HelpDeskDB;
Use HelpDeskDB;


CREATE TABLE Department (
department_id INT PRIMARY KEY identity(1,1),
department_name VARCHAR(100) NOT NULL UNIQUE,
location VARCHAR(100),
created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);


CREATE TABLE Team (
team_id INT PRIMARY KEY identity(1,1),
department_id INT NOT NULL,
team_name VARCHAR(100) UNIQUE NOT NULL, 
created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
FOREIGN KEY (department_id) REFERENCES Department(department_id)
);


CREATE TABLE Role (
role_id INT Primary Key identity(1,1), 
role_name VARCHAR(50) UNIQUE NOT NULL, 
created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);


CREATE TABLE [User] (
user_id INT Primary Key identity(1,1), 
role_id INT NOT NULL, 
department_id INT NOT NULL, 
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50) NOT NULL, 
email VARCHAR(100) UNIQUE NOT NULL, 
password_hash VARCHAR(255) NOT NULL, 
phone VARCHAR(20), 
is_active BIT NOT NULL default 1, 
created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
FOREIGN KEY (role_id) REFERENCES Role(role_id),
FOREIGN KEY (department_id) REFERENCES Department(department_id),
);


CREATE TABLE Team_member(
team_member_id INT Primary Key identity(1,1), 
team_id INT NOT NULL, 
user_id INT NOT NULL, 
team_role VARCHAR(50) NOT NULL, 
joined_at DATE NOT NULL DEFAULT CAST(SYSDATETIME() AS DATE), 
is_active BIT NOT NULL DEFAULT 1,
FOREIGN KEY (team_id) REFERENCES Team(team_id),
FOREIGN KEY (user_id) REFERENCES [User](user_id),
CONSTRAINT UQ_Team_User UNIQUE (team_id, user_id)
);


CREATE TABLE Asset(
asset_id INT Primary Key identity(1,1), 
asset_tag VARCHAR(50) UNIQUE NOT NULL, 
asset_type VARCHAR(50) NOT NULL, 
serial_number VARCHAR(100), 
model VARCHAR(100), 
status VARCHAR(30) NOT NULL DEFAULT 'IN_STOCK', 
assigned_to INT, 
purchased_at DATE,
CONSTRAINT CK_Asset_Status CHECK (status IN ('IN_STOCK','ASSIGNED','IN_REPAIR','RETIRED')),
FOREIGN KEY (assigned_to) REFERENCES [User](user_id)
);


CREATE TABLE Ticket(
ticket_id INT Primary Key identity(1,1), 
ticket_number VARCHAR(30) UNIQUE NOT NULL, 
requester_id INT NOT NULL, 
team_id INT, 
asset_id INT, 
description TEXT, 
priority   VARCHAR(10) NOT NULL DEFAULT 'MEDIUM',
status      VARCHAR(20) NOT NULL DEFAULT 'OPEN', 
created_at   DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
closed_at     DATETIME2,
CONSTRAINT CK_Ticket_Priority CHECK (priority IN ('LOW','MEDIUM','HIGH','CRITICAL')),
CONSTRAINT CK_Ticket_Status CHECK (status IN ('OPEN','IN_PROGRESS','ON_HOLD','RESOLVED','CLOSED')),
FOREIGN KEY (requester_id) REFERENCES [User](user_id),
FOREIGN KEY (team_id) REFERENCES Team(team_id),
FOREIGN KEY (asset_id) REFERENCES Asset(asset_id)
);


CREATE TABLE Ticket_SLA (
    sla_id   INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id    INT NOT NULL UNIQUE,
    target_response_min   INT NOT NULL CHECK (target_response_min > 0),
    target_resolution_min INT NOT NULL CHECK (target_resolution_min > 0),
    first_response_at     DATETIME2 NULL,
    resolved_at    DATETIME2 NULL,
    breached       BIT NOT NULL DEFAULT 0,
    FOREIGN KEY (ticket_id) REFERENCES Ticket(ticket_id)
);


CREATE TABLE Ticket_Assignment (
    assignment_id  INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id  INT NOT NULL,
    technician_id  INT NOT NULL,
    assigned_by  INT NOT NULL,
    assigned_at  DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    responsibility VARCHAR(50),
    status  VARCHAR(50) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT CK_Assignment_Status CHECK (status IN ('ACTIVE','COMPLETED','REASSIGNED')),
    CONSTRAINT UQ_Ticket_Technician UNIQUE (ticket_id, technician_id),
    FOREIGN KEY (ticket_id) REFERENCES Ticket(ticket_id),
    FOREIGN KEY (technician_id) REFERENCES [User](user_id),
    FOREIGN KEY (assigned_by) REFERENCES [User](user_id)
);


CREATE TABLE Ticket_Comment (
    comment_id  INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id   INT NOT NULL,
    user_id  INT NOT NULL,
    content  TEXT NOT NULL,
    is_internal BIT NOT NULL DEFAULT 0,
    created_at  DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at  DATETIME2 ,   
    FOREIGN KEY (ticket_id) REFERENCES Ticket(ticket_id),
    FOREIGN KEY (user_id) REFERENCES [User](user_id)
);


--DROP DATABASE HelpDeskDB;
--DROP TABLE Department;


CREATE OR ALTER TRIGGER dbo.trg_Comment_Updated
ON dbo.Ticket_Comment
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRIGGER_NESTLEVEL(OBJECT_ID(N'dbo.trg_Comment_Updated')) > 1
        RETURN;

    UPDATE c
    SET updated_at = SYSDATETIME()
    FROM dbo.Ticket_Comment AS c
    JOIN inserted AS i ON i.comment_id = c.comment_id;
END;