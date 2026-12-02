/*
  Behavior SVM K5 / visitor-sessionization migration (TEST ONLY).

  IMPORTANT:
  - Select Technomous_DB_BEHAVIOR_TEST in SSMS before running this script.
  - Back up the TEST database first.
  - Existing behavior rows are preserved and tagged as legacy (sessionization_version=1).
  - New K5 sessions use sessionization_version=2 and persistent visitor_key.
  - Do not run this script against the group's main/production database.
*/

IF DB_NAME() <> N'Technomous_DB_BEHAVIOR_TEST'
BEGIN
    ;THROW 51000, 'Wrong database context. Select Technomous_DB_BEHAVIOR_TEST before this TEST-only migration.', 1;
END;
GO

/* Base tables: create only if the disposable TEST database does not have them yet. */
IF OBJECT_ID(N'dbo.CustomerBehaviorSession', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CustomerBehaviorSession (
        session_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorSession PRIMARY KEY,
        session_key NVARCHAR(80) NOT NULL,
        visitor_key NVARCHAR(36) NULL,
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

IF COL_LENGTH(N'dbo.CustomerBehaviorSession', N'visitor_key') IS NULL
    ALTER TABLE dbo.CustomerBehaviorSession ADD visitor_key NVARCHAR(36) NULL;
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
        source_revision BIGINT NOT NULL CONSTRAINT DF_CustomerBehaviorPrediction_SourceRevision DEFAULT (0),
        CONSTRAINT FK_CustomerBehaviorPrediction_Session FOREIGN KEY (session_id)
            REFERENCES dbo.CustomerBehaviorSession(session_id) ON DELETE CASCADE,
        CONSTRAINT CK_CustomerBehaviorPrediction_Label CHECK (predicted_label IN
            ('BROWSING','CART_NO_PURCHASE','PURCHASE'))
    );
END;
GO

/* Mark all existing rows as legacy. New rows are explicitly inserted as version 2. */
IF COL_LENGTH(N'dbo.CustomerBehaviorSession', N'sessionization_version') IS NULL
BEGIN
    ALTER TABLE dbo.CustomerBehaviorSession
        ADD sessionization_version SMALLINT NOT NULL
            CONSTRAINT DF_CustomerBehaviorSession_SessionizationVersion DEFAULT (1) WITH VALUES;
END;
GO

IF COL_LENGTH(N'dbo.CustomerBehaviorSession', N'first_model_event_at') IS NULL
    ALTER TABLE dbo.CustomerBehaviorSession ADD first_model_event_at DATETIME2(3) NULL;
GO

IF COL_LENGTH(N'dbo.CustomerBehaviorSession', N'last_model_event_at') IS NULL
    ALTER TABLE dbo.CustomerBehaviorSession ADD last_model_event_at DATETIME2(3) NULL;
GO

IF COL_LENGTH(N'dbo.CustomerBehaviorSession', N'prediction_revision') IS NULL
    ALTER TABLE dbo.CustomerBehaviorSession ADD prediction_revision BIGINT NOT NULL
        CONSTRAINT DF_CustomerBehaviorSession_PredictionRevision DEFAULT (0) WITH VALUES;
GO

IF COL_LENGTH(N'dbo.CustomerBehaviorEvent', N'idempotency_key') IS NULL
    ALTER TABLE dbo.CustomerBehaviorEvent ADD idempotency_key NVARCHAR(100) NULL;
GO

IF COL_LENGTH(N'dbo.CustomerBehaviorPrediction', N'source_revision') IS NULL
    ALTER TABLE dbo.CustomerBehaviorPrediction ADD source_revision BIGINT NOT NULL
        CONSTRAINT DF_CustomerBehaviorPrediction_SourceRevision DEFAULT (0) WITH VALUES;
GO

/* Website-specific telemetry must not alter the three-event K5 session timeline. */
IF OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CustomerBehaviorAuxEvent (
        aux_event_id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_CustomerBehaviorAuxEvent PRIMARY KEY,
        visitor_key NVARCHAR(36) NOT NULL,
        user_id INT NULL,
        related_session_id BIGINT NULL,
        event_time DATETIME2(3) NOT NULL
            CONSTRAINT DF_CustomerBehaviorAuxEvent_EventTime DEFAULT SYSUTCDATETIME(),
        event_type VARCHAR(40) NOT NULL,
        product_id INT NULL,
        order_id INT NULL,
        quantity INT NULL,
        cart_value DECIMAL(18,2) NULL,
        event_data NVARCHAR(MAX) NULL,
        idempotency_key NVARCHAR(100) NULL,
        /* Direct User reference uses NO ACTION to avoid SQL Server 1785 multiple cascade paths. */
        CONSTRAINT FK_CustomerBehaviorAuxEvent_Users FOREIGN KEY (user_id)
            REFERENCES dbo.Users(user_id),
        CONSTRAINT FK_CustomerBehaviorAuxEvent_Session FOREIGN KEY (related_session_id)
            REFERENCES dbo.CustomerBehaviorSession(session_id) ON DELETE SET NULL,
        CONSTRAINT CK_CustomerBehaviorAuxEvent_Type CHECK (event_type IN
            ('REMOVE_FROM_CART','CART_VIEW','CHECKOUT_START'))
    );
END;
GO

/* Existing indexes are preserved; create only missing indexes. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_CustomerBehaviorSession_VisitorKey_StartedAt'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorSession'))
    CREATE INDEX IX_CustomerBehaviorSession_VisitorKey_StartedAt
        ON dbo.CustomerBehaviorSession(visitor_key, started_at, session_id) INCLUDE (user_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_CustomerBehaviorEvent_SessionTime'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorEvent'))
    CREATE INDEX IX_CustomerBehaviorEvent_SessionTime
        ON dbo.CustomerBehaviorEvent(session_id, event_time, event_id)
        INCLUDE (event_type, product_id, order_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'UX_CustomerBehaviorEvent_IdempotencyKey'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorEvent'))
    CREATE UNIQUE INDEX UX_CustomerBehaviorEvent_IdempotencyKey
        ON dbo.CustomerBehaviorEvent(idempotency_key)
        WHERE idempotency_key IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'UX_CustomerBehaviorAuxEvent_IdempotencyKey'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent'))
    CREATE UNIQUE INDEX UX_CustomerBehaviorAuxEvent_IdempotencyKey
        ON dbo.CustomerBehaviorAuxEvent(idempotency_key)
        WHERE idempotency_key IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_CustomerBehaviorAuxEvent_RelatedSessionTime'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent'))
    CREATE INDEX IX_CustomerBehaviorAuxEvent_RelatedSessionTime
        ON dbo.CustomerBehaviorAuxEvent(related_session_id, event_time, aux_event_id)
        INCLUDE (event_type, product_id, order_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_CustomerBehaviorPrediction_SessionRevision'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorPrediction'))
    CREATE INDEX IX_CustomerBehaviorPrediction_SessionRevision
        ON dbo.CustomerBehaviorPrediction(session_id, source_revision DESC, predicted_at DESC, prediction_id DESC)
        INCLUDE (predicted_label, model_version);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_CustomerBehaviorSession_Visitor_LastModelEvent'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorSession'))
    CREATE INDEX IX_CustomerBehaviorSession_Visitor_LastModelEvent
        ON dbo.CustomerBehaviorSession(visitor_key, sessionization_version, last_model_event_at DESC, session_id DESC)
        INCLUDE (is_closed, first_model_event_at, user_id);
GO

/*
  Backstop against two simultaneously open K5 sessions for the same visitor.
  Existing legacy rows are version 1 and are not affected. If this index fails because
  TEST already contains duplicate open version-2 sessions, inspect that TEST data first;
  do not silently delete or rewrite rows to make the index succeed.
*/
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'UX_CustomerBehaviorSession_OneOpenK5PerVisitor'
               AND object_id=OBJECT_ID(N'dbo.CustomerBehaviorSession'))
    CREATE UNIQUE INDEX UX_CustomerBehaviorSession_OneOpenK5PerVisitor
        ON dbo.CustomerBehaviorSession(visitor_key)
        WHERE sessionization_version=2 AND is_closed=0 AND visitor_key IS NOT NULL;
GO

PRINT N'Behavior SVM K5 TEST schema is ready. Existing behavior sessions remain legacy version 1.';
GO
