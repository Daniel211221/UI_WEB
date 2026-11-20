-- Migration bổ sung cột inference_source (Kế hoạch v2.0 - Hạng mục 1.1)
-- Script an toàn: Chạy được trên bất kỳ CSDL nào (Technomous_DB, Technomous_DB_TEST...)
-- Không cố định tên CSDL để tránh chuyển nhầm context.

-- 1. Bổ sung inference_source cho FeedbackAnalysis nếu chưa có
IF COL_LENGTH(N'dbo.FeedbackAnalysis', N'inference_source') IS NULL
BEGIN
    ALTER TABLE dbo.FeedbackAnalysis
    ADD inference_source VARCHAR(20) NOT NULL
        CONSTRAINT DF_FeedbackAnalysis_InferenceSource DEFAULT 'IN_JVM';
    PRINT N'Đã thêm cột inference_source vào bảng FeedbackAnalysis.';
END
ELSE
BEGIN
    PRINT N'Cột inference_source đã tồn tại trong bảng FeedbackAnalysis.';
END;
GO

-- 2. Bổ sung inference_source cho CustomerBehaviorPrediction nếu chưa có
IF COL_LENGTH(N'dbo.CustomerBehaviorPrediction', N'inference_source') IS NULL
BEGIN
    ALTER TABLE dbo.CustomerBehaviorPrediction
    ADD inference_source VARCHAR(20) NOT NULL
        CONSTRAINT DF_CustomerBehaviorPrediction_InferenceSource DEFAULT 'IN_JVM';
    PRINT N'Đã thêm cột inference_source vào bảng CustomerBehaviorPrediction.';
END
ELSE
BEGIN
    PRINT N'Cột inference_source đã tồn tại trong bảng CustomerBehaviorPrediction.';
END;
GO
