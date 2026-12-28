CREATE DATABASE DocMangDB;
USE DocMangDB;



CREATE TABLE Role (
    role_id  INT PRIMARY KEY identity(1,1),
    role_name  VARCHAR(50) NOT NULL UNIQUE,
    description  VARCHAR(255),
    created_at  DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);


CREATE TABLE Department (
    department_id  INT PRIMARY KEY identity(1,1),
    department_name  VARCHAR(100) NOT NULL UNIQUE,
    location  VARCHAR(100),
    created_at   DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);


CREATE TABLE [User](
    user_id   INT PRIMARY KEY identity(1,1),
    role_id   INT NOT NULL,
    department_id  INT NOT NULL,
    first_name   VARCHAR(50) NOT NULL,
    last_name    VARCHAR(50) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    is_active      BIT NOT NULL DEFAULT 1,
    created_at   DATETIME2 NOT NULL DEFAULT SYSDATETIME()
    FOREIGN KEY (role_id) REFERENCES Role(role_id),
    FOREIGN KEY (department_id) REFERENCES Department(department_id)
);


CREATE TABLE User_Group (
    group_id       INT PRIMARY KEY identity(1,1),
    group_name     VARCHAR(100) NOT NULL UNIQUE,
    department_id  INT NOT NULL,
    description    VARCHAR(255),
    created_at   DATETIME2 NOT NULL DEFAULT SYSDATETIME()
    FOREIGN KEY (department_id) REFERENCES Department(department_id)
);


CREATE TABLE Group_Member (
    group_member_id  INT PRIMARY KEY identity(1,1),
    group_id         INT NOT NULL,
    user_id          INT NOT NULL,
    group_role       VARCHAR(50) NOT NULL,
    joined_at        DATE NOT NULL,
    is_active        BIT NOT NULL DEFAULT 1,
    UNIQUE (group_id, user_id),
    FOREIGN KEY (group_id) REFERENCES User_Group (group_id),
    FOREIGN KEY (user_id) REFERENCES [User](user_id)
);


CREATE TABLE Folder (
    folder_id         INT PRIMARY KEY identity(1,1),
    department_id     INT NOT NULL,
    parent_folder_id  INT NULL,
    created_by        INT NOT NULL,
    folder_name       VARCHAR(150) NOT NULL,
    folder_path       VARCHAR(500) NOT NULL,
    is_public         BIT NOT NULL DEFAULT 0,
    created_at        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (department_id) REFERENCES Department (department_id),
    FOREIGN KEY (parent_folder_id) REFERENCES Folder (folder_id),
    FOREIGN KEY (created_by) REFERENCES [User] (user_id)
);


CREATE TABLE Document (
    document_id     INT PRIMARY KEY identity(1,1),
    folder_id       INT NOT NULL,
    created_by      INT NOT NULL,
    title    VARCHAR(200) NOT NULL,
    description   TEXT,
    status        VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
    current_version_no  INT NOT NULL DEFAULT 1,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CHECK (status IN ('DRAFT', 'PUBLISHED', 'ARCHIVED')),
    FOREIGN KEY (folder_id) REFERENCES Folder (folder_id),
    FOREIGN KEY (created_by) REFERENCES [User] (user_id)
);


CREATE TABLE Document_Version (
    version_id       INT PRIMARY KEY identity(1,1),
    document_id      INT NOT NULL,
    uploaded_by      INT NOT NULL,
    version_number   INT NOT NULL,
    file_name        VARCHAR(255) NOT NULL,
    file_path      VARCHAR(500) NOT NULL,
    file_type        VARCHAR(50) NOT NULL,
    file_size_bytes  BIGINT NOT NULL,
    checksum      VARCHAR(64),
    change_note  TEXT,
    created_at  DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (document_id, version_number),
    FOREIGN KEY (document_id) REFERENCES Document (document_id),
    FOREIGN KEY (uploaded_by) REFERENCES [User] (user_id)
);


CREATE TABLE Document_Share (
    share_id      INT PRIMARY KEY identity(1,1),
    document_id       INT NOT NULL,
    user_id           INT NOT NULL,
    permission_level  VARCHAR(20) NOT NULL,
    shared_by     INT NOT NULL,
    shared_at    DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    expires_at     DATETIME2 NULL,
    is_active      Bit NOT NULL DEFAULT 1,
    UNIQUE (document_id, user_id),
    FOREIGN KEY (document_id) REFERENCES Document (document_id),
    FOREIGN KEY (user_id) REFERENCES [User] (user_id),
    FOREIGN KEY (shared_by) REFERENCES [User] (user_id)
);


CREATE TABLE Document_Lock (
    lock_id      INT PRIMARY KEY identity(1,1),
    document_id  INT NOT NULL UNIQUE,
    locked_by    INT NOT NULL,
    locked_at    DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    expires_at   DATETIME2 NULL,
    reason  VARCHAR(255),
    FOREIGN KEY (document_id) REFERENCES Document (document_id),
    FOREIGN KEY (locked_by) REFERENCES [User] (user_id)
);