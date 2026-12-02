/*
    R3_FINAL fresh-install verification (READ ONLY)
    Target: Technomous_DB_R3_FINAL
    SELECT-only. Does not change data or schema and does not return password hashes.
*/
USE [Technomous_DB_R3_FINAL];
GO
SET NOCOUNT ON;

SELECT DB_NAME() AS database_name,
       CONVERT(nvarchar(128), SERVERPROPERTY('ProductVersion')) AS sql_server_version,
       CONVERT(nvarchar(128), SERVERPROPERTY('Edition')) AS edition;
GO

/* Required base + security + active behavior/sentiment schema: 21 tables. */
DECLARE @required TABLE (table_name SYSNAME NOT NULL);
INSERT INTO @required(table_name) VALUES
(N'Attributes'),(N'Brands'),(N'Cart'),(N'Categories'),(N'Feedback'),
(N'FeedbackMedia'),(N'FeedbackReactions'),(N'FeedbackReplies'),
(N'OrderDetails'),(N'Orders'),(N'ProductAttributes'),(N'ProductImages'),
(N'Products'),(N'Sliders'),(N'Users'),(N'PasswordResetTokens'),
(N'CustomerBehaviorSession'),(N'CustomerBehaviorEvent'),
(N'CustomerBehaviorPrediction'),(N'CustomerBehaviorAuxEvent'),(N'FeedbackAnalysis');
SELECT r.table_name,
       CASE WHEN t.object_id IS NULL THEN 'MISSING' ELSE 'PRESENT' END AS status
FROM @required r
LEFT JOIN sys.tables t ON t.name = r.table_name AND t.schema_id = SCHEMA_ID(N'dbo')
ORDER BY r.table_name;
SELECT COUNT(*) AS required_table_count,
       SUM(CASE WHEN t.object_id IS NOT NULL THEN 1 ELSE 0 END) AS present_table_count
FROM @required r
LEFT JOIN sys.tables t ON t.name = r.table_name AND t.schema_id = SCHEMA_ID(N'dbo');
GO

/* User list and hash-policy summary only. Password values / hashes are never selected. */
DECLARE @prefix VARCHAR(64) = '$argon2id$v=19$m=19456,t=2,p=1$';
SELECT COUNT_BIG(*) AS total_users,
       SUM(CASE WHEN [password] LIKE @prefix + '%' AND LEN([password]) = 97 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS current_argon2id_users,
       COUNT(DISTINCT CASE WHEN [password] LIKE @prefix + '%' THEN SUBSTRING([password], LEN(@prefix)+1, 22) END) AS distinct_salts,
       SUM(CASE WHEN status_usr = 1 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS active_users
FROM dbo.Users;
SELECT user_id, username, role_id, status_usr,
       CASE WHEN [password] LIKE @prefix + '%' AND LEN([password]) = 97 THEN 'ARGON2ID_OK' ELSE 'REVIEW' END AS password_format
FROM dbo.Users ORDER BY user_id;
GO

/* Seed counts checked by the installer. */
SELECT 'Products' AS table_name, COUNT_BIG(*) AS row_count FROM dbo.Products
UNION ALL SELECT 'Feedback', COUNT_BIG(*) FROM dbo.Feedback
UNION ALL SELECT 'ProductImages', COUNT_BIG(*) FROM dbo.ProductImages
UNION ALL SELECT 'Attributes', COUNT_BIG(*) FROM dbo.Attributes
UNION ALL SELECT 'Brands', COUNT_BIG(*) FROM dbo.Brands
UNION ALL SELECT 'Categories', COUNT_BIG(*) FROM dbo.Categories
UNION ALL SELECT 'Cart', COUNT_BIG(*) FROM dbo.Cart
UNION ALL SELECT 'Orders', COUNT_BIG(*) FROM dbo.Orders
UNION ALL SELECT 'OrderDetails', COUNT_BIG(*) FROM dbo.OrderDetails;
GO

/* Reset-token, K5, auxiliary telemetry, and sentiment schema indexes. */
SELECT OBJECT_NAME(i.object_id) AS table_name, i.name AS index_name,
       i.is_unique, i.has_filter, i.filter_definition
FROM sys.indexes i
WHERE i.object_id IN (
    OBJECT_ID(N'dbo.PasswordResetTokens'), OBJECT_ID(N'dbo.CustomerBehaviorSession'),
    OBJECT_ID(N'dbo.CustomerBehaviorEvent'), OBJECT_ID(N'dbo.CustomerBehaviorPrediction'),
    OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent'), OBJECT_ID(N'dbo.FeedbackAnalysis')
) AND i.index_id > 0
ORDER BY table_name, index_name;
GO
SELECT fk.name AS foreign_key_name,
       OBJECT_NAME(fk.parent_object_id) AS child_table,
       OBJECT_NAME(fk.referenced_object_id) AS parent_table,
       fk.delete_referential_action_desc AS on_delete
FROM sys.foreign_keys fk
WHERE fk.parent_object_id IN (
    OBJECT_ID(N'dbo.PasswordResetTokens'), OBJECT_ID(N'dbo.CustomerBehaviorSession'),
    OBJECT_ID(N'dbo.CustomerBehaviorEvent'), OBJECT_ID(N'dbo.CustomerBehaviorPrediction'),
    OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent'), OBJECT_ID(N'dbo.FeedbackAnalysis')
)
ORDER BY child_table, foreign_key_name;
GO

SELECT dbo.fu_KhongDau(N'Đặng Thị Ánh') AS vietnamese_accent_function_smoke_test;
PRINT N'R3_FINAL READ-ONLY VERIFICATION COMPLETE. Review all returned status/count rows.';
GO
