USE [Technomous_DB];
GO

IF OBJECT_ID(N'dbo.FeedbackAnalysis', N'U') IS NULL
BEGIN
CREATE TABLE dbo.FeedbackAnalysis (
                                      feedback_id INT NOT NULL,
                                      predicted_label VARCHAR(10) NOT NULL,
                                      decision_margin FLOAT NULL,
                                      final_label VARCHAR(10) NULL,
                                      model_version VARCHAR(50) NOT NULL,
                                      analyzed_at DATETIME2 NOT NULL
                                          CONSTRAINT DF_FeedbackAnalysis_AnalyzedAt DEFAULT SYSDATETIME(),
                                      needs_attention BIT NOT NULL
                                          CONSTRAINT DF_FeedbackAnalysis_NeedsAttention DEFAULT 0,

                                      CONSTRAINT PK_FeedbackAnalysis PRIMARY KEY (feedback_id),
                                      CONSTRAINT FK_FeedbackAnalysis_Feedback
                                          FOREIGN KEY (feedback_id)
                                              REFERENCES dbo.Feedback(feedback_id)
                                              ON DELETE CASCADE,
                                      CONSTRAINT CK_FeedbackAnalysis_PredictedLabel
                                          CHECK (predicted_label IN ('POSITIVE', 'NEUTRAL', 'NEGATIVE')),
                                      CONSTRAINT CK_FeedbackAnalysis_FinalLabel
                                          CHECK (final_label IS NULL OR final_label IN ('POSITIVE', 'NEUTRAL', 'NEGATIVE'))
);
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_FeedbackAnalysis_LabelAttention'
      AND object_id = OBJECT_ID(N'dbo.FeedbackAnalysis')
)
BEGIN
CREATE INDEX IX_FeedbackAnalysis_LabelAttention
    ON dbo.FeedbackAnalysis(predicted_label, needs_attention);
END;
GO

PRINT N'Đã cài đặt bảng FeedbackAnalysis cho mô-đun SVM.';
GO
