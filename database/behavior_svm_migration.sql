/*
  Behavior SVM migration for Technomous_DB.
  Safe to run repeatedly: each table/index is created only if it is absent.
  Run this script in SQL Server Management Studio after the base application schema exists.
*/
USE [Technomous_DB];
GO

IF OBJECT_ID(N'dbo.CustomerBehaviorSession', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CustomerBehaviorSession (
        session_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorSession PRIMARY KEY,
        session_key NVARCHAR(80) NOT NULL,
        user_id INT NULL,
        started_at DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorSession_StartedAt DEFAULT SYSUTCDATETIME(),
        last_activity_at DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorSession_LastActivity DEFAULT SYSUTCDATETIME(),
        ended_at DATETIME2(3) NULL,
        is_closed BIT NOT NULL CONSTRAINT DF_CustomerBehaviorSession_IsClosed DEFAULT (0),
        CONSTRAINT UQ_CustomerBehaviorSession_SessionKey UNIQUE (session_key),
        CONSTRAINT FK_CustomerBehaviorSession_Users FOREIGN KEY (user_id)
            REFERENCES dbo.Users(user_id) ON DELETE SET NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.CustomerBehaviorEvent', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CustomerBehaviorEvent (
        event_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorEvent PRIMARY KEY,
        session_id BIGINT NOT NULL,
        event_time DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorEvent_EventTime DEFAULT SYSUTCDATETIME(),
        event_type VARCHAR(40) NOT NULL,
        product_id INT NULL,
        order_id INT NULL,
        quantity INT NULL,
        cart_value DECIMAL(18,2) NULL,
        event_data NVARCHAR(MAX) NULL,
        CONSTRAINT FK_CustomerBehaviorEvent_Session FOREIGN KEY (session_id)
            REFERENCES dbo.CustomerBehaviorSession(session_id) ON DELETE CASCADE,
        CONSTRAINT CK_CustomerBehaviorEvent_EventType CHECK (event_type IN
            ('PRODUCT_VIEW','ADD_TO_CART','REMOVE_FROM_CART','CART_VIEW','CHECKOUT_START','PURCHASE'))
    );
END;
GO

IF OBJECT_ID(N'dbo.CustomerBehaviorPrediction', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CustomerBehaviorPrediction (
        prediction_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorPrediction PRIMARY KEY,
        session_id BIGINT NOT NULL,
        predicted_at DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorPrediction_PredictedAt DEFAULT SYSUTCDATETIME(),
        predicted_label VARCHAR(40) NOT NULL,
        score_browsing FLOAT NULL,
        score_cart_no_purchase FLOAT NULL,
        score_purchase FLOAT NULL,
        model_version VARCHAR(100) NOT NULL,
        feature_snapshot NVARCHAR(MAX) NULL,
        CONSTRAINT FK_CustomerBehaviorPrediction_Session FOREIGN KEY (session_id)
            REFERENCES dbo.CustomerBehaviorSession(session_id) ON DELETE CASCADE,
        CONSTRAINT CK_CustomerBehaviorPrediction_Label CHECK (predicted_label IN
            ('BROWSING','CART_NO_PURCHASE','PURCHASE'))
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CustomerBehaviorSession_StartedAt'
               AND object_id = OBJECT_ID(N'dbo.CustomerBehaviorSession'))
    CREATE INDEX IX_CustomerBehaviorSession_StartedAt ON dbo.CustomerBehaviorSession(started_at DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CustomerBehaviorSession_LastActivity'
               AND object_id = OBJECT_ID(N'dbo.CustomerBehaviorSession'))
    CREATE INDEX IX_CustomerBehaviorSession_LastActivity ON dbo.CustomerBehaviorSession(last_activity_at, is_closed);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CustomerBehaviorEvent_SessionTime'
               AND object_id = OBJECT_ID(N'dbo.CustomerBehaviorEvent'))
    CREATE INDEX IX_CustomerBehaviorEvent_SessionTime ON dbo.CustomerBehaviorEvent(session_id, event_time, event_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CustomerBehaviorPrediction_SessionTime'
               AND object_id = OBJECT_ID(N'dbo.CustomerBehaviorPrediction'))
    CREATE INDEX IX_CustomerBehaviorPrediction_SessionTime ON dbo.CustomerBehaviorPrediction(session_id, predicted_at DESC, prediction_id DESC);
GO

PRINT N'Behavior SVM tables are ready in Technomous_DB.';
GO
