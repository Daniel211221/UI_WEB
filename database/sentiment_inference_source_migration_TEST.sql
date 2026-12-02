/*
  Sentiment inference source migration - TEST ONLY.
  - Select the disposable Technomous_DB_BEHAVIOR_TEST database before execution.
  - Existing FeedbackAnalysis rows are preserved and default to IN_JVM because
    their historical runtime source cannot be reconstructed reliably.
  - This migration is intentionally guarded and must never run on Technomous_DB.
*/
SET XACT_ABORT ON;

BEGIN TRY
IF DB_NAME() <> N'Technomous_DB_BEHAVIOR_TEST'
BEGIN
        ;THROW 51010, 'Wrong database context. Select Technomous_DB_BEHAVIOR_TEST before this TEST-only migration.', 1;
END;

    IF OBJECT_ID(N'dbo.Feedback', N'U') IS NULL
BEGIN
        ;THROW 51011, 'dbo.Feedback is missing. Restore the project TEST database schema before this migration.', 1;
END;

BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.FeedbackAnalysis', N'U') IS NULL
BEGIN
CREATE TABLE dbo.FeedbackAnalysis (
                                      feedback_id INT NOT NULL,
                                      predicted_label VARCHAR(10) NOT NULL,
                                      decision_margin FLOAT NULL,
                                      final_label VARCHAR(10) NULL,
                                      model_version VARCHAR(100) NOT NULL,
                                      inference_source VARCHAR(20) NOT NULL
                                          CONSTRAINT DF_FeedbackAnalysis_InferenceSource DEFAULT ('IN_JVM'),
                                      analyzed_at DATETIME2 NOT NULL
                                          CONSTRAINT DF_FeedbackAnalysis_AnalyzedAt DEFAULT (SYSDATETIME()),
                                      needs_attention BIT NOT NULL
                                          CONSTRAINT DF_FeedbackAnalysis_NeedsAttention DEFAULT (0),
                                      CONSTRAINT PK_FeedbackAnalysis PRIMARY KEY (feedback_id),
                                      CONSTRAINT FK_FeedbackAnalysis_Feedback FOREIGN KEY (feedback_id)
                                          REFERENCES dbo.Feedback(feedback_id) ON DELETE CASCADE,
                                      CONSTRAINT CK_FeedbackAnalysis_PredictedLabel
                                          CHECK (predicted_label IN ('POSITIVE', 'NEUTRAL', 'NEGATIVE')),
                                      CONSTRAINT CK_FeedbackAnalysis_FinalLabel
                                          CHECK (final_label IS NULL OR final_label IN ('POSITIVE', 'NEUTRAL', 'NEGATIVE')),
                                      CONSTRAINT CK_FeedbackAnalysis_InferenceSource
                                          CHECK (inference_source IN ('PYTHON_API', 'IN_JVM'))
);
END
ELSE
BEGIN
        IF COL_LENGTH(N'dbo.FeedbackAnalysis', N'inference_source') IS NULL
BEGIN
ALTER TABLE dbo.FeedbackAnalysis
    ADD inference_source VARCHAR(20) NOT NULL
    CONSTRAINT DF_FeedbackAnalysis_InferenceSource DEFAULT ('IN_JVM') WITH VALUES;
END;

        IF NOT EXISTS (
            SELECT 1 FROM sys.check_constraints
            WHERE name = N'CK_FeedbackAnalysis_InferenceSource'
              AND parent_object_id = OBJECT_ID(N'dbo.FeedbackAnalysis')
        )
BEGIN
            /*
              Use dynamic SQL because SQL Server can compile the batch before
              recognizing the column added immediately above.
            */
EXEC sys.sp_executesql N'
                ALTER TABLE dbo.FeedbackAnalysis WITH CHECK
                    ADD CONSTRAINT CK_FeedbackAnalysis_InferenceSource
                    CHECK (inference_source IN (''PYTHON_API'', ''IN_JVM''));
            ';
END;
END;

    IF NOT EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE name = N'IX_FeedbackAnalysis_LabelAttention'
          AND object_id = OBJECT_ID(N'dbo.FeedbackAnalysis')
    )
BEGIN
CREATE INDEX IX_FeedbackAnalysis_LabelAttention
    ON dbo.FeedbackAnalysis(predicted_label, needs_attention);
END;

COMMIT TRANSACTION;
PRINT N'Sentiment inference_source is ready in the TEST database.';
END TRY
BEGIN CATCH
IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
