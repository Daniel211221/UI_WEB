/*
R3 FINAL — CONSOLIDATED FRESH INSTALL v1.5
Target: Technomous_DB_R3_FINAL
Run the ENTIRE file in one SSMS query window. No SQLCMD Mode required.
*/
SET IMPLICIT_TRANSACTIONS OFF;
GO
USE [master];
GO
IF @@TRANCOUNT <> 0
    THROW 52017, 'Safety stop: rollback/close the existing transaction before running this installer.', 1;
DECLARE @r3RunToken NVARCHAR(36) = CONVERT(NVARCHAR(36), NEWID());
EXEC sys.sp_set_session_context @key = N'R3PasswordFreshInstallToken', @value = @r3RunToken;
IF DB_NAME() <> N'master'
    THROW 52018, 'Safety stop: run this installer from the master database context.', 1;
IF @@TRANCOUNT <> 0
    THROW 52017, 'Safety stop: this installer requires no pre-existing transaction.', 1;
DECLARE @majorVersion INT = TRY_CONVERT(INT, SERVERPROPERTY('ProductMajorVersion'));
IF @majorVersion IS NULL OR @majorVersion < 14
    THROW 52000, 'SQL Server 2017 (major version 14) or newer is required.', 1;
IF OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NOT NULL
    DROP TABLE #R3PasswordFreshInstallGuard;
IF DB_ID(N'Technomous_DB_R3_FINAL') IS NOT NULL
    THROW 52001, 'Technomous_DB_R3_FINAL already exists. This installer refuses to overwrite it.', 1;
CREATE TABLE #R3PasswordFreshInstallGuard
(
    run_token NVARCHAR(36) NOT NULL,
    target_database SYSNAME NOT NULL
);
INSERT INTO #R3PasswordFreshInstallGuard(run_token, target_database)
VALUES (@r3RunToken, N'Technomous_DB_R3_FINAL');
CREATE DATABASE [Technomous_DB_R3_FINAL];
GO
IF DB_NAME() <> N'master'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR DB_ID(N'Technomous_DB_R3_FINAL') IS NULL
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52021, 'Safety stop: database creation did not complete in the approved session.', 1;
ALTER DATABASE [Technomous_DB_R3_FINAL] SET AUTO_CLOSE OFF;
GO
IF DB_NAME() <> N'master'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR DB_ID(N'Technomous_DB_R3_FINAL') IS NULL
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52021, 'Safety stop: database creation did not complete in the approved session.', 1;
ALTER DATABASE [Technomous_DB_R3_FINAL] SET AUTO_SHRINK OFF;
GO
IF DB_NAME() <> N'master'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR DB_ID(N'Technomous_DB_R3_FINAL') IS NULL
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52021, 'Safety stop: database creation did not complete in the approved session.', 1;
USE [Technomous_DB_R3_FINAL];
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 0
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52022, 'Safety stop: expected QA database/session guard is missing.', 1;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  UserDefinedFunction [dbo].[fu_KhongDau]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE FUNCTION [dbo].[fu_KhongDau](@strInput NVARCHAR(4000))
RETURNS NVARCHAR(4000)
AS
BEGIN
    IF @strInput IS NULL RETURN NULL;
    DECLARE @SIGN_CHARS NCHAR(136);
    DECLARE @UNSIGN_CHARS NCHAR(136);
    SET @SIGN_CHARS       = N'ăâđêôơưàảãáạằẳẵắặầẩẫấậèẻẽéẹềểễếệìỉĩíịòỏõóọồổỗốộờởỡớợùủũúụừửữứựỳỷỹýỵĂÂĐÊÔƠƯÀẢÃÁẠẰẲẴẮẶẦẨẪẤẬÈẺẼÉẸỀỂỄẾỆÌỈĨÍỊÒỎÕÓỌỒỔỖỐỘỜỞỠỚỢÙỦŨÚỤỪỬỮỨỰỲỶỸÝỴ' + NCHAR(272)+ NCHAR(208);
    SET @UNSIGN_CHARS     = N'aadeoouaaaaaaaaaaaaaaaeeeeeeeeeeiiiiiooooooooooooooouuuuuuuuuuyyyyyAADEOOUAAAAAAAAAAAAAAAEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOUUUUUUUUUUYYYYY' + N'DD';
    RETURN TRANSLATE(@strInput, @SIGN_CHARS, @UNSIGN_CHARS);
END
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Attributes]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Attributes](
	[attribute_id] [int] IDENTITY(1,1) NOT NULL,
	[attribute_name] [nvarchar](100) NOT NULL,
	[attribute_type] [nvarchar](100) NOT NULL,
	[category_id] [int] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[attribute_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Brands]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Brands](
	[brand_id] [int] IDENTITY(1,1) NOT NULL,
	[brand_name] [nvarchar](100) NOT NULL,
	[category_id] [int] NOT NULL,
	[status_brand] [int] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[brand_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Cart]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Cart](
	[cart_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NULL,
	[product_id] [int] NULL,
	[quantity] [int] NULL,
PRIMARY KEY CLUSTERED
(
	[cart_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Categories]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Categories](
	[category_id] [int] IDENTITY(1,1) NOT NULL,
	[category_name] [nvarchar](100) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[category_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Feedback]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Feedback](
	[feedback_id] [int] IDENTITY(1,1) NOT NULL,
	[product_id] [int] NOT NULL,
	[user_id] [int] NOT NULL,
	[rating] [int] NOT NULL,
	[comment] [nvarchar](max) NULL,
	[is_purchased] [bit] NULL,
	[edit_count] [int] NULL,
	[status_fb] [int] NOT NULL,
	[created_at] [datetime] NULL,
	[updated_at] [datetime] NULL,
	[likes] [int] NULL,
	[dislikes] [int] NULL,
PRIMARY KEY CLUSTERED
(
	[feedback_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[FeedbackMedia]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[FeedbackMedia](
	[media_id] [int] IDENTITY(1,1) NOT NULL,
	[feedback_id] [int] NOT NULL,
	[media_url] [varchar](255) NOT NULL,
	[media_type] [varchar](20) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[media_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[FeedbackReactions]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[FeedbackReactions](
	[feedback_id] [int] NOT NULL,
	[user_id] [int] NOT NULL,
	[reaction_type] [int] NOT NULL,
	[created_at] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[feedback_id] ASC,
	[user_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[FeedbackReplies]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[FeedbackReplies](
	[reply_id] [int] IDENTITY(1,1) NOT NULL,
	[feedback_id] [int] NOT NULL,
	[admin_id] [int] NOT NULL,
	[reply_text] [nvarchar](max) NOT NULL,
	[created_at] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[reply_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[OrderDetails]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[OrderDetails](
	[order_id] [int] NOT NULL,
	[product_id] [int] NOT NULL,
	[price] [money] NOT NULL,
	[quantity] [int] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[order_id] ASC,
	[product_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Orders]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Orders](
	[order_id] [int] IDENTITY(1,1) NOT NULL,
	[user_id] [int] NULL,
	[order_date] [date] NOT NULL,
	[total_money] [money] NOT NULL,
	[status_od] [nvarchar](100) NULL,
	[shipping_address] [nvarchar](255) NOT NULL,
	[payment_method] [nvarchar](50) NULL,
	[tracking_number] [nvarchar](100) NULL,
	[cancel_reason] [nvarchar](255) NULL,
PRIMARY KEY CLUSTERED
(
	[order_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[ProductAttributes]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[ProductAttributes](
	[product_id] [int] NOT NULL,
	[attribute_id] [int] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[product_id] ASC,
	[attribute_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[ProductImages]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[ProductImages](
	[image_id] [int] IDENTITY(1,1) NOT NULL,
	[product_id] [int] NOT NULL,
	[image_url] [varchar](max) NOT NULL,
	[is_main] [bit] NULL,
PRIMARY KEY CLUSTERED
(
	[image_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Products]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Products](
	[product_id] [int] IDENTITY(1,1) NOT NULL,
	[product_name] [nvarchar](255) NOT NULL,
	[price] [float] NOT NULL,
	[discount_percent] [int] NOT NULL,
	[quantity] [int] NOT NULL,
	[image_url] [nvarchar](500) NULL,
	[description] [nvarchar](max) NULL,
	[category_id] [int] NOT NULL,
	[brand_id] [int] NOT NULL,
	[status_prod] [int] NOT NULL,
	[created_at] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[product_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Sliders]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Sliders](
	[slider_id] [int] IDENTITY(1,1) NOT NULL,
	[title] [nvarchar](255) NOT NULL,
	[image_url] [varchar](255) NULL,
	[status_slider] [int] NULL,
PRIMARY KEY CLUSTERED
(
	[slider_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Table [dbo].[Users]    Script Date: 12-Aug-26 5:43:32 PM ******/
SET ANSI_NULLS ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE [dbo].[Users](
	[user_id] [int] IDENTITY(1,1) NOT NULL,
	[username] [varchar](50) NOT NULL,
	[password] [varchar](255) NOT NULL,
	[fullname] [nvarchar](100) NOT NULL,
	[email] [varchar](100) NOT NULL,
	[phone] [varchar](10) NULL,
	[address] [nvarchar](255) NULL,
	[role_id] [int] NULL,
	[status_usr] [int] NULL,
	[created_at] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[user_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/* Password reset storage: only SHA-256 token digests are persisted. */
CREATE TABLE dbo.PasswordResetTokens
(
    reset_token_id BIGINT IDENTITY(1,1) NOT NULL,
    user_id INT NOT NULL,
    token_hash VARBINARY(32) NOT NULL,
    created_at DATETIME2(3) NOT NULL,
    expires_at DATETIME2(3) NOT NULL,
    used_at DATETIME2(3) NULL,
    CONSTRAINT PK_PasswordResetTokens PRIMARY KEY CLUSTERED (reset_token_id),
    CONSTRAINT FK_PasswordResetTokens_Users FOREIGN KEY (user_id)
        REFERENCES dbo.Users(user_id) ON DELETE CASCADE,
    CONSTRAINT CK_PasswordResetTokens_HashLength CHECK (DATALENGTH(token_hash) = 32),
    CONSTRAINT CK_PasswordResetTokens_Expiry CHECK (expires_at > created_at)
);
CREATE UNIQUE INDEX UX_PasswordResetTokens_TokenHash
    ON dbo.PasswordResetTokens(token_hash);
CREATE INDEX IX_PasswordResetTokens_User_CreatedAt
    ON dbo.PasswordResetTokens(user_id, created_at DESC);
CREATE UNIQUE INDEX UX_PasswordResetTokens_OneActivePerUser
    ON dbo.PasswordResetTokens(user_id)
    WHERE used_at IS NULL;
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Attributes] ON

INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (1, N'Văn phòng', N'usage', 1)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (2, N'Gaming', N'usage', 1)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (3, N'Sinh viên', N'usage', 1)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (4, N'Mỏng nhẹ', N'usage', 1)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (5, N'Đồ họa', N'usage', 1)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (6, N'Laptop AI', N'usage', 1)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (7, N'Chụp ảnh', N'usage', 2)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (8, N'Gaming', N'usage', 2)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (9, N'Pin trâu', N'usage', 2)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (10, N'Giá rẻ', N'usage', 2)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (11, N'Cao cấp', N'usage', 2)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (12, N'Tablet', N'usage', 2)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (13, N'Gaming', N'usage', 3)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (14, N'Đồ họa', N'usage', 3)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (15, N'Văn phòng', N'usage', 3)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (16, N'Streaming', N'usage', 3)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (17, N'Chuột', N'type', 4)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (18, N'Bàn phím', N'type', 4)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (19, N'Tai nghe', N'type', 4)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (20, N'Webcam', N'type', 4)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (21, N'Loa', N'type', 4)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (22, N'CPU', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (23, N'RAM', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (24, N'SSD', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (25, N'Mainboard', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (26, N'VGA', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (27, N'Màn hình', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (28, N'Nguồn PSU', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (29, N'Tản nhiệt', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (30, N'Case', N'type', 5)
INSERT [dbo].[Attributes] ([attribute_id], [attribute_name], [attribute_type], [category_id]) VALUES (31, N'HDD', N'type', 5)
SET IDENTITY_INSERT [dbo].[Attributes] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Brands] ON

INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (1, N'Apple', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (2, N'ASUS', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (3, N'Lenovo', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (4, N'Dell', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (5, N'HP', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (6, N'Acer', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (7, N'MSI', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (8, N'Gigabyte', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (9, N'LG', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (10, N'Samsung', 1, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (11, N'Apple', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (12, N'Samsung', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (13, N'Xiaomi', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (14, N'OPPO', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (15, N'Realme', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (16, N'Honor', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (17, N'TECNO', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (18, N'Infinix', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (19, N'Huawei', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (20, N'Lenovo', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (21, N'Vivo', 2, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (22, N'Technomous', 3, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (23, N'Dell', 3, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (24, N'HP', 3, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (25, N'Lenovo', 3, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (26, N'ASUS', 3, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (27, N'MSI', 3, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (28, N'Acer', 3, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (29, N'Logitech', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (30, N'Razer', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (31, N'Rapoo', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (32, N'HyperX', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (33, N'Corsair', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (34, N'Akko', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (35, N'DareU', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (36, N'Fuhlen', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (37, N'Sony', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (38, N'Anker', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (39, N'Baseus', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (40, N'Bose', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (41, N'Marshall', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (42, N'ATK', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (43, N'Tronsmart', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (44, N'Havit', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (45, N'ASUS', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (46, N'Apple', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (47, N'Xiaomi', 4, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (48, N'Intel', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (49, N'AMD', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (50, N'ASUS', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (51, N'MSI', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (52, N'Gigabyte', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (53, N'Kingston', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (54, N'Samsung', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (55, N'Corsair', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (56, N'WD', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (57, N'Kioxia', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (58, N'Colorful', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (59, N'PNY', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (60, N'Lexar', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (61, N'TeamGroup', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (62, N'ID-Cooling', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (63, N'Xigmatek', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (64, N'CoolerMaster', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (65, N'ASRock', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (66, N'DeepCool', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (67, N'Antec', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (68, N'AOC', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (69, N'ViewSonic', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (70, N'Crucial', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (71, N'MIK', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (72, N'Philips', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (73, N'GSkill', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (74, N'Jonsbo', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (75, N'Inno3D', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (76, N'AORUS', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (77, N'Magic', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (78, N'Adata', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (79, N'Leadtek', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (80, N'LG', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (81, N'Dell', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (82, N'Xiaomi', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (83, N'HP', 5, 1)
INSERT [dbo].[Brands] ([brand_id], [brand_name], [category_id], [status_brand]) VALUES (84, N'SanDisk', 5, 1)
SET IDENTITY_INSERT [dbo].[Brands] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Cart] ON

INSERT [dbo].[Cart] ([cart_id], [user_id], [product_id], [quantity]) VALUES (5, 4, 1, 2)
INSERT [dbo].[Cart] ([cart_id], [user_id], [product_id], [quantity]) VALUES (6, 4, 45, 1)
INSERT [dbo].[Cart] ([cart_id], [user_id], [product_id], [quantity]) VALUES (7, 5, 118, 1)
INSERT [dbo].[Cart] ([cart_id], [user_id], [product_id], [quantity]) VALUES (8, 5, 117, 1)
INSERT [dbo].[Cart] ([cart_id], [user_id], [product_id], [quantity]) VALUES (9, 4, 80, 1)
INSERT [dbo].[Cart] ([cart_id], [user_id], [product_id], [quantity]) VALUES (11, 5, 24, 1)
INSERT [dbo].[Cart] ([cart_id], [user_id], [product_id], [quantity]) VALUES (19, 1, 47, 1)
SET IDENTITY_INSERT [dbo].[Cart] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Categories] ON

INSERT [dbo].[Categories] ([category_id], [category_name]) VALUES (1, N'Laptop')
INSERT [dbo].[Categories] ([category_id], [category_name]) VALUES (2, N'Điện thoại, Tablet')
INSERT [dbo].[Categories] ([category_id], [category_name]) VALUES (3, N'PC - Máy tính bàn')
INSERT [dbo].[Categories] ([category_id], [category_name]) VALUES (4, N'Phụ kiện')
INSERT [dbo].[Categories] ([category_id], [category_name]) VALUES (5, N'Linh kiện')
SET IDENTITY_INSERT [dbo].[Categories] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Feedback] ON

INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (187, 1, 2, 5, N'Màn hình đẹp, chiến game cực mượt!', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (188, 2, 3, 4, N'Giao hàng nhanh, đóng gói cẩn thận chu đáo.', 1, 0, 1, CAST(N'2026-07-16T11:30:00.000' AS DateTime), CAST(N'2026-07-16T11:30:00.000' AS DateTime), 5, 1)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (189, 1, 4, 5, N'Sản phẩm chất lượng vượt mong đợi, sẽ ủng hộ dài dài.', 1, 1, 1, CAST(N'2026-07-17T09:15:00.000' AS DateTime), CAST(N'2026-07-17T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (190, 3, 5, 3, N'Sản phẩm dùng ổn nhưng thời gian giao hàng hơi chậm.', 1, 0, 1, CAST(N'2026-07-18T14:20:00.000' AS DateTime), CAST(N'2026-07-18T14:20:00.000' AS DateTime), 1, 2)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (191, 2, 6, 5, N'Rất hài lòng với trải nghiệm mua hàng tại đây!', 1, 0, 1, CAST(N'2026-07-19T16:45:00.000' AS DateTime), CAST(N'2026-07-19T16:45:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (192, 4, 7, 4, N'Giá cả hợp lý, chất lượng xứng đáng với giá tiền.', 1, 0, 1, CAST(N'2026-07-20T08:10:00.000' AS DateTime), CAST(N'2026-07-20T08:10:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (193, 3, 8, 5, N'Giao diện mượt, tư vấn nhiệt tình.', 0, 0, 1, CAST(N'2026-07-21T19:00:00.000' AS DateTime), CAST(N'2026-07-21T19:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (194, 5, 9, 2, N'Hàng nhận được bị móp vỏ hộp một chút, cần cải thiện khâu vận chuyển.', 1, 0, 1, CAST(N'2026-07-22T13:25:00.000' AS DateTime), CAST(N'2026-07-22T13:25:00.000' AS DateTime), 0, 4)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (195, 1, 10, 5, N'Đội ngũ hỗ trợ kỹ thuật rất tận tâm, 10/10 điểm!', 1, 0, 1, CAST(N'2026-07-23T15:50:00.000' AS DateTime), CAST(N'2026-07-23T15:50:00.000' AS DateTime), 15, 1)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (196, 4, 11, 4, N'Sản phẩm đúng như mô tả trên website.', 1, 0, 1, CAST(N'2026-07-24T10:05:00.000' AS DateTime), CAST(N'2026-07-24T10:05:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (197, 2, 12, 5, N'Shop tư vấn siêu nhanh và thân thiện.', 1, 0, 1, CAST(N'2026-07-25T17:40:00.000' AS DateTime), CAST(N'2026-07-25T17:40:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (198, 5, 13, 5, N'Sẽ giới thiệu cho bạn bè và người thân cùng mua.', 1, 0, 1, CAST(N'2026-07-26T20:15:00.000' AS DateTime), CAST(N'2026-07-26T20:15:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (199, 3, 14, 4, N'Mọi thứ đều ổn, hy vọng shop ra thêm nhiều khuyến mãi.', 1, 2, 1, CAST(N'2026-07-27T11:00:00.000' AS DateTime), CAST(N'2026-07-27T12:30:00.000' AS DateTime), 3, 1)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (200, 1, 15, 5, N'Tuyệt vời! 5 sao chất lượng.', 1, 0, 1, CAST(N'2026-07-28T09:00:00.000' AS DateTime), CAST(N'2026-07-28T09:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (201, 1, 2, 5, N'Màn hình đẹp, chiến game cực mượt!', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (202, 2, 3, 5, N'Tầm giá này cấu hình khá ổn, máy chạy hơi nóng tí.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (203, 3, 4, 5, N'Pin trâu khủng khiếp, mỏng nhẹ mang đi làm rất tiện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (204, 4, 5, 3, N'Phù hợp làm văn phòng, phím gõ êm.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (205, 5, 6, 5, N'Khung titan nhẹ hẳn, camera zoom cực nét.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (206, 6, 7, 5, N'Màn hình phẳng dùng thích hơn S23, S-Pen rất tiện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (207, 7, 8, 5, N'Hiệu năng quá thừa vãi với nhu cầu vẽ lướt web.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (208, 8, 9, 4, N'P/P quá tốt cho bộ PC tầm trung.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (209, 9, 10, 5, N'Trùm gaming hiện tại, fps cực ổn định.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (210, 10, 11, 5, N'Cắm phát nhận bus ngay, tản nhiệt đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (211, 11, 12, 4, N'Tốc độ load game và Win siêu nhanh.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (212, 12, 13, 5, N'Cấu hình sẵn chuẩn, về chỉ việc xài.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (213, 13, 14, 5, N'Keycap PBT gõ thích tay, màu hoài cổ đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (214, 14, 15, 3, N'Tản nhiệt tạm ổn, card 4060 cân tốt mọi game.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (215, 15, 9, 4, N'Thiết kế hầm hố, màn hình 16 inch sắc nét.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (216, 16, 2, 5, N'Nhẹ nhàng, màu bạc mạ vỏ nhôm sang trọng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (217, 17, 3, 5, N'Máy mỏng nhẹ, pin được tầm 5-6 tiếng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (218, 18, 4, 5, N'Cấu hình ngon trong tầm giá, camera đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (219, 19, 5, 4, N'Sạc siêu nhanh, màn hình 120Hz mượt mà.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (220, 20, 6, 5, N'Card mát, ít tốn điện, chiến game 2K ổn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (221, 21, 7, 5, N'Thương hiệu uy tín, chất lượng miễn bàn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (222, 22, 8, 4, N'Tốc độ đọc ghi chuẩn NVMe Gen 4, giá hợp lý.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (223, 23, 9, 5, N'LED Chroma đỉnh cao, switch Razer gõ sướng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (224, 24, 10, 5, N'Cầm ôm tay, nút bấm giòn, pin lâu.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 1)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (225, 25, 11, 4, N'Tấm nền IPS màu đẹp, 144Hz đá PES mượt.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (226, 26, 12, 5, N'Màu chuẩn cho thiết kế đồ họa, chuẩn sRGB.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (227, 27, 13, 5, N'Mát máy hẳn, LED ARGB vừa đủ đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (228, 28, 14, 4, N'Mặt kính nhìn sang, airflow ổn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (229, 29, 15, 5, N'Thông thoáng, lắp linh kiện dễ dàng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (230, 30, 9, 5, N'Form tay to cầm rất đã, nút thay switch tiện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (231, 31, 2, 5, N'Chống ồn bá đạo, âm bass ấm.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (232, 32, 3, 5, N'Đệm tai êm, micro nói rõ ràng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (233, 33, 4, 4, N'Nguồn VRM mát, đủ cổng kết nối.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (234, 34, 5, 5, N'Wifi bắt sóng khỏe, thiết kế tản nhiệt giáp to.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (235, 35, 6, 5, N'Đầy đủ tính năng cao cấp cho OC.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (236, 36, 7, 5, N'Cân ngọt game 2K tối đa setting.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (237, 37, 8, 4, N'Gọn gàng, vừa vặn với vỏ case mATX.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (238, 38, 9, 4, N'Giá tốt cho game thủ hệ AMD.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (239, 39, 10, 5, N'Dòng Nitro quốc dân, tản nhiệt tốt hơn bản cũ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (240, 40, 11, 5, N'Màn 16:10 ngon rộng rãi, phím bấm nảy.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (241, 41, 12, 5, N'Màn OLED 3.5K siêu đẹp, thiết kế đỉnh cao.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (242, 42, 13, 5, N'Bàn phím Legion gõ đỉnh nhất laptop gaming.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (243, 43, 14, 4, N'Cấu hình cực ngon trong tầm giá 20 củ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (244, 44, 15, 5, N'Màu mới đẹp, chip M3 xử lý video mượt.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (245, 45, 9, 4, N'Phù hợp sinh viên học tập, làm việc nhẹ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (246, 46, 2, 4, N'Máy đồng bộ chạy êm, ổn định.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (247, 47, 3, 5, N'Cổng Type-C tiện lợi, màn Dynamic Island đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (248, 48, 4, 5, N'Màn hình phụ to dùng rất thích, gập gọn gàng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (249, 49, 5, 4, N'Sạc 67W cực nhanh, chụp chân dung ảo diệu.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (250, 50, 6, 5, N'Camera Leica chụp bá đạo, cấu hình đụng trần.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (251, 51, 7, 5, N'Chip M1 cân mượt mọi app nặng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (252, 52, 8, 4, N'Kèm bút S-Pen vẽ tiện, chống nước ngon.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (253, 53, 9, 5, N'Xử lý đồ họa Render vô tư.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (254, 54, 10, 4, N'Đi kèm tản nhiệt dùng tốt, tiết kiệm điện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (255, 55, 11, 5, N'LED siêu đẹp, hiệu năng không cần bàn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (256, 56, 12, 5, N'Màu trắng ngọc trinh build PC siêu hợp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (257, 57, 13, 4, N'Giá mềm mà vẫn chuẩn Z790 cao cấp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (258, 58, 14, 5, N'Cáp rời gọn gàng, chuẩn ATX 3.0 ngon.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (259, 59, 15, 5, N'Màn hình hiển thị temp tiện theo dõi.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (260, 60, 9, 4, N'Bus cao, bus 6000 chạy ổn định.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (261, 61, 2, 5, N'Dung lượng to, tốc độ chuẩn Gen 4 xé gió.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (262, 62, 3, 5, N'Bể cá rộng rãi, giấu dây thoải mái.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (263, 63, 4, 4, N'Kết nối 3 chế độ mượt, switch êm.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (264, 64, 5, 4, N'Giá hạt dẻ cho người bắt đầu chơi phím cơ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (265, 65, 6, 5, N'Siêu nhẹ 60g, vẩy sơn cực chuẩn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (266, 66, 7, 5, N'Form ergonomy siêu ôm tay.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (267, 67, 8, 5, N'Pin siêu trâu xài cả tuần chưa hết.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (268, 68, 9, 5, N'Nhỏ gọn, bass chắc, nghe acoustic cực chill.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (269, 69, 10, 5, N'IPS Black tương phản tốt, đồ họa chuẩn đét.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (270, 70, 11, 4, N'165Hz IPS ngon nhất phân khúc bình dân.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (271, 71, 12, 5, N'Màu sắc chính xác, chuẩn màu đồ họa Pantone.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (272, 72, 13, 5, N'Chip Ultra mới tiết kiệm pin, màn OLED siêu đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (273, 73, 14, 4, N'Màn 16 inch rộng rãi, tản nhiệt cải tiến.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (274, 74, 15, 4, N'Mỏng nhẹ thời trang, văn phòng rất hợp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (275, 75, 9, 5, N'Màn OLED 2.8K nét căng, nhẹ tênh.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (276, 76, 2, 5, N'Màn hình cảm ứng mượt, xoay gập tiện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (277, 77, 3, 4, N'Bộ PC gaming tầm trung quá ổn định.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (278, 78, 4, 5, N'Dùng ổn định, giá hiện tại đã quá tốt.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (279, 79, 5, 5, N'Khung kim loại sang trọng, pin trâu.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (280, 80, 6, 4, N'Màn 120Hz viền mỏng đẹp trong tầm giá.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (281, 81, 7, 4, N'Tính năng AI thú vị, chụp ảnh đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (282, 82, 8, 5, N'Siêu mỏng, màn Tandem OLED bá đạo.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (283, 83, 9, 5, N'Màn 144Hz chơi game hay xem phim đều phê.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (284, 84, 10, 5, N'Gamer lựa chọn hàng đầu gen 14.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (285, 85, 11, 5, N'Cân tốt công việc đồ họa đa nhân.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (286, 86, 12, 5, N'Tản Windforce làm mát rất hiệu quả.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (287, 87, 13, 3, N'Giải pháp chống cháy game nhẹ giá rẻ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (288, 88, 14, 5, N'Trùm cuối dòng ROG, build chất khỏi bàn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (289, 89, 15, 4, N'Giá hợp lý, đủ tính năng cho dàn máy văn phòng/gaming nhẹ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (290, 90, 9, 5, N'LED RGB sáng đẹp, hiệu năng cực cao.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (291, 91, 2, 5, N'Nhanh nhất hiện tại, đọc file cực lẹ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (292, 92, 3, 4, N'SSD Gen4 giá cực kỳ tiếp cận.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (293, 93, 4, 5, N'Chuẩn ATX 3.0 với cáp 12VHPWR cắm tiện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (294, 94, 5, 4, N'Nguồn bình dân quốc dân, chạy bền.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (295, 95, 6, 5, N'Màn LCD nét, fan Noctua mát rượi.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (296, 96, 7, 5, N'Màu trắng xinh xắn, quạt Halo sáng đẹp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (297, 97, 8, 4, N'Bể cá mATX nhỏ gọn để bàn rất xinh.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (298, 98, 9, 5, N'Rapid Trigger nhận diện siêu nhạy.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (299, 99, 10, 5, N'Tần số 8000Hz cho game thủ chuyên nghiệp.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (300, 100, 11, 5, N'Chuột không dây quốc dân, pin xài nửa năm.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (301, 101, 12, 5, N'Trọng lượng siêu nhẹ, cầm chắc chắn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (302, 102, 13, 4, N'Chống ồn ổn, mút tai đeo nhẹ đầu.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (303, 103, 14, 5, N'Bé tẹo teo mà bass đập nẩy lửa.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (304, 104, 15, 4, N'Màn văn phòng chuẩn chỉnh, viền mỏng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (305, 105, 1, 4, N'Bảo vệ mắt tốt, có lớp kháng khuẩn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (306, 106, 2, 4, N'Chân đế linh hoạt nâng hạ dễ dàng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (307, 107, 3, 5, N'Quái vật đồ họa, làm video 8K phơ phơ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (308, 108, 4, 5, N'Màn rộng xem phim làm việc thoải mái.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (309, 109, 5, 4, N'Hàng refurbished mà như mới, tiết kiệm khoản tiền lớn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (310, 110, 6, 5, N'Huyền thoại M1 vẫn đáp ứng rất tốt nhu cầu cơ bản.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (311, 111, 7, 5, N'Tỉ lệ 16:18 độc lạ, lập trình viết code thích mê.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (312, 112, 8, 5, N'Tối giản vuông vức, dành cho dân sáng tạo.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (313, 113, 9, 5, N'Xung nhịp khủng 6.2GHz, tản nhiệt phải thật ngon.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (314, 114, 10, 5, N'Màu trắng sang trọng, tích hợp VisionLINK.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (315, 115, 11, 5, N'Màn OLED báo công suất tiêu thụ điện cực cool.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (316, 116, 12, 4, N'Vuốt chạm mượt trên macOS, thiết kế tinh tế.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (317, 117, 13, 5, N'Dùng với Mac thì sướng hơn dùng chuột nhiều.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (318, 118, 14, 5, N'Âm thanh vòm đắm chìm, chống ồn vô địch.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (319, 119, 15, 5, N'Kích thước vừa tay, camera 3x nét căng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (320, 120, 9, 5, N'Màn QHD+ nét lịm, AI hỗ trợ công việc tiện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (321, 121, 2, 4, N'Pin bền, camera chụp thể thao bắt khoảnh khắc nhanh.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (322, 122, 3, 5, N'Màn OLED mỏng dính, xem phim xuất sắc.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (323, 123, 4, 4, N'Màn 120Hz mượt, bút đi kèm rất nhạy.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (324, 124, 5, 5, N'Kính cong uốn lượn nhìn độc độc lạ lạ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (325, 125, 6, 5, N'Case siêu to khổng lồ, hầm hố nhất phân khúc.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (326, 126, 7, 4, N'Nhỏ gọn, chống nước mang đi lại yên tâm.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (327, 127, 8, 5, N'Chạy NAS êm ái, hoạt động 24/7 ổn định.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (328, 128, 9, 5, N'Card 4070 cân tốt mọi thể loại AAA.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (329, 129, 10, 4, N'Màn hình tần số quét cao, phím bấm êm.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (330, 130, 11, 4, N'Màn 16 inch tỉ lệ 16:10 rộng hơn bản G5.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (331, 131, 12, 5, N'Thiết kế hầm hố chuẩn Gaming, tản nhiệt tốt.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (332, 132, 13, 5, N'Đúng chất Alienware cao cấp, đắt xắt ra miếng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (333, 133, 14, 4, N'Đèn Aura chiếu sáng chụp đêm rất tự nhiên.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (334, 134, 15, 4, N'Sạc 80W quá nhanh cho phân khúc giá rẻ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (335, 135, 9, 5, N'Camera ống kính Zeiss chụp ảnh đỉnh cao.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (336, 136, 2, 5, N'Màn hình siêu bền đập hạt dẻ không vỡ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (337, 137, 3, 4, N'Camera 200MP nét, màn hình khử nhấp nháy tốt.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (338, 138, 4, 5, N'Máy bộ công ty xài bền bỉ nhiều năm.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (339, 139, 5, 4, N'Gọn gàng trên bàn làm việc văn phòng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (340, 140, 6, 4, N'Có sẵn Wifi BT rất tiện lợi.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (341, 141, 7, 3, N'Giá rẻ cho học sinh học trực tuyến.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (342, 142, 8, 4, N'Cấu hình i5 mượt mà công việc văn phòng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (343, 143, 9, 4, N'4 nhân 8 luồng quá đủ cho máy phổ thông.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (344, 144, 10, 5, N'Card tích hợp Radeon 760M chơi game eSport không cần VGA rời.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 12, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (345, 145, 11, 5, N'VRAM 24GB chiến game 4K xả ga.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (346, 146, 12, 5, N'Build PC tone trắng giá hợp lý.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (347, 147, 13, 4, N'Chạy êm, nhiệt độ mát mẻ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (348, 148, 14, 5, N'Hỗ trợ chuẩn Wifi 7 mới nhất hiện nay.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (349, 149, 15, 4, N'Main quốc dân cho các dàn máy văn phòng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (350, 150, 9, 4, N'Nguồn cân tốt dàn i5 + RTX 4060Ti.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (351, 151, 2, 5, N'Rapid Trigger đá Valorant bá đạo.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (352, 152, 3, 5, N'Gasket mount gõ êm tai, âm hay.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (353, 153, 4, 4, N'Switch quang học không sợ double click.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (354, 154, 5, 5, N'Nút bấm bất tử, xài mãi không hỏng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (355, 155, 6, 3, N'Giá rẻ, vừa tay, LED vừa đủ dùng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (356, 156, 7, 4, N'Chống ồn ổn định, âm thanh trong trẻo.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (357, 157, 8, 4, N'Loa quẩy quẩy ngoài trời chống nước ngon.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (358, 158, 9, 5, N'Pin trâu, tiếng bass chắc nịch.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (359, 159, 10, 4, N'Tấm nền VA màu đen sâu, 144Hz chơi game ổn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (360, 160, 11, 5, N'Màn cong 2K siêu rộng, xem phim phê lòi.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (361, 161, 12, 4, N'Màu trắng bạc thanh lịch, làm việc dễ chịu.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (362, 162, 13, 4, N'Chân đế linh hoạt, bảo vệ mắt tốt.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (363, 163, 14, 4, N'Bể cá giá học sinh sinh viên.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 9, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (364, 164, 15, 4, N'Sẵn 3 fan LED thông thoáng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (365, 165, 9, 4, N'Thép dày dặn, lọc bụi dễ tháo vệ sinh.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 15, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (366, 166, 2, 5, N'Rộng rãi thoải mái lắp tản nước 360.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 18, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (367, 167, 3, 5, N'Tản quốc dân giá rẻ mát mẻ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 1, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (368, 168, 4, 5, N'Ngoại hình đẹp, bé xinh cho ca mATX.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 4, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (369, 169, 5, 4, N'Gia công ổn trong tầm giá hơn 300k.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 7, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (370, 170, 6, 5, N'Laptop 16 inch mà nhẹ chưa đến 1.3kg, quá ấn tượng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 10, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (371, 171, 7, 5, N'Nồi đồng cối đá, dòng doanh nghiệp bền bỉ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 13, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (372, 172, 8, 4, N'Vỏ nhôm chắc chắn, cấu hình i5 H-series mạnh.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 16, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (373, 173, 9, 4, N'Giá mềm cho học sinh gaming nhẹ.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 19, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (374, 174, 10, 4, N'Nhỏ gọn tiết kiệm diện tích bàn làm việc.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 2, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (375, 175, 11, 5, N'Bé tí bằng cái hộp cơm, treo sau màn hình ok.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 5, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (376, 176, 12, 4, N'Mát mẻ, đáp ứng tốt FIFA và LoL.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 8, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (377, 177, 13, 4, N'Không nguồn phụ, cắm máy bộ văn phòng dùng luôn.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 11, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (378, 178, 14, 5, N'Chuyên dụng thiết kế CAD, rất tiết kiệm điện.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 14, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (379, 179, 15, 4, N'Card lùn cho máy bộ mỏng.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 17, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (380, 180, 9, 4, N'Huyền thoại net ngày xưa, bền vô địch.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 0, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (381, 181, 2, 5, N'Siêu mỏng gõ êm, chuyển đổi giữa PC và iPad nhanh.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 3, 0)
INSERT [dbo].[Feedback] ([feedback_id], [product_id], [user_id], [rating], [comment], [is_purchased], [edit_count], [status_fb], [created_at], [updated_at], [likes], [dislikes]) VALUES (382, 182, 3, 3, N'Phối màu cá tính, switch cơ gõ nảy tay.', 1, 0, 1, CAST(N'2026-07-15T10:00:00.000' AS DateTime), CAST(N'2026-07-15T10:00:00.000' AS DateTime), 6, 0)
SET IDENTITY_INSERT [dbo].[Feedback] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[FeedbackReactions] ([feedback_id], [user_id], [reaction_type], [created_at]) VALUES (224, 5, -1, CAST(N'2026-08-11T21:41:32.157' AS DateTime))
INSERT [dbo].[FeedbackReactions] ([feedback_id], [user_id], [reaction_type], [created_at]) VALUES (247, 5, -1, CAST(N'2026-08-11T21:35:19.473' AS DateTime))
INSERT [dbo].[FeedbackReactions] ([feedback_id], [user_id], [reaction_type], [created_at]) VALUES (360, 5, -1, CAST(N'2026-08-11T21:34:21.613' AS DateTime))
INSERT [dbo].[FeedbackReactions] ([feedback_id], [user_id], [reaction_type], [created_at]) VALUES (364, 5, 1, CAST(N'2026-08-11T21:34:07.557' AS DateTime))
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[OrderDetails] ([order_id], [product_id], [price], [quantity]) VALUES (1, 138, 15800000.0000, 1)
INSERT [dbo].[OrderDetails] ([order_id], [product_id], [price], [quantity]) VALUES (2, 36, 18900000.0000, 1)
INSERT [dbo].[OrderDetails] ([order_id], [product_id], [price], [quantity]) VALUES (2, 96, 950000.0000, 1)
INSERT [dbo].[OrderDetails] ([order_id], [product_id], [price], [quantity]) VALUES (3, 1, 35990000.0000, 1)
INSERT [dbo].[OrderDetails] ([order_id], [product_id], [price], [quantity]) VALUES (3, 3, 19992000.0000, 1)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Orders] ON

INSERT [dbo].[Orders] ([order_id], [user_id], [order_date], [total_money], [status_od], [shipping_address], [payment_method], [tracking_number], [cancel_reason]) VALUES (1, 1, CAST(N'2026-07-05' AS Date), 15800000.0000, N'Đã giao', N'Trụ sở Technomous', N'Tiền mặt', NULL, NULL)
INSERT [dbo].[Orders] ([order_id], [user_id], [order_date], [total_money], [status_od], [shipping_address], [payment_method], [tracking_number], [cancel_reason]) VALUES (2, 3, CAST(N'2026-07-06' AS Date), 19850000.0000, N'Đang chờ xử lý', N'Tân An, TP.Cần Thơ', N'Chuyển khoản', NULL, NULL)
INSERT [dbo].[Orders] ([order_id], [user_id], [order_date], [total_money], [status_od], [shipping_address], [payment_method], [tracking_number], [cancel_reason]) VALUES (3, 1, CAST(N'2026-08-11' AS Date), 55982000.0000, N'Đang chờ xử lý', N'Trụ sở Technomous', N'Tiền mặt', NULL, NULL)
SET IDENTITY_INSERT [dbo].[Orders] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (1, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (1, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (1, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (2, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (2, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (2, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (3, 4)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (4, 1)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (4, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (5, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (5, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (6, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (7, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (7, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (8, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (9, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (10, 23)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (11, 24)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (12, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (13, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (14, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (14, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (14, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (15, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (15, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (15, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (16, 1)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (16, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (17, 1)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (17, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (19, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (19, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (20, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (21, 23)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (22, 24)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (23, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (24, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (30, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (31, 19)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (32, 19)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (33, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (34, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (35, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (36, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (37, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (38, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (39, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (39, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (39, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (40, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (40, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (40, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (42, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (42, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (42, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (46, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (50, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (50, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (52, 12)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (53, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (54, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (55, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (56, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (57, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (59, 29)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (60, 23)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (61, 24)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (63, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (64, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (65, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (66, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (67, 19)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (72, 4)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (73, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (73, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (73, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (74, 1)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (74, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (75, 4)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (76, 4)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (77, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (81, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (81, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (82, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (82, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (84, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (85, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (86, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (87, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (88, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (89, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (90, 23)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (91, 24)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (92, 24)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (98, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (99, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (100, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (101, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (102, 19)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (108, 4)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (110, 4)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (112, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (113, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (114, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (116, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (119, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (119, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (121, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (121, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (122, 12)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (123, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (123, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (126, 24)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (128, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (128, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (128, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (129, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (129, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (129, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (132, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (132, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (132, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (135, 7)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (135, 11)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (140, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (141, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (142, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (143, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (144, 22)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (145, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (146, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (147, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (148, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (149, 25)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (151, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (152, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (153, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (154, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (155, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (156, 19)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (170, 4)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (171, 1)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (171, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (172, 1)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (172, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (173, 2)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (173, 8)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (173, 13)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (175, 15)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (176, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (177, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (178, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (179, 26)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (180, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (181, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (182, 18)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (183, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (184, 17)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (185, 19)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (186, 19)
INSERT [dbo].[ProductAttributes] ([product_id], [attribute_id]) VALUES (187, 19)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[ProductImages] ON

INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (1, 1, N'images/products/Laptop_ASUS_ROG_Strix_G16_2024.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (2, 2, N'images/products/Laptop_Gaming_HP_Victus_15.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (3, 3, N'images/products/MacBook_Air_M2_13_inch.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (4, 4, N'images/products/Laptop_Dell_Vostro_3520.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (5, 5, N'images/products/iPhone_15_Pro_Max_256GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (6, 6, N'images/products/Samsung_Galaxy_S24_Ultra.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (7, 7, N'images/products/iPad_Pro_M2_11_inch_Wi-Fi.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (8, 8, N'images/products/CPU_Intel_Core_i5-13400F.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (9, 9, N'images/products/CPU_AMD_Ryzen_7_7800X3D.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (10, 10, N'images/products/RAM_Kingston_FURY_Beast_16GB_DDR4.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (11, 11, N'images/products/O_cung_SSD_Samsung_980_Pro_1TB_M.2_NVMe.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (12, 12, N'images/products/PC_Gaming_Technomous_G01.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (13, 13, N'images/products/Ban_phim_co_Akko_3087_v2_Steam_Engine.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (14, 14, N'images/products/Laptop_MSI_Katana_15_B13VFK.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (15, 15, N'images/products/Laptop_Acer_Predator_Helios_Neo_16.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (16, 16, N'images/products/Laptop_HP_Pavilion_15_eg2082TU.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (17, 17, N'images/products/Laptop_Lenovo_Ideapad_Slim_3_15IAH8.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (18, 18, N'images/products/Samsung_Galaxy_S23_FE.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (19, 19, N'images/products/Xiaomi_Redmi_Note_13_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (20, 20, N'images/products/VGA_MSI_RTX_4060_Ti_Ventus_2X.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (21, 21, N'images/products/Ram_Corsair_Vengeance_LPX_16GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (22, 22, N'images/products/O_cung_SSD_WD_Blue_SN580_1TB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (23, 23, N'images/products/Ban_phim_co_Razer_BlackWidow_V4_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (24, 24, N'images/products/Chuot_Logitech_G502_X_Plus_Wireless.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (25, 25, N'images/products/Man_hinh_LG_UltraGear_27GN800.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (26, 26, N'images/products/Man_hinh_ASUS_ProArt_PA278QV.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (27, 27, N'images/products/Tan_nhiet_nuoc_ID-Cooling_Frostflow_X_240.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (28, 28, N'images/products/Vo_case_Xigmatek_Infinity_Neon.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (29, 29, N'images/products/Vo_case_Cooler_Master_MasterBox_MB511.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (30, 30, N'images/products/Chuot_gaming_Asus_ROG_Gladius_III.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (31, 31, N'images/products/Tai_nghe_Sony_WH-1000XM4.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (32, 32, N'images/products/Tai_nghe_Gaming_Corsair_HS55_Surround.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (33, 33, N'images/products/Mainboard_ASUS_TUF_GAMING_B760M-PLUS.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (34, 34, N'images/products/Mainboard_MSI_MAG_B760_MORTAR_WIFI.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (35, 35, N'images/products/Mainboard_Gigabyte_Z790_AORUS_ELITE_AX.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (36, 36, N'images/products/VGA_Gigabyte_RTX_4070_SUPER_WINDFORCE.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (37, 37, N'images/products/VGA_ASUS_Dual_GeForce_RTX_4060.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (38, 38, N'images/products/VGA_MSI_Radeon_RX_7600_MECH_2X.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (39, 39, N'images/products/Laptop_Acer_Nitro_5_AN515-58-5935.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (40, 40, N'images/products/Laptop_ASUS_TUF_Gaming_F16.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (41, 41, N'images/products/Laptop_Dell_XPS_15_9530.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (42, 42, N'images/products/Laptop_Lenovo_Legion_Slim_5_16IRH8.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (43, 43, N'images/products/Laptop_Gigabyte_G5_KF.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (44, 44, N'images/products/MacBook_Pro_14_M3_2024.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (45, 45, N'images/products/Laptop_ASUS_Vivobook_14_X1404VA.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (46, 46, N'images/products/PC_Van_Phong_HP_ProTower_280_G9.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (47, 47, N'images/products/iPhone_15_128GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (48, 48, N'images/products/Samsung_Galaxy_Z_Flip5_256GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (49, 49, N'images/products/Oppo_Reno11_5G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (50, 50, N'images/products/Xiaomi_14_Ultra.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (51, 51, N'images/products/iPad_Air_5_M1_Wi-Fi_64GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (52, 52, N'images/products/Samsung_Galaxy_Tab_S9_FE.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (53, 53, N'images/products/CPU_Intel_Core_i7-14700K.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (54, 54, N'images/products/CPU_AMD_Ryzen_5_7600.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (55, 55, N'images/products/VGA_ASUS_ROG_Strix_RTX_4080_Super.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (56, 56, N'images/products/VGA_Colorful_iGame_RTX_4060_Ti_Ultra_W_OC.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (57, 57, N'images/products/Mainboard_ASRock_Z790_Pro_RS.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (58, 58, N'images/products/Nguon_Corsair_RM850e_850W_80_Plus_Gold.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (59, 59, N'images/products/Tan_nhiet_khi_DeepCool_AK620_Digital.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (60, 60, N'images/products/Ram_Lexar_Ares_RGB_32GB_(2x16GB)_DDR5_6000MHz.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (61, 61, N'images/products/SSD_Kingston_KC3000_2TB_PCIe_4.0_NVMe.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (62, 62, N'images/products/Vo_Case_Antec_C8-Black.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (63, 63, N'images/products/Ban_phim_co_AKKO_3098B_Multi-mode_Dracula_Castle.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (64, 64, N'images/products/Ban_phim_co_DareU_EK75_White_Black.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (65, 65, N'images/products/Chuot_Logitech_G_Pro_X_Superlight_2.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (66, 66, N'images/products/Chuot_Razer_DeathAdder_V3_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (67, 67, N'images/products/Tai_nghe_Marshall_Major_IV.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (68, 68, N'images/products/Loa_Bluetooth_Marshall_Emberton_II.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (69, 69, N'images/products/Man_hinh_Dell_UltraSharp_U2723QE.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (70, 70, N'images/products/Man_hinh_AOC_24G2SP.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (71, 71, N'images/products/Man_hinh_ViewSonic_VP2756-2K.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (72, 72, N'images/products/Laptop_ASUS_Zenbook_14_OLED_UX3405.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (73, 73, N'images/products/Laptop_HP_Victus_16_2024.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (74, 74, N'images/products/Laptop_MSI_Modern_15_B13M.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (75, 75, N'images/products/Laptop_Acer_Swift_Go_14.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (76, 76, N'images/products/Laptop_Lenovo_Yoga_Slim_7i_Gen_9.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (77, 77, N'images/products/PC_Gaming_Technomous_G02.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (78, 78, N'images/products/iPhone_14_128GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (79, 79, N'images/products/Samsung_Galaxy_A55_5G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (80, 80, N'images/products/Xiaomi_Redmi_Note_13.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (81, 81, N'images/products/Oppo_Reno12_Pro_5G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (82, 82, N'images/products/iPad_Pro_M4_11_inch_2024.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (83, 83, N'images/products/May_tinh_bang_Xiaomi_Pad_6.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (84, 84, N'images/products/CPU_Intel_Core_i514600K.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (85, 85, N'images/products/CPU_AMD_Ryzen_9_7900X.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (86, 86, N'images/products/VGA_Gigabyte_RTX_4070_Ti_Gaming_OC.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (87, 87, N'images/products/VGA_MSI_RTX_3050_Ventus_2X_XS.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (88, 88, N'images/products/Mainboard_ASUS_ROG_MAXIMUS_Z790_HERO.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (89, 89, N'images/products/Mainboard_MSI_PRO_B760MA_WIFI.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (90, 90, N'images/products/Ram_GSkill_Trident_Z5_RGB_32GB_2x16GB_6000MHz.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (91, 91, N'images/products/SSD_Samsung_990_Pro_2TB_M2_NVMe.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (92, 92, N'images/products/SSD_Crucial_P3_Plus_1TB_Gen4.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (93, 93, N'images/products/Nguon_MSI_MAG_A750GL_750W_80_Plus_Gold.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (94, 94, N'images/products/Nguon_Gigabyte_P650B_650W_80_Plus_Bronze.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (95, 95, N'images/products/Tan_nhiet_nuoc_ASUS_ROG_RYUJIN_III_360_ARGB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (96, 96, N'images/products/Tan_nhiet_khi_Cooler_Master_Hyper_212_Halo_White.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (97, 97, N'images/products/Vo_Case_Mik_LV12_Mini_Elite.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (98, 98, N'images/products/Ban_phim_Razer_Huntsman_V3_Pro_TKL.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (99, 99, N'images/products/Ban_phim_Corsair_K70_RGB_TKL_Champion_Series.png', 1)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (100, 100, N'images/products/Chuot_Logitech_G304_Lightspeed_Wireless.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (101, 101, N'images/products/Chuot_ASUS_ROG_Harpe_Ace_Aim_Lab_Edition.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (102, 102, N'images/products/Tai_nghe_Sony_WHCH720N.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (103, 103, N'images/products/Loa_Bluetooth_Sony_SRSXB100.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (104, 104, N'images/products/Man_hinh_LG_24MP60GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (105, 105, N'images/products/Man_hinh_ASUS_VY249HE_Eye_Care.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (106, 106, N'images/products/Man_hinh_Philips_272E1GAEZ.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (107, 107, N'images/products/MacBook_Pro_16_inch_M3_Max.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (108, 108, N'images/products/MacBook_Air_15_inch_M3_2024.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (109, 109, N'images/products/MacBook_Pro_14_inch_M2_Pro_Refurbished.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (110, 110, N'images/products/MacBook_Air_M1_8GB_256GB_Gold_Standard.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (111, 111, N'images/products/Man_hinh_LG_DualUp_28MQ780B.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (112, 112, N'images/products/VGA_ASUS_ProArt_RTX_4070_Ti_SUPER.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (113, 113, N'images/products/CPU_Intel_Core_i914900KS.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (114, 114, N'images/products/Mainboard_GIGABYTE_Z790_AERO_G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (115, 115, N'images/products/Nguon_ASUS_ROG_Thor_1000W_Platinum_II.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (116, 116, N'images/products/Chuot_Apple_Magic_Mouse_2_Black.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (117, 117, N'images/products/Ban_di_chuot_Apple_Magic_Trackpad_2.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (118, 118, N'images/products/Loa_Bose_QuietComfort_Ultra.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (119, 119, N'images/products/iPhone_15_Pro_128GB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (120, 120, N'images/products/Samsung_Galaxy_S24_Plus.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (121, 121, N'images/products/Honor_Magic6_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (122, 122, N'images/products/Huawei_MatePad_Pro_132.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (123, 123, N'images/products/Lenovo_Tab_P12_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (124, 124, N'images/products/Vo_Case_Jonsbo_TK1_White.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (125, 125, N'images/products/Vo_Case_ASUS_ROG_Hyperion_GR701.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (126, 126, N'images/products/O_cung_SSD_di_dong_SanDisk_Extreme_Pro_Portable_1TB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (127, 127, N'images/products/O_cung_HDD_WD_Red_Plus_4TB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (128, 128, N'images/products/Laptop_MSI_Pulse_15_B13VGK.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (129, 129, N'images/products/Laptop_GIGABYTE_AORUS_15_BKF.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (130, 130, N'images/products/Laptop_GIGABYTE_G6_KF_2024.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (131, 131, N'images/products/Laptop_Dell_G15_5530.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (132, 132, N'images/products/Laptop_Dell_Alienware_m16_R2.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (133, 133, N'images/products/Vivo_V30_5G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (134, 134, N'images/products/Vivo_Y100.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (135, 135, N'images/products/Vivo_X100_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (136, 136, N'images/products/Honor_X9b_5G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (137, 137, N'images/products/Honor_90_5G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (138, 138, N'images/products/May_tinh_de_ban_Dell_OptiPlex_7010_Tower.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (139, 139, N'images/products/May_tinh_bo_Dell_Inspiron_3020.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (140, 140, N'images/products/PC_Lenovo_IdeaCentre_3_07IRB8.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (141, 141, N'images/products/PC_Technomous_Office_Mini_T1.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (142, 142, N'images/products/PC_Technomous_Office_Pro_T2.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (143, 143, N'images/products/CPU_Intel_Core_i314100.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (144, 144, N'images/products/CPU_AMD_Ryzen_5_8600G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (145, 145, N'images/products/VGA_Asrock_Radeon_RX_7900_XTX_Phantom_Gamin.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (146, 146, N'images/products/VGA_Inno3D_RTX_4060_Twin_X2_OC_White.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (147, 147, N'images/products/VGA_PNY_RTX_4070_Super_Verto_Overclocked.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (148, 148, N'images/products/Mainboard_AORUS_Z790_ELITE_X_WIFI7.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (149, 149, N'images/products/Mainboard_GIGABYTE_H610M_H_V2.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (150, 150, N'images/products/Nguon_Cooler_Master_MWE_750_Bronze_V2.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (151, 151, N'images/products/Ban_phim_co_ATK68_Magnetic_Switch.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (152, 152, N'images/products/Ban_phim_co_ATK75_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (153, 153, N'images/products/Ban_phim_Fuhlen_Eraser.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (154, 154, N'images/products/Chuot_Fuhlen_G90_BlackPink.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (155, 155, N'images/products/Chuot_Rapoo_V20S_RGB.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (156, 156, N'images/products/Tai_nghe_Xiaomi_Buds_5.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (157, 157, N'images/products/Loa_Tronsmart_Bang_SE.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (158, 158, N'images/products/Loa_Bluetooth_Anker_Soundcore_Motion_Boom.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (159, 159, N'images/products/Man_hinh_Philips_242E1GAJ.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (160, 160, N'images/products/Man_hinh_Xiaomi_Mi_Curved_Gaming_Monitor_34.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (161, 161, N'images/products/Man_hinh_HP_M27fw_White.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (162, 162, N'images/products/Man_hinh_MSI_Modern_MD271P.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (163, 163, N'images/products/Vo_Case_Magic_Aqua_M.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (164, 164, N'images/products/Vo_Case_Magic_MIXTower.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (165, 165, N'images/products/Vo_Case_Adata_XPG_Invader.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (166, 166, N'images/products/Vo_Case_Adata_XPG_Cruiser.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (167, 167, N'images/products/Tan_nhiet_khi_Jonsbo_CR1000_Evo.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (168, 168, N'images/products/Tan_nhiet_khi_Jonsbo_CR1400_White.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (169, 169, N'images/products/Tan_nhiet_khi_Magic_One_M4.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (170, 170, N'images/products/Laptop_Acer_Swift_Edge_16_OLED.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (171, 171, N'images/products/Laptop_Dell_Latitude_5440.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (172, 172, N'images/products/Laptop_Lenovo_IdeaPad_Slim_5_14IAH8.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (173, 173, N'images/products/Laptop_Acer_Nitro_V_15_ANV1551.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (174, 174, N'images/products/May_tinh_bo_Dell_Vostro_3020_SFF-1.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (175, 175, N'images/products/PC_Lenovo_ThinkCentre_M70q_Gen_4.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (176, 176, N'images/products/VGA_Inno3D_RTX_3050_Twin_X2.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (177, 177, N'images/products/VGA_PNY_GeForce_GTX_1650_Single_Fan.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (178, 178, N'images/products/VGA_Leadtek_NVIDIA_RTX_A2000.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (179, 179, N'images/products/VGA_Leadtek_Quadro_T1000.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (180, 180, N'images/products/Ban_phim_Fuhlen_L411.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (181, 181, N'images/products/Ban_phim_khong_day_Rapoo_E9050G.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (182, 182, N'images/products/Ban_phim_co_Rapoo_V500_Pro_Yellow_Blue.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (183, 183, N'images/products/Chuot_Fuhlen_G90_Pro.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (184, 184, N'images/products/Chuot_Rapoo_M20_Plus_Wireless.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (185, 185, N'images/products/Tai_nghe_Bluetooth_Baseus_Bowie_EZ10.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (186, 186, N'images/products/Tai_nghe_Gaming_Havit_H2002D.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (187, 187, N'images/products/Tai_nghe_Havit_TW967.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (188, 188, N'images/products/Loa_Bluetooth_Tronsmart_Trip.png', 1)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (189, 1, N'images/products/Laptop_ASUS_ROG_Strix_G16_2024-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (190, 1, N'images/products/Laptop_ASUS_ROG_Strix_G16_2024-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (191, 1, N'images/products/Laptop_ASUS_ROG_Strix_G16_2024-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (192, 2, N'images/products/Laptop_Gaming_HP_Victus_15-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (193, 2, N'images/products/Laptop_Gaming_HP_Victus_15-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (194, 2, N'images/products/Laptop_Gaming_HP_Victus_15-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (198, 4, N'images/products/Laptop_Dell_Vostro_3520-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (199, 4, N'images/products/Laptop_Dell_Vostro_3520-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (200, 4, N'images/products/Laptop_Dell_Vostro_3520-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (201, 5, N'images/products/iPhone_15_Pro_Max_256GB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (202, 5, N'images/products/iPhone_15_Pro_Max_256GB-2.png', 0)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (203, 5, N'images/products/iPhone_15_Pro_Max_256GB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (207, 7, N'images/products/iPad_Pro_M2_11_inch_Wi-Fi-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (208, 7, N'images/products/iPad_Pro_M2_11_inch_Wi-Fi-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (209, 7, N'images/products/iPad_Pro_M2_11_inch_Wi-Fi-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (210, 8, N'images/products/CPU_Intel_Core_i5-13400F-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (211, 8, N'images/products/CPU_Intel_Core_i5-13400F-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (212, 8, N'images/products/CPU_Intel_Core_i5-13400F-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (213, 9, N'images/products/CPU_AMD_Ryzen_7_7800X3D-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (214, 9, N'images/products/CPU_AMD_Ryzen_7_7800X3D-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (215, 9, N'images/products/CPU_AMD_Ryzen_7_7800X3D-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (216, 10, N'images/products/RAM_Kingston_FURY_Beast_16GB_DDR4-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (217, 10, N'images/products/RAM_Kingston_FURY_Beast_16GB_DDR4-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (218, 10, N'images/products/RAM_Kingston_FURY_Beast_16GB_DDR4-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (219, 11, N'images/products/O_cung_SSD_Samsung_980_Pro_1TB_M.2_NVMe-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (220, 11, N'images/products/O_cung_SSD_Samsung_980_Pro_1TB_M.2_NVMe-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (221, 11, N'images/products/O_cung_SSD_Samsung_980_Pro_1TB_M.2_NVMe-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (225, 13, N'images/products/Ban_phim_co_Akko_3087_v2_Steam_Engine-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (226, 13, N'images/products/Ban_phim_co_Akko_3087_v2_Steam_Engine-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (227, 13, N'images/products/Ban_phim_co_Akko_3087_v2_Steam_Engine-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (228, 14, N'images/products/Laptop_MSI_Katana_15_B13VFK-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (229, 14, N'images/products/Laptop_MSI_Katana_15_B13VFK-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (230, 14, N'images/products/Laptop_MSI_Katana_15_B13VFK-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (231, 15, N'images/products/Laptop_Acer_Predator_Helios_Neo_16-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (232, 15, N'images/products/Laptop_Acer_Predator_Helios_Neo_16-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (233, 15, N'images/products/Laptop_Acer_Predator_Helios_Neo_16-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (234, 16, N'images/products/Laptop_HP_Pavilion_15_eg2082TU-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (235, 16, N'images/products/Laptop_HP_Pavilion_15_eg2082TU-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (236, 16, N'images/products/Laptop_HP_Pavilion_15_eg2082TU-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (237, 17, N'images/products/Laptop_Lenovo_Ideapad_Slim_3_15IAH8-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (238, 17, N'images/products/Laptop_Lenovo_Ideapad_Slim_3_15IAH8-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (239, 17, N'images/products/Laptop_Lenovo_Ideapad_Slim_3_15IAH8-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (240, 18, N'images/products/Samsung_Galaxy_S23_FE-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (241, 18, N'images/products/Samsung_Galaxy_S23_FE-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (242, 18, N'images/products/Samsung_Galaxy_S23_FE-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (243, 19, N'images/products/Xiaomi_Redmi_Note_13_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (244, 19, N'images/products/Xiaomi_Redmi_Note_13_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (245, 19, N'images/products/Xiaomi_Redmi_Note_13_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (246, 20, N'images/products/VGA_MSI_RTX_4060_Ti_Ventus_2X-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (247, 20, N'images/products/VGA_MSI_RTX_4060_Ti_Ventus_2X-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (248, 20, N'images/products/VGA_MSI_RTX_4060_Ti_Ventus_2X-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (249, 21, N'images/products/Ram_Corsair_Vengeance_LPX_16GB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (250, 21, N'images/products/Ram_Corsair_Vengeance_LPX_16GB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (251, 21, N'images/products/Ram_Corsair_Vengeance_LPX_16GB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (252, 22, N'images/products/O_cung_SSD_WD_Blue_SN580_1TB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (253, 22, N'images/products/O_cung_SSD_WD_Blue_SN580_1TB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (254, 22, N'images/products/O_cung_SSD_WD_Blue_SN580_1TB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (255, 23, N'images/products/Ban_phim_co_Razer_BlackWidow_V4_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (256, 23, N'images/products/Ban_phim_co_Razer_BlackWidow_V4_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (257, 23, N'images/products/Ban_phim_co_Razer_BlackWidow_V4_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (258, 24, N'images/products/Chuot_Logitech_G502_X_Plus_Wireless-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (259, 24, N'images/products/Chuot_Logitech_G502_X_Plus_Wireless-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (260, 24, N'images/products/Chuot_Logitech_G502_X_Plus_Wireless-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (261, 25, N'images/products/Man_hinh_LG_UltraGear_27GN800-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (262, 25, N'images/products/Man_hinh_LG_UltraGear_27GN800-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (263, 25, N'images/products/Man_hinh_LG_UltraGear_27GN800-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (264, 26, N'images/products/Man_hinh_ASUS_ProArt_PA278QV-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (265, 26, N'images/products/Man_hinh_ASUS_ProArt_PA278QV-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (266, 26, N'images/products/Man_hinh_ASUS_ProArt_PA278QV-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (267, 27, N'images/products/Tan_nhiet_nuoc_ID-Cooling_Frostflow_X_240-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (268, 27, N'images/products/Tan_nhiet_nuoc_ID-Cooling_Frostflow_X_240-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (269, 27, N'images/products/Tan_nhiet_nuoc_ID-Cooling_Frostflow_X_240-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (270, 28, N'images/products/Vo_case_Xigmatek_Infinity_Neon-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (272, 28, N'images/products/Vo_case_Xigmatek_Infinity_Neon-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (273, 29, N'images/products/Vo_case_Cooler_Master_MasterBox_MB511-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (274, 29, N'images/products/Vo_case_Cooler_Master_MasterBox_MB511-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (275, 29, N'images/products/Vo_case_Cooler_Master_MasterBox_MB511-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (276, 30, N'images/products/Chuot_gaming_Asus_ROG_Gladius_III-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (277, 30, N'images/products/Chuot_gaming_Asus_ROG_Gladius_III-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (278, 30, N'images/products/Chuot_gaming_Asus_ROG_Gladius_III-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (279, 31, N'images/products/Tai_nghe_Sony_WH-1000XM4-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (280, 31, N'images/products/Tai_nghe_Sony_WH-1000XM4-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (281, 31, N'images/products/Tai_nghe_Sony_WH-1000XM4-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (282, 32, N'images/products/Tai_nghe_Gaming_Corsair_HS55_Surround-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (283, 32, N'images/products/Tai_nghe_Gaming_Corsair_HS55_Surround-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (284, 32, N'images/products/Tai_nghe_Gaming_Corsair_HS55_Surround-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (285, 33, N'images/products/Mainboard_ASUS_TUF_GAMING_B760M-PLUS-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (286, 33, N'images/products/Mainboard_ASUS_TUF_GAMING_B760M-PLUS-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (287, 33, N'images/products/Mainboard_ASUS_TUF_GAMING_B760M-PLUS-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (288, 34, N'images/products/Mainboard_MSI_MAG_B760_MORTAR_WIFI-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (289, 34, N'images/products/Mainboard_MSI_MAG_B760_MORTAR_WIFI-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (290, 34, N'images/products/Mainboard_MSI_MAG_B760_MORTAR_WIFI-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (294, 36, N'images/products/VGA_Gigabyte_RTX_4070_SUPER_WINDFORCE-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (295, 36, N'images/products/VGA_Gigabyte_RTX_4070_SUPER_WINDFORCE-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (296, 36, N'images/products/VGA_Gigabyte_RTX_4070_SUPER_WINDFORCE-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (297, 37, N'images/products/VGA_ASUS_Dual_GeForce_RTX_4060-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (298, 37, N'images/products/VGA_ASUS_Dual_GeForce_RTX_4060-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (299, 37, N'images/products/VGA_ASUS_Dual_GeForce_RTX_4060-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (300, 38, N'images/products/VGA_MSI_Radeon_RX_7600_MECH_2X-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (301, 38, N'images/products/VGA_MSI_Radeon_RX_7600_MECH_2X-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (303, 39, N'images/products/Laptop_Acer_Nitro_5_AN515-58-5935-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (304, 39, N'images/products/Laptop_Acer_Nitro_5_AN515-58-5935-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (305, 39, N'images/products/Laptop_Acer_Nitro_5_AN515-58-5935-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (306, 40, N'images/products/Laptop_ASUS_TUF_Gaming_F16-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (307, 40, N'images/products/Laptop_ASUS_TUF_Gaming_F16-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (308, 40, N'images/products/Laptop_ASUS_TUF_Gaming_F16-3.png', 0)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (309, 41, N'images/products/Laptop_Dell_XPS_15_9530-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (310, 41, N'images/products/Laptop_Dell_XPS_15_9530-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (311, 41, N'images/products/Laptop_Dell_XPS_15_9530-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (312, 42, N'images/products/Laptop_Lenovo_Legion_Slim_5_16IRH8-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (313, 42, N'images/products/Laptop_Lenovo_Legion_Slim_5_16IRH8-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (314, 42, N'images/products/Laptop_Lenovo_Legion_Slim_5_16IRH8-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (315, 42, N'images/products/Laptop_Lenovo_Legion_Slim_5_16IRH8-4.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (316, 42, N'images/products/Laptop_Lenovo_Legion_Slim_5_16IRH8-5.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (317, 43, N'images/products/Laptop_Gigabyte_G5_KF-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (318, 43, N'images/products/Laptop_Gigabyte_G5_KF-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (319, 43, N'images/products/Laptop_Gigabyte_G5_KF-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (320, 44, N'images/products/MacBook_Pro_14_M3_2024-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (321, 44, N'images/products/MacBook_Pro_14_M3_2024-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (322, 44, N'images/products/MacBook_Pro_14_M3_2024-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (323, 45, N'images/products/Laptop_ASUS_Vivobook_14_X1404VA-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (324, 45, N'images/products/Laptop_ASUS_Vivobook_14_X1404VA-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (325, 45, N'images/products/Laptop_ASUS_Vivobook_14_X1404VA-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (329, 47, N'images/products/iPhone_15_128GB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (330, 47, N'images/products/iPhone_15_128GB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (331, 47, N'images/products/iPhone_15_128GB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (332, 48, N'images/products/Samsung_Galaxy_Z_Flip5_256GB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (333, 48, N'images/products/Samsung_Galaxy_Z_Flip5_256GB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (334, 48, N'images/products/Samsung_Galaxy_Z_Flip5_256GB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (335, 49, N'images/products/Oppo_Reno11_5G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (336, 49, N'images/products/Oppo_Reno11_5G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (337, 49, N'images/products/Oppo_Reno11_5G-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (338, 50, N'images/products/Xiaomi_14_Ultra-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (339, 50, N'images/products/Xiaomi_14_Ultra-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (340, 50, N'images/products/Xiaomi_14_Ultra-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (341, 51, N'images/products/iPad_Air_5_M1_Wi-Fi_64GB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (342, 51, N'images/products/iPad_Air_5_M1_Wi-Fi_64GB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (343, 51, N'images/products/iPad_Air_5_M1_Wi-Fi_64GB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (347, 53, N'images/products/CPU_Intel_Core_i7-14700K-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (348, 53, N'images/products/CPU_Intel_Core_i7-14700K-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (349, 53, N'images/products/CPU_Intel_Core_i7-14700K-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (350, 54, N'images/products/CPU_AMD_Ryzen_5_7600-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (353, 55, N'images/products/VGA_ASUS_ROG_Strix_RTX_4080_Super-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (354, 55, N'images/products/VGA_ASUS_ROG_Strix_RTX_4080_Super-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (355, 55, N'images/products/VGA_ASUS_ROG_Strix_RTX_4080_Super-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (356, 56, N'images/products/VGA_Colorful_iGame_RTX_4060_Ti_Ultra_W_OC-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (357, 56, N'images/products/VGA_Colorful_iGame_RTX_4060_Ti_Ultra_W_OC-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (358, 56, N'images/products/VGA_Colorful_iGame_RTX_4060_Ti_Ultra_W_OC-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (359, 57, N'images/products/Mainboard_ASRock_Z790_Pro_RS-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (360, 57, N'images/products/Mainboard_ASRock_Z790_Pro_RS-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (361, 57, N'images/products/Mainboard_ASRock_Z790_Pro_RS-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (362, 58, N'images/products/Nguon_Corsair_RM850e_850W_80_Plus_Gold-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (363, 58, N'images/products/Nguon_Corsair_RM850e_850W_80_Plus_Gold-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (364, 58, N'images/products/Nguon_Corsair_RM850e_850W_80_Plus_Gold-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (368, 60, N'images/products/Ram_Lexar_Ares_RGB_32GB_2x16GB_DDR5_6000MHz-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (369, 60, N'images/products/Ram_Lexar_Ares_RGB_32GB_2x16GB_DDR5_6000MHz-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (370, 60, N'images/products/Ram_Lexar_Ares_RGB_32GB_2x16GB_DDR5_6000MHz-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (371, 61, N'images/products/SSD_Kingston_KC3000_2TB_PCIe_4.0_NVMe-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (372, 61, N'images/products/SSD_Kingston_KC3000_2TB_PCIe_4.0_NVMe-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (377, 63, N'images/products/Ban_phim_co_AKKO_3098B_Multi-mode_Dracula_Castle-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (378, 63, N'images/products/Ban_phim_co_AKKO_3098B_Multi-mode_Dracula_Castle-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (379, 63, N'images/products/Ban_phim_co_AKKO_3098B_Multi-mode_Dracula_Castle-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (380, 64, N'images/products/Ban_phim_co_DareU_EK75_White_Black-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (381, 64, N'images/products/Ban_phim_co_DareU_EK75_White_Black-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (382, 64, N'images/products/Ban_phim_co_DareU_EK75_White_Black-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (383, 65, N'images/products/Chuot_Logitech_G_Pro_X_Superlight_2-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (384, 65, N'images/products/Chuot_Logitech_G_Pro_X_Superlight_2-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (385, 65, N'images/products/Chuot_Logitech_G_Pro_X_Superlight_2-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (386, 66, N'images/products/Chuot_Razer_DeathAdder_V3_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (387, 66, N'images/products/Chuot_Razer_DeathAdder_V3_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (388, 66, N'images/products/Chuot_Razer_DeathAdder_V3_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (389, 67, N'images/products/Tai_nghe_Marshall_Major_IV-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (390, 67, N'images/products/Tai_nghe_Marshall_Major_IV-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (392, 68, N'images/products/Loa_Bluetooth_Marshall_Emberton_II-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (393, 68, N'images/products/Loa_Bluetooth_Marshall_Emberton_II-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (394, 68, N'images/products/Loa_Bluetooth_Marshall_Emberton_II-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (395, 69, N'images/products/Man_hinh_Dell_UltraSharp_U2723QE-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (396, 69, N'images/products/Man_hinh_Dell_UltraSharp_U2723QE-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (398, 70, N'images/products/Man_hinh_AOC_24G2SP-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (399, 70, N'images/products/Man_hinh_AOC_24G2SP-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (400, 70, N'images/products/Man_hinh_AOC_24G2SP-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (401, 71, N'images/products/Man_hinh_ViewSonic_VP2756-2K-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (402, 71, N'images/products/Man_hinh_ViewSonic_VP2756-2K-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (403, 71, N'images/products/Man_hinh_ViewSonic_VP2756-2K-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (404, 72, N'images/products/Laptop_ASUS_Zenbook_14_OLED_UX3405-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (405, 72, N'images/products/Laptop_ASUS_Zenbook_14_OLED_UX3405-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (406, 72, N'images/products/Laptop_ASUS_Zenbook_14_OLED_UX3405-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (407, 73, N'images/products/Laptop_HP_Victus_16_2024-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (408, 73, N'images/products/Laptop_HP_Victus_16_2024-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (409, 73, N'images/products/Laptop_HP_Victus_16_2024-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (410, 74, N'images/products/Laptop_MSI_Modern_15_B13M-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (411, 74, N'images/products/Laptop_MSI_Modern_15_B13M-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (412, 74, N'images/products/Laptop_MSI_Modern_15_B13M-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (413, 75, N'images/products/Laptop_Acer_Swift_Go_14-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (414, 75, N'images/products/Laptop_Acer_Swift_Go_14-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (415, 75, N'images/products/Laptop_Acer_Swift_Go_14-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (416, 76, N'images/products/Laptop_Lenovo_Yoga_Slim_7i_Gen_9-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (417, 76, N'images/products/Laptop_Lenovo_Yoga_Slim_7i_Gen_9-2.png', 0)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (418, 76, N'images/products/Laptop_Lenovo_Yoga_Slim_7i_Gen_9-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (422, 78, N'images/products/iPhone_14_128GB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (423, 78, N'images/products/iPhone_14_128GB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (424, 78, N'images/products/iPhone_14_128GB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (425, 79, N'images/products/Samsung_Galaxy_A55_5G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (426, 79, N'images/products/Samsung_Galaxy_A55_5G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (427, 79, N'images/products/Samsung_Galaxy_A55_5G-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (428, 80, N'images/products/Xiaomi_Redmi_Note_13-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (429, 80, N'images/products/Xiaomi_Redmi_Note_13-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (430, 80, N'images/products/Xiaomi_Redmi_Note_13-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (431, 81, N'images/products/Oppo_Reno12_Pro_5G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (432, 81, N'images/products/Oppo_Reno12_Pro_5G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (433, 81, N'images/products/Oppo_Reno12_Pro_5G-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (434, 82, N'images/products/iPad_Pro_M4_11_inch_2024-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (435, 82, N'images/products/iPad_Pro_M4_11_inch_2024-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (436, 82, N'images/products/iPad_Pro_M4_11_inch_2024-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (437, 83, N'images/products/May_tinh_bang_Xiaomi_Pad_6-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (438, 83, N'images/products/May_tinh_bang_Xiaomi_Pad_6-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (439, 83, N'images/products/May_tinh_bang_Xiaomi_Pad_6-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (443, 85, N'images/products/CPU_AMD_Ryzen_9_7900X-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (444, 85, N'images/products/CPU_AMD_Ryzen_9_7900X-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (445, 85, N'images/products/CPU_AMD_Ryzen_9_7900X-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (446, 86, N'images/products/VGA_Gigabyte_RTX_4070_Ti_Gaming_OC-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (447, 86, N'images/products/VGA_Gigabyte_RTX_4070_Ti_Gaming_OC-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (448, 86, N'images/products/VGA_Gigabyte_RTX_4070_Ti_Gaming_OC-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (449, 87, N'images/products/VGA_MSI_RTX_3050_Ventus_2X_XS-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (450, 87, N'images/products/VGA_MSI_RTX_3050_Ventus_2X_XS-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (451, 87, N'images/products/VGA_MSI_RTX_3050_Ventus_2X_XS-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (452, 88, N'images/products/Mainboard_ASUS_ROG_MAXIMUS_Z790_HERO-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (453, 88, N'images/products/Mainboard_ASUS_ROG_MAXIMUS_Z790_HERO-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (454, 88, N'images/products/Mainboard_ASUS_ROG_MAXIMUS_Z790_HERO-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (455, 89, N'images/products/Mainboard_MSI_PRO_B760M-A_WIFI-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (456, 89, N'images/products/Mainboard_MSI_PRO_B760M-A_WIFI-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (457, 89, N'images/products/Mainboard_MSI_PRO_B760M-A_WIFI-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (458, 90, N'images/products/Ram_G.Skill_Trident_Z5_RGB_32GB_2x16GB_6000MHz-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (459, 90, N'images/products/Ram_G.Skill_Trident_Z5_RGB_32GB_2x16GB_6000MHz-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (460, 90, N'images/products/Ram_G.Skill_Trident_Z5_RGB_32GB_2x16GB_6000MHz-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (464, 92, N'images/products/SSD_Crucial_P3_Plus_1TB_Gen4-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (465, 92, N'images/products/SSD_Crucial_P3_Plus_1TB_Gen4-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (466, 92, N'images/products/SSD_Crucial_P3_Plus_1TB_Gen4-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (467, 93, N'images/products/Nguon_MSI_MAG_A750GL_750W_80_Plus_Gold-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (468, 93, N'images/products/Nguon_MSI_MAG_A750GL_750W_80_Plus_Gold-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (469, 93, N'images/products/Nguon_MSI_MAG_A750GL_750W_80_Plus_Gold-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (470, 94, N'images/products/Nguon_Gigabyte_P650B_650W_80_Plus_Bronze-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (471, 94, N'images/products/Nguon_Gigabyte_P650B_650W_80_Plus_Bronze-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (472, 94, N'images/products/Nguon_Gigabyte_P650B_650W_80_Plus_Bronze-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (473, 95, N'images/products/Tan_nhiet_nuoc_ASUS_ROG_RYUJIN_III_360_ARGB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (474, 95, N'images/products/Tan_nhiet_nuoc_ASUS_ROG_RYUJIN_III_360_ARGB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (475, 95, N'images/products/Tan_nhiet_nuoc_ASUS_ROG_RYUJIN_III_360_ARGB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (476, 96, N'images/products/Tan_nhiet_khi_Cooler_Master_Hyper_212_Halo_White-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (477, 96, N'images/products/Tan_nhiet_khi_Cooler_Master_Hyper_212_Halo_White-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (478, 96, N'images/products/Tan_nhiet_khi_Cooler_Master_Hyper_212_Halo_White-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (479, 97, N'images/products/Vo_Case_Mik_LV12_Mini_Elite-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (480, 97, N'images/products/Vo_Case_Mik_LV12_Mini_Elite-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (481, 97, N'images/products/Vo_Case_Mik_LV12_Mini_Elite-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (482, 98, N'images/products/Ban_phim_Razer_Huntsman_V3_Pro_TKL-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (483, 98, N'images/products/Ban_phim_Razer_Huntsman_V3_Pro_TKL-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (484, 98, N'images/products/Ban_phim_Razer_Huntsman_V3_Pro_TKL-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (485, 99, N'images/products/Ban_phim_Corsair_K70_RGB_TKL_Champion_Series-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (486, 99, N'images/products/Ban_phim_Corsair_K70_RGB_TKL_Champion_Series-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (487, 99, N'images/products/Ban_phim_Corsair_K70_RGB_TKL_Champion_Series-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (488, 100, N'images/products/Chuot_Logitech_G304_Lightspeed_Wireless-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (489, 100, N'images/products/Chuot_Logitech_G304_Lightspeed_Wireless-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (490, 100, N'images/products/Chuot_Logitech_G304_Lightspeed_Wireless-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (491, 101, N'images/products/Chuot_ASUS_ROG_Harpe_Ace_Aim_Lab_Edition-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (492, 101, N'images/products/Chuot_ASUS_ROG_Harpe_Ace_Aim_Lab_Edition-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (493, 101, N'images/products/Chuot_ASUS_ROG_Harpe_Ace_Aim_Lab_Edition-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (503, 105, N'images/products/Man_hinh_ASUS_VY249HE_Eye_Care-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (504, 105, N'images/products/Man_hinh_ASUS_VY249HE_Eye_Care-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (505, 105, N'images/products/Man_hinh_ASUS_VY249HE_Eye_Care-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (507, 106, N'images/products/Man_hinh_Philips_272E1GAEZ-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (508, 106, N'images/products/Man_hinh_Philips_272E1GAEZ-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (509, 107, N'images/products/MacBook_Pro_16_inch_M3_Max-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (510, 107, N'images/products/MacBook_Pro_16_inch_M3_Max-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (511, 107, N'images/products/MacBook_Pro_16_inch_M3_Max-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (512, 108, N'images/products/MacBook_Air_15_inch_M3_2024-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (513, 108, N'images/products/MacBook_Air_15_inch_M3_2024-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (514, 108, N'images/products/MacBook_Air_15_inch_M3_2024-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (515, 109, N'images/products/MacBook_Pro_14_inch_M2_Pro_Refurbished-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (516, 109, N'images/products/MacBook_Pro_14_inch_M2_Pro_Refurbished-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (518, 110, N'images/products/MacBook_Air_M1_8GB_256GB_Gold_Standard-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (519, 110, N'images/products/MacBook_Air_M1_8GB_256GB_Gold_Standard-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (520, 110, N'images/products/MacBook_Air_M1_8GB_256GB_Gold_Standard-3.png', 0)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (524, 112, N'images/products/VGA_ASUS_ProArt_RTX_4070_Ti_SUPER-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (525, 112, N'images/products/VGA_ASUS_ProArt_RTX_4070_Ti_SUPER-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (526, 112, N'images/products/VGA_ASUS_ProArt_RTX_4070_Ti_SUPER-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (530, 114, N'images/products/Mainboard_GIGABYTE_Z790_AERO_G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (531, 114, N'images/products/Mainboard_GIGABYTE_Z790_AERO_G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (532, 114, N'images/products/Mainboard_GIGABYTE_Z790_AERO_G-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (533, 115, N'images/products/Nguon_ASUS_ROG_Thor_1000W_Platinum_II-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (534, 115, N'images/products/Nguon_ASUS_ROG_Thor_1000W_Platinum_II-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (536, 116, N'images/products/Chuot_Apple_Magic_Mouse_2_Black-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (537, 116, N'images/products/Chuot_Apple_Magic_Mouse_2_Black-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (539, 117, N'images/products/Ban_di_chuot_Apple_Magic_Trackpad_2-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (540, 117, N'images/products/Ban_di_chuot_Apple_Magic_Trackpad_2-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (541, 117, N'images/products/Ban_di_chuot_Apple_Magic_Trackpad_2-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (542, 118, N'images/products/Loa_Bose_QuietComfort_Ultra-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (543, 118, N'images/products/Loa_Bose_QuietComfort_Ultra-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (545, 119, N'images/products/iPhone_15_Pro_128GB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (546, 119, N'images/products/iPhone_15_Pro_128GB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (547, 119, N'images/products/iPhone_15_Pro_128GB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (548, 120, N'images/products/Samsung_Galaxy_S24_Plus-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (549, 120, N'images/products/Samsung_Galaxy_S24_Plus-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (550, 120, N'images/products/Samsung_Galaxy_S24_Plus-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (551, 121, N'images/products/Honor_Magic6_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (552, 121, N'images/products/Honor_Magic6_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (553, 121, N'images/products/Honor_Magic6_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (557, 123, N'images/products/Lenovo_Tab_P12_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (558, 123, N'images/products/Lenovo_Tab_P12_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (559, 123, N'images/products/Lenovo_Tab_P12_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (563, 125, N'images/products/Vo_Case_ASUS_ROG_Hyperion_GR701-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (564, 125, N'images/products/Vo_Case_ASUS_ROG_Hyperion_GR701-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (565, 125, N'images/products/Vo_Case_ASUS_ROG_Hyperion_GR701-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (566, 126, N'images/products/O_cung_SSD_di_dong_SanDisk_Extreme_Pro_Portable_1TB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (567, 126, N'images/products/O_cung_SSD_di_dong_SanDisk_Extreme_Pro_Portable_1TB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (568, 126, N'images/products/O_cung_SSD_di_dong_SanDisk_Extreme_Pro_Portable_1TB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (569, 127, N'images/products/O_cung_HDD_WD_Red_Plus_4TB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (570, 127, N'images/products/O_cung_HDD_WD_Red_Plus_4TB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (572, 128, N'images/products/Laptop_MSI_Pulse_15_B13VGK-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (573, 128, N'images/products/Laptop_MSI_Pulse_15_B13VGK-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (574, 128, N'images/products/Laptop_MSI_Pulse_15_B13VGK-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (575, 129, N'images/products/Laptop_GIGABYTE_AORUS_15_BKF-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (576, 129, N'images/products/Laptop_GIGABYTE_AORUS_15_BKF-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (577, 129, N'images/products/Laptop_GIGABYTE_AORUS_15_BKF-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (578, 130, N'images/products/Laptop_GIGABYTE_G6_KF_2024-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (579, 130, N'images/products/Laptop_GIGABYTE_G6_KF_2024-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (580, 130, N'images/products/Laptop_GIGABYTE_G6_KF_2024-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (581, 131, N'images/products/Laptop_Dell_G15_5530-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (582, 131, N'images/products/Laptop_Dell_G15_5530-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (583, 131, N'images/products/Laptop_Dell_G15_5530-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (584, 132, N'images/products/Laptop_Dell_Alienware_m16_R2-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (585, 132, N'images/products/Laptop_Dell_Alienware_m16_R2-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (586, 132, N'images/products/Laptop_Dell_Alienware_m16_R2-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (587, 133, N'images/products/Vivo_V30_5G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (588, 133, N'images/products/Vivo_V30_5G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (589, 133, N'images/products/Vivo_V30_5G-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (590, 134, N'images/products/Vivo_Y100-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (591, 134, N'images/products/Vivo_Y100-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (592, 134, N'images/products/Vivo_Y100-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (593, 135, N'images/products/Vivo_X100_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (594, 135, N'images/products/Vivo_X100_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (595, 135, N'images/products/Vivo_X100_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (596, 136, N'images/products/Honor_X9b_5G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (597, 136, N'images/products/Honor_X9b_5G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (598, 136, N'images/products/Honor_X9b_5G-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (599, 137, N'images/products/Honor_90_5G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (600, 137, N'images/products/Honor_90_5G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (602, 138, N'images/products/May_tinh_de_ban_Dell_OptiPlex_7010_Tower-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (603, 138, N'images/products/May_tinh_de_ban_Dell_OptiPlex_7010_Tower-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (604, 138, N'images/products/May_tinh_de_ban_Dell_OptiPlex_7010_Tower-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (605, 139, N'images/products/May_tinh_bo_Dell_Inspiron_3020-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (606, 139, N'images/products/May_tinh_bo_Dell_Inspiron_3020-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (607, 139, N'images/products/May_tinh_bo_Dell_Inspiron_3020-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (620, 144, N'images/products/CPU_AMD_Ryzen_5_8600G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (621, 144, N'images/products/CPU_AMD_Ryzen_5_8600G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (622, 144, N'images/products/CPU_AMD_Ryzen_5_8600G-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (623, 145, N'images/products/VGA_Asrock_Radeon_RX_7900_XTX_Phantom_Gaming-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (624, 145, N'images/products/VGA_Asrock_Radeon_RX_7900_XTX_Phantom_Gaming-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (625, 145, N'images/products/VGA_Asrock_Radeon_RX_7900_XTX_Phantom_Gaming-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (626, 146, N'images/products/VGA_Inno3D_RTX_4060_Twin_X2_OC_White-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (627, 146, N'images/products/VGA_Inno3D_RTX_4060_Twin_X2_OC_White-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (628, 146, N'images/products/VGA_Inno3D_RTX_4060_Twin_X2_OC_White-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (629, 147, N'images/products/VGA_PNY_RTX_4070_Super_Verto_Overclocked-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (630, 147, N'images/products/VGA_PNY_RTX_4070_Super_Verto_Overclocked-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (631, 147, N'images/products/VGA_PNY_RTX_4070_Super_Verto_Overclocked-3.png', 0)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (634, 148, N'images/products/Mainboard_AORUS_Z790_ELITE_X_WIFI7-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (635, 149, N'images/products/Mainboard_GIGABYTE_H610M_H_V2-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (636, 149, N'images/products/Mainboard_GIGABYTE_H610M_H_V2-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (638, 150, N'images/products/Nguon_Cooler_Master_MWE_750_Bronze_V2-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (639, 150, N'images/products/Nguon_Cooler_Master_MWE_750_Bronze_V2-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (640, 150, N'images/products/Nguon_Cooler_Master_MWE_750_Bronze_V2-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (641, 151, N'images/products/Ban_phim_co_ATK68_Magnetic_Switch-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (642, 151, N'images/products/Ban_phim_co_ATK68_Magnetic_Switch-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (643, 151, N'images/products/Ban_phim_co_ATK68_Magnetic_Switch-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (644, 152, N'images/products/Ban_phim_co_ATK75_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (645, 152, N'images/products/Ban_phim_co_ATK75_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (646, 152, N'images/products/Ban_phim_co_ATK75_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (647, 153, N'images/products/Ban_phim_Fuhlen_Eraser-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (648, 153, N'images/products/Ban_phim_Fuhlen_Eraser-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (649, 153, N'images/products/Ban_phim_Fuhlen_Eraser-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (653, 155, N'images/products/Chuot_Rapoo_V20S_RGB-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (654, 155, N'images/products/Chuot_Rapoo_V20S_RGB-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (655, 155, N'images/products/Chuot_Rapoo_V20S_RGB-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (656, 156, N'images/products/Tai_nghe_Xiaomi_Buds_5-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (657, 156, N'images/products/Tai_nghe_Xiaomi_Buds_5-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (658, 156, N'images/products/Tai_nghe_Xiaomi_Buds_5-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (659, 157, N'images/products/Loa_Tronsmart_Bang_SE-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (660, 157, N'images/products/Loa_Tronsmart_Bang_SE-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (661, 157, N'images/products/Loa_Tronsmart_Bang_SE-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (662, 158, N'images/products/Loa_Bluetooth_Anker_Soundcore_Motion_Boom-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (663, 158, N'images/products/Loa_Bluetooth_Anker_Soundcore_Motion_Boom-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (665, 159, N'images/products/Man_hinh_Philips_242E1GAJ-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (666, 159, N'images/products/Man_hinh_Philips_242E1GAJ-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (668, 160, N'images/products/Man_hinh_Xiaomi_Mi_Curved_Gaming_Monitor_34-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (669, 160, N'images/products/Man_hinh_Xiaomi_Mi_Curved_Gaming_Monitor_34-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (670, 160, N'images/products/Man_hinh_Xiaomi_Mi_Curved_Gaming_Monitor_34-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (671, 161, N'images/products/Man_hinh_HP_M27fw_White-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (672, 161, N'images/products/Man_hinh_HP_M27fw_White-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (673, 161, N'images/products/Man_hinh_HP_M27fw_White-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (674, 162, N'images/products/Man_hinh_MSI_Modern_MD271P-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (675, 162, N'images/products/Man_hinh_MSI_Modern_MD271P-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (676, 162, N'images/products/Man_hinh_MSI_Modern_MD271P-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (677, 163, N'images/products/Vo_Case_Magic_Aqua_M-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (678, 163, N'images/products/Vo_Case_Magic_Aqua_M-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (679, 163, N'images/products/Vo_Case_Magic_Aqua_M-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (683, 165, N'images/products/Vo_Case_Adata_XPG_Invader-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (684, 165, N'images/products/Vo_Case_Adata_XPG_Invader-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (686, 166, N'images/products/Vo_Case_Adata_XPG_Cruiser-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (687, 166, N'images/products/Vo_Case_Adata_XPG_Cruiser-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (688, 166, N'images/products/Vo_Case_Adata_XPG_Cruiser-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (695, 169, N'images/products/Tan_nhiet_khi_Magic_One_M4-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (696, 169, N'images/products/Tan_nhiet_khi_Magic_One_M4-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (697, 169, N'images/products/Tan_nhiet_khi_Magic_One_M4-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (698, 170, N'images/products/Laptop_Acer_Swift_Edge_16_OLED-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (699, 170, N'images/products/Laptop_Acer_Swift_Edge_16_OLED-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (700, 170, N'images/products/Laptop_Acer_Swift_Edge_16_OLED-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (701, 171, N'images/products/Laptop_Dell_Latitude_5440-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (702, 171, N'images/products/Laptop_Dell_Latitude_5440-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (703, 171, N'images/products/Laptop_Dell_Latitude_5440-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (704, 172, N'images/products/Laptop_Lenovo_IdeaPad_Slim_5_14IAH8-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (705, 172, N'images/products/Laptop_Lenovo_IdeaPad_Slim_5_14IAH8-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (706, 172, N'images/products/Laptop_Lenovo_IdeaPad_Slim_5_14IAH8-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (711, 174, N'images/products/May_tinh_bo_Dell_Vostro_3020_SFF-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (712, 174, N'images/products/May_tinh_bo_Dell_Vostro_3020_SFF-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (716, 176, N'images/products/VGA_Inno3D_RTX_3050_Twin_X2-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (717, 176, N'images/products/VGA_Inno3D_RTX_3050_Twin_X2-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (718, 176, N'images/products/VGA_Inno3D_RTX_3050_Twin_X2-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (719, 177, N'images/products/VGA_PNY_GeForce_GTX_1650_Single_Fan-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (720, 177, N'images/products/VGA_PNY_GeForce_GTX_1650_Single_Fan-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (721, 177, N'images/products/VGA_PNY_GeForce_GTX_1650_Single_Fan-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (722, 180, N'images/products/Ban_phim_Fuhlen_L411-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (723, 180, N'images/products/Ban_phim_Fuhlen_L411-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (724, 180, N'images/products/Ban_phim_Fuhlen_L411-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (725, 181, N'images/products/Ban_phim_khong_day_Rapoo_E9050G-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (726, 181, N'images/products/Ban_phim_khong_day_Rapoo_E9050G-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (728, 182, N'images/products/Ban_phim_co_Rapoo_V500_Pro_Yellow_Blue-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (729, 182, N'images/products/Ban_phim_co_Rapoo_V500_Pro_Yellow_Blue-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (730, 182, N'images/products/Ban_phim_co_Rapoo_V500_Pro_Yellow_Blue-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (731, 183, N'images/products/Chuot_Fuhlen_G90_Pro-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (732, 183, N'images/products/Chuot_Fuhlen_G90_Pro-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (733, 183, N'images/products/Chuot_Fuhlen_G90_Pro-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (734, 184, N'images/products/Chuot_Rapoo_M20_Plus_Wireless-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (735, 184, N'images/products/Chuot_Rapoo_M20_Plus_Wireless-2.png', 0)
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (736, 184, N'images/products/Chuot_Rapoo_M20_Plus_Wireless-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (737, 185, N'images/products/Tai_nghe_Bluetooth_Baseus_Bowie_EZ10-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (738, 185, N'images/products/Tai_nghe_Bluetooth_Baseus_Bowie_EZ10-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (739, 185, N'images/products/Tai_nghe_Bluetooth_Baseus_Bowie_EZ10-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (740, 186, N'images/products/Tai_nghe_Gaming_Havit_H2002D-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (741, 186, N'images/products/Tai_nghe_Gaming_Havit_H2002D-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (742, 186, N'images/products/Tai_nghe_Gaming_Havit_H2002D-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (743, 187, N'images/products/Tai_nghe_Havit_TW967-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (744, 187, N'images/products/Tai_nghe_Havit_TW967-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (745, 187, N'images/products/Tai_nghe_Havit_TW967-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (746, 188, N'images/products/Loa_Bluetooth_Tronsmart_Trip-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (747, 188, N'images/products/Loa_Bluetooth_Tronsmart_Trip-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (748, 188, N'images/products/Loa_Bluetooth_Tronsmart_Trip-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (755, 12, N'images/products/PC_Gaming_Technomous_G01-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (756, 12, N'images/products/PC_Gaming_Technomous_G01-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (757, 12, N'images/products/PC_Gaming_Technomous_G01-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (758, 46, N'images/products/PC_Van_Phong_HP_ProTower_280_G9-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (759, 46, N'images/products/PC_Van_Phong_HP_ProTower_280_G9-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (760, 46, N'images/products/PC_Van_Phong_HP_ProTower_280_G9-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (761, 59, N'images/products/Tan_nhiet_khi_DeepCool_AK620_Digital-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (762, 59, N'images/products/Tan_nhiet_khi_DeepCool_AK620_Digital-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (763, 59, N'images/products/Tan_nhiet_khi_DeepCool_AK620_Digital-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (764, 77, N'images/products/PC_Gaming_Technomous_G02-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (765, 77, N'images/products/PC_Gaming_Technomous_G02-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (766, 77, N'images/products/PC_Gaming_Technomous_G02-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (767, 140, N'images/products/PC_Lenovo_IdeaCentre_3_07IRB8-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (768, 140, N'images/products/PC_Lenovo_IdeaCentre_3_07IRB8-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (769, 140, N'images/products/PC_Lenovo_IdeaCentre_3_07IRB8-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (770, 141, N'images/products/PC_Technomous_Office_Mini_T1-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (771, 141, N'images/products/PC_Technomous_Office_Mini_T1-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (773, 142, N'images/products/PC_Technomous_Office_Pro_T2-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (776, 175, N'images/products/PC_Lenovo_ThinkCentre_M70q_Gen_4-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (777, 175, N'images/products/PC_Lenovo_ThinkCentre_M70q_Gen_4-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (778, 175, N'images/products/PC_Lenovo_ThinkCentre_M70q_Gen_4-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (779, 52, N'images/products/Samsung_Galaxy_Tab_S9_FE-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (780, 52, N'images/products/Samsung_Galaxy_Tab_S9_FE-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (781, 52, N'images/products/Samsung_Galaxy_Tab_S9_FE-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (785, 6, N'images/products/Samsung_Galaxy_S24_Ultra-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (786, 6, N'images/products/Samsung_Galaxy_S24_Ultra-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (787, 6, N'images/products/Samsung_Galaxy_S24_Ultra-3.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (803, 3, N'images/products/MacBook_Air_M2_13_inch-1.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (804, 3, N'images/products/MacBook_Air_M2_13_inch-2.png', 0)
INSERT [dbo].[ProductImages] ([image_id], [product_id], [image_url], [is_main]) VALUES (805, 3, N'images/products/MacBook_Air_M2_13_inch-3.png', 0)
SET IDENTITY_INSERT [dbo].[ProductImages] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Products] ON

INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (1, N'Laptop ASUS ROG Strix G16 2024', 35990000, 0, 0, N'images/products/Laptop_ASUS_ROG_Strix_G16_2024.png', N'Core i7-13650HX, RTX 4060, 16GB RAM, 512GB SSD ', 1, 2, 1, CAST(N'2026-07-04T21:18:47.620' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (2, N'Laptop Gaming HP Victus 15', 18490000, 0, 15, N'images/products/Laptop_Gaming_HP_Victus_15.png', N'Ryzen 5 7535HS, RTX 2050, 8GB RAM, 512GB SSD', 1, 5, 1, CAST(N'2026-07-04T21:18:47.623' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (3, N'MacBook Air M2 13 inch', 24990000, 20, 0, N'images/products/MacBook_Air_M2_13_inch.png', N'Chip M2 8-core CPU, 8-core GPU, 8GB RAM, 256GB SSD', 1, 1, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (4, N'Laptop Dell Vostro 3520', 12790000, 0, 12, N'images/products/Laptop_Dell_Vostro_3520.png', N'Core i5-1235U, 8GB RAM, 512GB SSD, 15.6 inch FHD', 1, 4, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (5, N'iPhone 15 Pro Max 256GB', 30490000, 0, 50, N'images/products/iPhone_15_Pro_Max_256GB.png', N'Chip A17 Pro, Camera 48MP, Khung Titan', 2, 11, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (6, N'Samsung Galaxy S24 Ultra', 26990000, 0, 0, N'images/products/Samsung_Galaxy_S24_Ultra.png', N'Snapdragon 8 Gen 3, Bút S-Pen, Zoom 100x', 2, 12, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (7, N'iPad Pro M2 11 inch Wi-Fi', 20590000, 0, 15, N'images/products/iPad_Pro_M2_11_inch_Wi-Fi.png', N'Màn hình Liquid Retina, Chip M2 siêu mạnh', 2, 11, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (8, N'CPU Intel Core i5-13400F', 5250000, 5, 25, N'images/products/CPU_Intel_Core_i5-13400F.png', N'10 Nhân 16 Luồng, Turbo up to 4.6GHz', 5, 48, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (9, N'CPU AMD Ryzen 7 7800X3D', 10500000, 0, 10, N'images/products/CPU_AMD_Ryzen_7_7800X3D.png', N'Chip chuyên Gaming với công nghệ 3D V-Cache', 5, 49, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (10, N'RAM Kingston FURY Beast 16GB DDR4', 1150000, 0, 100, N'images/products/RAM_Kingston_FURY_Beast_16GB_DDR4.png', N'Bus 3200MHz, Tản nhiệt nhôm đen cực chất', 5, 53, 1, CAST(N'2026-07-04T21:18:47.627' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (11, N'Ổ cứng SSD Samsung 980 Pro 1TB M.2 NVMe', 2450000, 0, 40, N'images/products/O_cung_SSD_Samsung_980_Pro_1TB_M.2_NVMe.png', N'Tốc độ đọc 7000MB/s, chuẩn PCIe Gen 4x4', 5, 54, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (12, N'PC Gaming Technomous G01', 15990000, 0, 5, N'images/products/PC_Gaming_Technomous_G01.png', N'Core i5 12400F | RTX 3060 | 16GB RAM | 512GB SSD', 3, 22, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (13, N'Bàn phím cơ Akko 3087 v2 Steam Engine', 1350000, 0, 20, N'images/products/Ban_phim_co_Akko_3087_v2_Steam_Engine.png', N'Akko Switch v2, Keycap PBT chất lượng cao', 4, 34, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (14, N'Laptop MSI Katana 15 B13VFK', 28500000, 0, 8, N'images/products/Laptop_MSI_Katana_15_B13VFK.png', N'Core i7-13620H, RTX 4060, 16GB RAM, 512GB SSD', 1, 7, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (15, N'Laptop Acer Predator Helios Neo 16', 32990000, 0, 5, N'images/products/Laptop_Acer_Predator_Helios_Neo_16.png', N'Core i5-13500HX, RTX 4050, 16GB RAM, 512GB SSD', 1, 6, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (16, N'Laptop HP Pavilion 15 eg2082TU', 15490000, 0, 15, N'images/products/Laptop_HP_Pavilion_15_eg2082TU.png', N'Core i5-1240P, 8GB RAM, 512GB SSD', 1, 5, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (17, N'Laptop Lenovo Ideapad Slim 3 15IAH8', 13990000, 0, 20, N'images/products/Laptop_Lenovo_Ideapad_Slim_3_15IAH8.png', N'Core i5-12450H, 16GB RAM, 512GB SSD', 1, 3, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (18, N'Samsung Galaxy S23 FE', 13490000, 0, 25, N'images/products/Samsung_Galaxy_S23_FE.png', N'Exynos 2200, 8GB RAM, 128GB Storage', 2, 12, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (19, N'Xiaomi Redmi Note 13 Pro', 7990000, 0, 40, N'images/products/Xiaomi_Redmi_Note_13_Pro.png', N'Snapdragon 7s Gen 2, Camera 200MP', 2, 13, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (20, N'VGA MSI RTX 4060 Ti Ventus 2X', 11250000, 0, 12, N'images/products/VGA_MSI_RTX_4060_Ti_Ventus_2X.png', N'8GB GDDR6, Dual Fan, Kiến trúc Ada Lovelace', 5, 51, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (21, N'Ram Corsair Vengeance LPX 16GB', 1250000, 0, 50, N'images/products/Ram_Corsair_Vengeance_LPX_16GB.png', N'1x16GB DDR4 3200MHz, Tản nhiệt nhôm', 5, 55, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (22, N'Ổ cứng SSD WD Blue SN580 1TB', 1850000, 0, 30, N'images/products/O_cung_SSD_WD_Blue_SN580_1TB.png', N'NVMe Gen4x4, Tốc độ đọc 4150MB/s', 5, 56, 1, CAST(N'2026-07-04T21:18:47.630' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (23, N'Bàn phím cơ Razer BlackWidow V4 Pro', 5490000, 0, 10, N'images/products/Ban_phim_co_Razer_BlackWidow_V4_Pro.png', N'Razer Green Switch, RGB Chroma, Macro keys', 4, 30, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (24, N'Chuột Logitech G502 X Plus Wireless', 3590000, 0, 15, N'images/products/Chuot_Logitech_G502_X_Plus_Wireless.png', N'Lightspeed Wireless, Cảm biến HERO 25K', 4, 29, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (25, N'Màn hình LG UltraGear 27GN800', 6890000, 0, 12, N'images/products/Man_hinh_LG_UltraGear_27GN800.png', N'27 inch, IPS, 144Hz, 1ms, G-Sync', 5, 80, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (26, N'Màn hình ASUS ProArt PA278QV', 9200000, 0, 8, N'images/products/Man_hinh_ASUS_ProArt_PA278QV.png', N'27 inch, 2K, Độ phủ màu 100% sRGB, chuyên đồ họa', 5, 50, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (27, N'Tản nhiệt nước ID-Cooling Frostflow X 240', 1450000, 0, 25, N'images/products/Tan_nhiet_nuoc_ID-Cooling_Frostflow_X_240.png', N'240mm, LED ARGB, Hỗ trợ Intel & AMD', 5, 62, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (28, N'Vỏ case Xigmatek Infinity Neon', 950000, 0, 30, N'images/products/Vo_case_Xigmatek_Infinity_Neon.png', N'Mid Tower, Kính cường lực, Kèm 3 Fan LED', 5, 63, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (29, N'Vỏ case Cooler Master MasterBox MB511', 1850000, 0, 15, N'images/products/Vo_case_Cooler_Master_MasterBox_MB511.png', N'Thiết kế mặt lưới thông gió tối ưu', 5, 64, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (30, N'Chuột gaming Asus ROG Gladius III', 1690000, 0, 20, N'images/products/Chuot_gaming_Asus_ROG_Gladius_III.png', N'Kết nối 3 chế độ, 26000 DPI', 4, 45, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (31, N'Tai nghe Sony WH-1000XM4', 5990000, 0, 10, N'images/products/Tai_nghe_Sony_WH-1000XM4.png', N'Chống ồn chủ động, Pin 30 giờ', 4, 37, 1, CAST(N'2026-07-04T21:18:47.633' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (32, N'Tai nghe Gaming Corsair HS55 Surround', 1590000, 0, 18, N'images/products/Tai_nghe_Gaming_Corsair_HS55_Surround.png', N'Âm thanh vòm 7.1, Micro khử ồn', 4, 33, 1, CAST(N'2026-07-04T21:18:47.637' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (33, N'Mainboard ASUS TUF GAMING B760M-PLUS', 4150000, 0, 11, N'images/products/Mainboard_ASUS_TUF_GAMING_B760M-PLUS.png', N'Socket LGA1700, hỗ trợ DDR5, PCIe 5.0', 5, 50, 1, CAST(N'2026-07-04T21:18:47.637' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (34, N'Mainboard MSI MAG B760M MORTAR WIFI', 4850000, 0, 10, N'images/products/Mainboard_MSI_MAG_B760_MORTAR_WIFI.png', N'Thiết kế tản nhiệt cực tốt cho CPU Intel gen 13/14', 5, 51, 1, CAST(N'2026-07-04T21:18:47.637' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (35, N'Mainboard Gigabyte Z790 AORUS ELITE AX', 7600000, 0, 5, N'images/products/Mainboard_Gigabyte_Z790_AORUS_ELITE_AX.png', N'Dòng cao cấp, tối ưu ép xung và tản nhiệt', 5, 52, 1, CAST(N'2026-07-04T21:18:47.637' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (36, N'VGA Gigabyte RTX 4070 SUPER WINDFORCE', 18900000, 0, 6, N'images/products/VGA_Gigabyte_RTX_4070_SUPER_WINDFORCE.png', N'12GB GDDR6X, hiệu năng đỉnh cao cho game 2K', 5, 52, 1, CAST(N'2026-07-04T21:18:47.637' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (37, N'VGA ASUS Dual GeForce RTX 4060', 8900000, 0, 15, N'images/products/VGA_ASUS_Dual_GeForce_RTX_4060.png', N'Thiết kế nhỏ gọn, 2 quạt làm mát hiệu quả', 5, 50, 1, CAST(N'2026-07-04T21:18:47.637' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (38, N'VGA MSI Radeon RX 7600 MECH 2X', 7200000, 0, 8, N'images/products/VGA_MSI_Radeon_RX_7600_MECH_2X.png', N'Hiệu năng tốt trong phân khúc giá phổ thông', 5, 51, 1, CAST(N'2026-07-04T21:18:47.637' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (39, N'Laptop Acer Nitro 5 AN515-58-5935', 19999000, 0, 10, N'images/products/Laptop_Acer_Nitro_5_AN515-58-5935.png', N'Intel Core i5-12450H (8C/12T, 3.3–4.4GHz), RTX 4050 6GB GDDR6, RAM 8GB DDR5 (2 khe, max 32GB), SSD 512GB NVMe (có khe mở rộng), màn 15.6" FHD IPS 144Hz, WiFi 6, bàn phím RGB 4 vùng, pin 57.5Wh, nặng ~2.5kg, Windows 11', 1, 6, 1, CAST(N'2026-07-04T21:18:47.640' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (40, N'Laptop ASUS TUF Gaming F16', 30290000, 0, 9, N'images/products/Laptop_ASUS_TUF_Gaming_F16.png', N'Core 5 210H (8C/12T, ~4.8GHz), RTX 4050 6GB (140W), RAM 16GB DDR5, SSD 512GB PCIe 4.0, màn 16" WUXGA 144Hz IPS (16:10), pin 56Wh, ~2.27kg, Win 11', 1, 2, 1, CAST(N'2026-07-04T21:18:47.640' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (41, N'Laptop Dell XPS 15 9530', 42990000, 0, 10, N'images/products/Laptop_Dell_XPS_15_9530.png', N'Core i7-13700H, RTX 4050, 16GB RAM, 1TB SSD, màn hình OLED 3.5K', 1, 4, 1, CAST(N'2026-07-04T21:18:47.640' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (42, N'Laptop Lenovo Legion Slim 5 16IRH8', 34500000, 0, 10, N'images/products/Laptop_Lenovo_Legion_Slim_5_16IRH8.png', N'Core i7-13700H, RTX 4060, 16GB RAM, 512GB SSD, 165Hz', 1, 3, 1, CAST(N'2026-07-04T21:18:47.640' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (43, N'Laptop Gigabyte G5 KF', 22490000, 0, 14, N'images/products/Laptop_Gigabyte_G5_KF.png', N'Core i5-12500H, RTX 4060, 8GB RAM, 512GB SSD', 1, 8, 1, CAST(N'2026-07-04T21:18:47.640' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (44, N'MacBook Pro 14 M3 2024', 39990000, 0, 8, N'images/products/MacBook_Pro_14_M3_2024.png', N'Chip M3 8-core CPU, 10-core GPU, 8GB RAM, 512GB SSD', 1, 1, 1, CAST(N'2026-07-04T21:18:47.640' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (45, N'Laptop ASUS Vivobook 14 X1404VA', 13990000, 0, 19, N'images/products/Laptop_ASUS_Vivobook_14_X1404VA.png', N'Core i5-1335U, 8GB RAM, 512GB SSD, màn hình IPS', 1, 2, 1, CAST(N'2026-07-04T21:18:47.640' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (46, N'PC Văn Phòng HP ProTower 280 G9', 11500000, 0, 5, N'images/products/PC_Van_Phong_HP_ProTower_280_G9.png', N'Core i3-12100, 8GB RAM, 256GB SSD, Windows 11 Home', 3, 24, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (47, N'iPhone 15 128GB', 19790000, 0, 30, N'images/products/iPhone_15_128GB.png', N'Chip A16 Bionic, Màn hình Super Retina XDR, USB-C', 2, 11, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (48, N'Samsung Galaxy Z Flip5 256GB', 16990000, 0, 12, N'images/products/Samsung_Galaxy_Z_Flip5_256GB.png', N'Snapdragon 8 Gen 2, Màn hình gập, Camera 12MP', 2, 12, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (49, N'Oppo Reno11 5G', 9990000, 0, 25, N'images/products/Oppo_Reno11_5G.png', N'Dimensity 7050, 8GB RAM, 256GB ROM, Sạc nhanh 67W', 2, 14, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (50, N'Xiaomi 14 Ultra', 29990000, 0, 5, N'images/products/Xiaomi_14_Ultra.png', N'Snapdragon 8 Gen 3, Camera Leica 1 inch, 16GB RAM', 2, 13, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (51, N'iPad Air 5 M1 Wi-Fi 64GB', 13490000, 0, 18, N'images/products/iPad_Air_5_M1_Wi-Fi_64GB.png', N'Chip M1 siêu mạnh, RAM 8GB, Màn hình 10.9 inch', 2, 11, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (52, N'Samsung Galaxy Tab S9 FE', 8990000, 0, 15, N'images/products/Samsung_Galaxy_Tab_S9_FE.png', N'Exynos 1380, Kèm bút S-Pen, Chống nước IP68', 2, 12, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (53, N'CPU Intel Core i7-14700K', 11200000, 0, 12, N'images/products/CPU_Intel_Core_i7-14700K.png', N'20 Nhân 28 Luồng, Turbo lên đến 5.6GHz', 5, 48, 1, CAST(N'2026-07-04T21:18:47.643' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (54, N'CPU AMD Ryzen 5 7600', 5450000, 0, 20, N'images/products/CPU_AMD_Ryzen_5_7600.png', N'6 Nhân 12 Luồng, Socket AM5, Kèm tản nhiệt Wraith Stealth', 5, 49, 1, CAST(N'2026-07-04T21:18:47.647' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (55, N'VGA ASUS ROG Strix RTX 4080 Super', 32500000, 0, 4, N'images/products/VGA_ASUS_ROG_Strix_RTX_4080_Super.png', N'16GB GDDR6X, Led RGB, 3 Fan tản nhiệt', 5, 50, 1, CAST(N'2026-07-04T21:18:47.647' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (56, N'VGA Colorful iGame RTX 4060 Ti Ultra W OC', 11990000, 0, 10, N'images/products/VGA_Colorful_iGame_RTX_4060_Ti_Ultra_W_OC.png', N'8GB GDDR6, Thiết kế trắng cực đẹp', 5, 58, 1, CAST(N'2026-07-04T21:18:47.647' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (57, N'Mainboard ASRock Z790 Pro RS', 5490000, 0, 15, N'images/products/Mainboard_ASRock_Z790_Pro_RS.png', N'Socket LGA1700, DDR5, PCIe 5.0, Wi-Fi 6E', 5, 65, 1, CAST(N'2026-07-04T21:18:47.647' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (58, N'Nguồn Corsair RM850e 850W 80 Plus Gold', 2950000, 0, 25, N'images/products/Nguon_Corsair_RM850e_850W_80_Plus_Gold.png', N'Full Modular, Chuẩn ATX 3.0 & PCIe 5.0', 5, 55, 1, CAST(N'2026-07-04T21:18:47.647' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (59, N'Tản nhiệt khí DeepCool AK620 Digital', 1850000, 0, 30, N'images/products/Tan_nhiet_khi_DeepCool_AK620_Digital.png', N'Màn hình hiển thị nhiệt độ, Hiệu năng tản nhiệt cực tốt', 5, 66, 1, CAST(N'2026-07-04T21:18:47.647' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (60, N'Ram Lexar Ares RGB 32GB (2x16GB) DDR5 6000MHz', 3290000, 0, 40, N'images/products/Ram_Lexar_Ares_RGB_32GB_(2x16GB)_DDR5_6000MHz.png', N'Tốc độ cực cao, Hỗ trợ Intel XMP 3.0 & AMD EXPO', 5, 60, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (61, N'SSD Kingston KC3000 2TB PCIe 4.0 NVMe', 4150000, 0, 20, N'images/products/SSD_Kingston_KC3000_2TB_PCIe_4.0_NVMe.png', N'Tốc độ đọc 7000MB/s, chuẩn PCIe Gen 4x4 cao cấp', 5, 53, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (62, N'Vỏ Case Antec C8 - Black', 2850000, 0, 12, N'images/products/Vo_Case_Antec_C8-Black.png', N'Thiết kế bể cá, kính cường lực mặt trước và hông', 5, 67, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (63, N'Bàn phím cơ AKKO 3098B Multi-mode Dracula Castle', 1850000, 0, 20, N'images/products/Ban_phim_co_AKKO_3098B_Multi-mode_Dracula_Castle.png', N'3 Chế độ kết nối, Akko CS Switch Jelly Blue', 4, 34, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (64, N'Bàn phím cơ DareU EK75 White Black', 750000, 0, 50, N'images/products/Ban_phim_co_DareU_EK75_White_Black.png', N'Layout 75%, Led Rainbow, Blue Switch', 4, 35, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (65, N'Chuột Logitech G Pro X Superlight 2', 3490000, 0, 15, N'images/products/Chuot_Logitech_G_Pro_X_Superlight_2.png', N'Trọng lượng siêu nhẹ 60g, cảm biến HERO 2', 4, 29, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (66, N'Chuột Razer DeathAdder V3 Pro', 3250000, 0, 10, N'images/products/Chuot_Razer_DeathAdder_V3_Pro.png', N'Thiết kế công thái học, cảm biến Focus Pro 30K', 4, 30, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (67, N'Tai nghe Marshall Major IV', 3690000, 0, 20, N'images/products/Tai_nghe_Marshall_Major_IV.png', N'Pin hơn 80 giờ, sạc không dây, âm thanh đặc trưng Marshall', 4, 41, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (68, N'Loa Bluetooth Marshall Emberton II', 3890000, 0, 15, N'images/products/Loa_Bluetooth_Marshall_Emberton_II.png', N'Âm thanh 360 độ, Chống nước IP67', 4, 41, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (69, N'Màn hình Dell UltraSharp U2723QE', 13500000, 0, 10, N'images/products/Man_hinh_Dell_UltraSharp_U2723QE.png', N'27 inch, 4K, Tấm nền IPS Black, 100% sRGB', 5, 81, 1, CAST(N'2026-07-04T21:18:47.650' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (70, N'Màn hình AOC 24G2SP', 3450000, 0, 25, N'images/products/Man_hinh_AOC_24G2SP.png', N'24 inch, IPS, 165Hz, chuyên game giá rẻ', 5, 68, 1, CAST(N'2026-07-04T21:18:47.653' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (71, N'Màn hình ViewSonic VP2756-2K', 8490000, 0, 8, N'images/products/Man_hinh_ViewSonic_VP2756-2K.png', N'27 inch, 2K, Chuyên đồ họa, chuẩn màu Pantone', 5, 69, 1, CAST(N'2026-07-04T21:18:47.653' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (72, N'Laptop ASUS Zenbook 14 OLED UX3405', 28990000, 0, 12, N'images/products/Laptop_ASUS_Zenbook_14_OLED_UX3405.png', N'Core Ultra 5 125H, 16GB RAM, 512GB SSD, Màn hình OLED 3K 120Hz', 1, 2, 1, CAST(N'2026-07-04T21:18:47.653' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (73, N'Laptop HP Victus 16 2024', 24500000, 0, 15, N'images/products/Laptop_HP_Victus_16_2024.png', N'Core i5-13500H, RTX 4050, 16GB RAM, 512GB SSD, 144Hz', 1, 5, 1, CAST(N'2026-07-04T21:18:47.653' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (74, N'Laptop MSI Modern 15 B13M', 14290000, 0, 20, N'images/products/Laptop_MSI_Modern_15_B13M.png', N'Core i5-1335U, 16GB RAM, 512GB SSD, mỏng nhẹ thời trang', 1, 7, 1, CAST(N'2026-07-04T21:18:47.653' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (75, N'Laptop Acer Swift Go 14', 18990000, 0, 10, N'images/products/Laptop_Acer_Swift_Go_14.png', N'Core i5-13500H, 16GB RAM, 512GB SSD, OLED 2.8K 90Hz', 1, 6, 1, CAST(N'2026-07-04T21:18:47.653' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (76, N'Laptop Lenovo Yoga Slim 7i Gen 9', 31500000, 0, 7, N'images/products/Laptop_Lenovo_Yoga_Slim_7i_Gen_9.png', N'Core Ultra 7 155H, 16GB RAM, 1TB SSD, Cảm ứng OLED', 1, 3, 1, CAST(N'2026-07-04T21:18:47.653' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (77, N'PC Gaming Technomous G02', 22900000, 0, 5, N'images/products/PC_Gaming_Technomous_G02.png', N'Core i5-13400F | RTX 4060 | 16GB DDR5 | 500GB SSD', 3, 22, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (78, N'iPhone 14 128GB', 16490000, 0, 40, N'images/products/iPhone_14_128GB.png', N'Chip A15 Bionic, Camera kép 12MP, Pin dùng cả ngày', 2, 11, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (79, N'Samsung Galaxy A55 5G', 11490000, 0, 50, N'images/products/Samsung_Galaxy_A55_5G.png', N'Exynos 1480, RAM 8GB, Khung viền kim loại chắc chắn', 2, 12, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (80, N'Xiaomi Redmi Note 13', 4590000, 0, 100, N'images/products/Xiaomi_Redmi_Note_13.png', N'Màn hình AMOLED 120Hz, Camera 108MP, Sạc nhanh 33W', 2, 13, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (81, N'Oppo Reno12 Pro 5G', 17490000, 0, 15, N'images/products/Oppo_Reno12_Pro_5G.png', N'Dimensity 7300-Energy, AI Camera chuyên nghiệp', 2, 14, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (82, N'iPad Pro M4 11 inch (2024)', 28990000, 0, 10, N'images/products/iPad_Pro_M4_11_inch_2024.png', N'Chip M4, Màn hình Ultra Retina XDR, thiết kế siêu mỏng', 2, 11, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (83, N'Máy tính bảng Xiaomi Pad 6', 8490000, 0, 25, N'images/products/May_tinh_bang_Xiaomi_Pad_6.png', N'Snapdragon 870, Màn hình 144Hz, Thân máy kim loại', 2, 13, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (84, N'CPU Intel Core i5-14600K', 8590000, 0, 20, N'images/products/CPU_Intel_Core_i514600K.png', N'14 Nhân 20 Luồng, LGA 1700, Hiệu năng gaming mạnh mẽ', 5, 48, 1, CAST(N'2026-07-04T21:18:47.657' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (85, N'CPU AMD Ryzen 9 7900X', 10900000, 0, 10, N'images/products/CPU_AMD_Ryzen_9_7900X.png', N'12 Nhân 24 Luồng, Turbo up to 5.6GHz, Socket AM5', 5, 49, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (86, N'VGA Gigabyte RTX 4070 Ti Gaming OC', 23900000, 0, 8, N'images/products/VGA_Gigabyte_RTX_4070_Ti_Gaming_OC.png', N'12GB GDDR6X, Hệ thống làm mát Windforce độc quyền', 5, 52, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (87, N'VGA MSI RTX 3050 Ventus 2X XS', 5990000, 0, 30, N'images/products/VGA_MSI_RTX_3050_Ventus_2X_XS.png', N'8GB GDDR6, Nhỏ gọn, tiết kiệm điện năng', 5, 51, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (88, N'Mainboard ASUS ROG MAXIMUS Z790 HERO', 16500000, 0, 5, N'images/products/Mainboard_ASUS_ROG_MAXIMUS_Z790_HERO.png', N'Siêu phẩm cho ép xung, hỗ trợ DDR5, Wi-Fi 6E', 5, 50, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (89, N'Mainboard MSI PRO B760M-A WIFI', 3850000, 0, 14, N'images/products/Mainboard_MSI_PRO_B760MA_WIFI.png', N'Hỗ trợ DDR5, giải pháp lý tưởng cho i5/i7 non-K', 5, 51, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (90, N'Ram G.Skill Trident Z5 RGB 32GB (2x16GB) 6000MHz', 3450000, 0, 24, N'images/products/Ram_GSkill_Trident_Z5_RGB_32GB_2x16GB_6000MHz.png', N'Thiết kế cực đẹp, hiệu năng cao cho Intel/AMD', 5, 73, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (91, N'SSD Samsung 990 Pro 2TB M.2 NVMe', 5190000, 0, 15, N'images/products/SSD_Samsung_990_Pro_2TB_M2_NVMe.png', N'Tốc độ đọc 7450MB/s, SSD nhanh nhất thế giới Gen 4', 5, 54, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (92, N'SSD Crucial P3 Plus 1TB Gen4', 1950000, 0, 35, N'images/products/SSD_Crucial_P3_Plus_1TB_Gen4.png', N'NVMe PCIe 4.0, Giá cực tốt so với hiệu năng', 5, 70, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (93, N'Nguồn MSI MAG A750GL 750W 80 Plus Gold', 2550000, 0, 20, N'images/products/Nguon_MSI_MAG_A750GL_750W_80_Plus_Gold.png', N'Chuẩn ATX 3.0, Cáp rời hoàn toàn (Full Modular)', 5, 51, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (94, N'Nguồn Gigabyte P650B 650W 80 Plus Bronze', 1350000, 0, 40, N'images/products/Nguon_Gigabyte_P650B_650W_80_Plus_Bronze.png', N'Hoạt động bền bỉ, tụ điện chất lượng cao', 5, 52, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (95, N'Tản nhiệt nước ASUS ROG RYUJIN III 360 ARGB', 8990000, 0, 5, N'images/products/Tan_nhiet_nuoc_ASUS_ROG_RYUJIN_III_360_ARGB.png', N'Màn hình LCD 3.5 inch hiển thị thông số, Fan Noctua', 5, 50, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (96, N'Tản nhiệt khí Cooler Master Hyper 212 Halo White', 950000, 0, 50, N'images/products/Tan_nhiet_khi_Cooler_Master_Hyper_212_Halo_White.png', N'Phiên bản màu trắng tinh tế, Led ARGB rực rỡ', 5, 64, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (97, N'Vỏ Case Mik LV12 Mini Elite', 1150000, 0, 20, N'images/products/Vo_Case_Mik_LV12_Mini_Elite.png', N'Thiết kế bể cá mini, kính cường lực 2 mặt', 5, 71, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (98, N'Bàn phím Razer Huntsman V3 Pro TKL', 5690000, 0, 10, N'images/products/Ban_phim_Razer_Huntsman_V3_Pro_TKL.png', N'Switch quang học Analog, phản hồi cực nhanh', 4, 30, 1, CAST(N'2026-07-04T21:18:47.660' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (99, N'Bàn phím Corsair K70 RGB TKL Champion Series', 3150000, 0, 15, N'images/products/Ban_phim_Corsair_K70_RGB_TKL_Champion_Series.png', N'Tần số gửi tín hiệu 8000Hz, Switch Cherry MX Speed', 4, 33, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (100, N'Chuột Logitech G304 Lightspeed Wireless', 790000, 0, 100, N'images/products/Chuot_Logitech_G304_Lightspeed_Wireless.png', N'Cảm biến HERO 12K, Pin dùng lên đến 250 giờ', 4, 29, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (101, N'Chuột ASUS ROG Harpe Ace Aim Lab Edition', 2850000, 0, 12, N'images/products/Chuot_ASUS_ROG_Harpe_Ace_Aim_Lab_Edition.png', N'Trọng lượng siêu nhẹ 54g, độ chính xác cực cao', 4, 45, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (102, N'Tai nghe Sony WH-CH720N', 2490000, 0, 30, N'images/products/Tai_nghe_Sony_WHCH720N.png', N'Chống ồn chủ động giá rẻ, thiết kế siêu nhẹ', 4, 37, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (103, N'Loa Bluetooth Sony SRS-XB100', 1250000, 0, 45, N'images/products/Loa_Bluetooth_Sony_SRSXB100.png', N'Nhỏ gọn, âm thanh Extra Bass mạnh mẽ, IP67', 4, 37, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (104, N'Màn hình LG 24MP60G-B', 2850000, 0, 35, N'images/products/Man_hinh_LG_24MP60GB.png', N'24 inch IPS FHD, 75Hz, 1ms Motion Blur Reduction', 5, 80, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (105, N'Màn hình ASUS VY249HE Eye Care', 2950000, 0, 40, N'images/products/Man_hinh_ASUS_VY249HE_Eye_Care.png', N'24 inch, 75Hz, Công nghệ kháng khuẩn, bảo vệ mắt', 5, 50, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (106, N'Màn hình Philips 272E1GAEZ', 4150000, 0, 10, N'images/products/Man_hinh_Philips_272E1GAEZ.png', N'27 inch, 144Hz, Loa tích hợp, chân đế linh hoạt', 5, 72, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (107, N'MacBook Pro 16 inch M3 Max', 92990000, 0, 5, N'images/products/MacBook_Pro_16_inch_M3_Max.png', N'16-Core CPU, 40-Core GPU, 48GB RAM, 1TB SSD, Liquid Retina XDR', 1, 1, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (108, N'MacBook Air 15 inch M3 2024', 32990000, 0, 15, N'images/products/MacBook_Air_15_inch_M3_2024.png', N'8-Core CPU, 10-Core GPU, 16GB RAM, 512GB SSD, Midnight', 1, 1, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (109, N'MacBook Pro 14 inch M2 Pro (Refurbished)', 31500000, 0, 6, N'images/products/MacBook_Pro_14_inch_M2_Pro_Refurbished.png', N'10-Core CPU, 16-Core GPU, 16GB RAM, 512GB SSD', 1, 1, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (110, N'MacBook Air M1 8GB 256GB (Gold Standard)', 18490000, 0, 50, N'images/products/MacBook_Air_M1_8GB_256GB_Gold_Standard.png', N'Dòng laptop quốc dân, hiệu năng ổn định, pin cực bền', 1, 1, 1, CAST(N'2026-07-04T21:18:47.663' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (111, N'Màn hình LG DualUp 28MQ780-B', 12500000, 0, 7, N'images/products/Man_hinh_LG_DualUp_28MQ780B.png', N'Tỉ lệ 16:18 độc đáo, tương đương 2 màn hình 21 inch chồng lên nhau', 5, 80, 1, CAST(N'2026-07-04T21:18:47.667' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (112, N'VGA ASUS ProArt RTX 4070 Ti SUPER', 24990000, 0, 10, N'images/products/VGA_ASUS_ProArt_RTX_4070_Ti_SUPER.png', N'Thiết kế tối giản không LED, chuyên cho workstation đồ họa', 5, 50, 1, CAST(N'2026-07-04T21:18:47.667' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (113, N'CPU Intel Core i9-14900KS', 17500000, 0, 5, N'images/products/CPU_Intel_Core_i914900KS.png', N'Special Edition, xung nhịp kỷ lục lên đến 6.2GHz', 5, 48, 1, CAST(N'2026-07-04T21:18:47.667' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (114, N'Mainboard GIGABYTE Z790 AERO G', 8200000, 0, 12, N'images/products/Mainboard_GIGABYTE_Z790_AERO_G.png', N'Thiết kế Vision trắng bạc chuyên dụng cho Content Creator', 5, 52, 1, CAST(N'2026-07-04T21:18:47.667' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (115, N'Nguồn ASUS ROG Thor 1000W Platinum II', 7900000, 0, 8, N'images/products/Nguon_ASUS_ROG_Thor_1000W_Platinum_II.png', N'Màn hình OLED hiển thị công suất tiêu thụ thực tế', 5, 50, 1, CAST(N'2026-07-04T21:18:47.667' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (116, N'Chuột Apple Magic Mouse 2 (Black)', 2450000, 0, 30, N'images/products/Chuot_Apple_Magic_Mouse_2_Black.png', N'Bề mặt cảm ứng đa điểm, sạc qua cổng Lightning', 4, 46, 1, CAST(N'2026-07-04T21:18:47.667' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (117, N'Bàn di chuột Apple Magic Trackpad 2', 3290000, 0, 20, N'images/products/Ban_di_chuot_Apple_Magic_Trackpad_2.png', N'Hỗ trợ Force Touch, diện tích di chuột rộng rãi', 4, 46, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (118, N'Loa Bose QuietComfort Ultra', 9490000, 0, 12, N'images/products/Loa_Bose_QuietComfort_Ultra.png', N'Chống ồn tốt nhất thế giới, âm thanh đắm chìm', 4, 40, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (119, N'iPhone 15 Pro 128GB', 24990000, 0, 20, N'images/products/iPhone_15_Pro_128GB.png', N'Khung viền Titan, Chip A17 Pro, Camera Zoom 3x', 2, 11, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (120, N'Samsung Galaxy S24 Plus', 21500000, 0, 10, N'images/products/Samsung_Galaxy_S24_Plus.png', N'Màn hình QHD+, Galaxy AI, Camera 50MP chuyên nghiệp', 2, 12, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (121, N'Honor Magic6 Pro', 19990000, 0, 8, N'images/products/Honor_Magic6_Pro.png', N'Camera Falcon siêu nhanh, Pin Silicon-carbon 5600mAh', 2, 16, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (122, N'Huawei MatePad Pro 13.2', 21990000, 0, 5, N'images/products/Huawei_MatePad_Pro_132.png', N'Màn hình Flexible OLED cực mỏng, hiệu năng mạnh mẽ', 2, 19, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (123, N'Lenovo Tab P12 Pro', 14500000, 0, 12, N'images/products/Lenovo_Tab_P12_Pro.png', N'Màn hình 12.6 inch AMOLED 120Hz, kèm bút Precision Pen 3', 2, 20, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (124, N'Vỏ Case Jonsbo TK-1 White', 2450000, 0, 15, N'images/products/Vo_Case_Jonsbo_TK1_White.png', N'Thiết kế kính cong 3 mặt, hỗ trợ mainboard ITX/M-ATX', 5, 74, 1, CAST(N'2026-07-04T21:18:47.670' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (125, N'Vỏ Case ASUS ROG Hyperion GR701', 11500000, 0, 5, N'images/products/Vo_Case_ASUS_ROG_Hyperion_GR701.png', N'Siêu phẩm vỏ case full tower, hỗ trợ 2 nguồn, tản nhiệt 420mm', 5, 50, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (126, N'Ổ cứng SSD di động SanDisk Extreme Pro Portable 1TB', 3850000, 0, 25, N'images/products/O_cung_SSD_di_dong_SanDisk_Extreme_Pro_Portable_1TB.png', N'Tốc độ 2000MB/s, chống nước IP55, thiết kế siêu bền', 5, 84, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (127, N'Ổ cứng HDD WD Red Plus 4TB', 3250000, 0, 20, N'images/products/O_cung_HDD_WD_Red_Plus_4TB.png', N'Chuyên dụng cho hệ thống lưu trữ NAS, hoạt động 24/7', 5, 56, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (128, N'Laptop MSI Pulse 15 B13VGK', 36990000, 0, 5, N'images/products/Laptop_MSI_Pulse_15_B13VGK.png', N'Core i7-13700H, RTX 4070, 16GB RAM, 1TB SSD', 1, 7, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (129, N'Laptop GIGABYTE AORUS 15 BKF', 33500000, 0, 8, N'images/products/Laptop_GIGABYTE_AORUS_15_BKF.png', N'Core i7-13700H, RTX 4060, 16GB RAM, 1TB SSD', 1, 8, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (130, N'Laptop GIGABYTE G6 KF (2024)', 26500000, 0, 10, N'images/products/Laptop_GIGABYTE_G6_KF_2024.png', N'Core i7-13620H, RTX 4060, 16GB RAM, 512GB SSD', 1, 8, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (131, N'Laptop Dell G15 5530', 25990000, 0, 12, N'images/products/Laptop_Dell_G15_5530.png', N'Core i5-13450HX, RTX 4050, 16GB RAM, 512GB SSD', 1, 4, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (132, N'Laptop Dell Alienware m16 R2', 58000000, 0, 3, N'images/products/Laptop_Dell_Alienware_m16_R2.png', N'Ultra 7 155H, RTX 4070, 32GB RAM, 1TB SSD', 1, 4, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (133, N'Vivo V30 5G', 12990000, 0, 20, N'images/products/Vivo_V30_5G.png', N'Snapdragon 7 Gen 3, Camera Aura Light, 12GB RAM', 2, 21, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (134, N'Vivo Y100', 7290000, 0, 30, N'images/products/Vivo_Y100.png', N'Snapdragon 685, Sạc nhanh 80W, Thiết kế đổi màu', 2, 21, 1, CAST(N'2026-07-04T21:18:47.673' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (135, N'Vivo X100 Pro', 21500000, 0, 5, N'images/products/Vivo_X100_Pro.png', N'Dimensity 9300, Camera Zeiss 1 inch, Sạc 100W', 2, 21, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (136, N'Honor X9b 5G', 8490000, 0, 25, N'images/products/Honor_X9b_5G.png', N'Màn hình chống rơi vỡ, Pin 5800mAh, 12GB RAM', 2, 16, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (137, N'Honor 90 5G', 10490000, 0, 15, N'images/products/Honor_90_5G.png', N'Camera 200MP, Màn hình bảo vệ mắt dimming 3840Hz', 2, 16, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (138, N'Máy tính để bàn Dell OptiPlex 7010 Tower', 15800000, 0, 10, N'images/products/May_tinh_de_ban_Dell_OptiPlex_7010_Tower.png', N'Core i5-13500, 8GB RAM, 512GB SSD, thiết kế bền bỉ', 3, 23, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (139, N'Máy tính bộ Dell Inspiron 3020', 12900000, 0, 12, N'images/products/May_tinh_bo_Dell_Inspiron_3020.png', N'Core i3-13100, 8GB RAM, 256GB SSD, nhỏ gọn', 3, 23, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (140, N'PC Lenovo IdeaCentre 3 07IRB8', 11200000, 0, 15, N'images/products/PC_Lenovo_IdeaCentre_3_07IRB8.png', N'Core i3-13100, 8GB RAM, 512GB SSD, Wifi + BT', 3, 25, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (141, N'PC Technomous Office Mini T1', 7500000, 0, 20, N'images/products/PC_Technomous_Office_Mini_T1.png', N'Core i3-12100, 8GB RAM, 256GB SSD', 3, 22, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (142, N'PC Technomous Office Pro T2', 10500000, 0, 10, N'images/products/PC_Technomous_Office_Pro_T2.png', N'Core i5-12400, 16GB RAM, 512GB SSD', 3, 22, 1, CAST(N'2026-07-04T21:18:47.677' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (143, N'CPU Intel Core i3-14100', 3550000, 0, 25, N'images/products/CPU_Intel_Core_i314100.png', N'4 Nhân 8 Luồng, LGA 1700', 5, 48, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (144, N'CPU AMD Ryzen 5 8600G', 5990000, 0, 15, N'images/products/CPU_AMD_Ryzen_5_8600G.png', N'Tích hợp Radeon 760M, 6 Nhân 12 Luồng', 5, 49, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (145, N'VGA Asrock Radeon RX 7900 XTX Phantom Gaming', 28500000, 0, 5, N'images/products/VGA_Asrock_Radeon_RX_7900_XTX_Phantom_Gamin.png', N'24GB GDDR6, Đèn Led Polychrome RGB', 5, 65, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (146, N'VGA Inno3D RTX 4060 Twin X2 OC White', 8200000, 0, 20, N'images/products/VGA_Inno3D_RTX_4060_Twin_X2_OC_White.png', N'8GB GDDR6, Thiết kế 2 fan trắng', 5, 75, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (147, N'VGA PNY RTX 4070 Super Verto Overclocked', 17900000, 0, 8, N'images/products/VGA_PNY_RTX_4070_Super_Verto_Overclocked.png', N'12GB GDDR6X, dòng chuyên nghiệp độ bền cao', 5, 59, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (148, N'Mainboard AORUS Z790 ELITE X WIFI7', 8900000, 0, 10, N'images/products/Mainboard_AORUS_Z790_ELITE_X_WIFI7.png', N'Hỗ trợ Wifi 7, DDR5 lên đến 8266MHz', 5, 76, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (149, N'Mainboard GIGABYTE H610M H V2', 21500000, 0, 50, N'images/products/Mainboard_GIGABYTE_H610M_H_V2.png', N'LGA 1700, hỗ trợ Intel Gen 12, 13, 14', 5, 52, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (150, N'Nguồn Cooler Master MWE 750 Bronze V2', 1750000, 0, 30, N'images/products/Nguon_Cooler_Master_MWE_750_Bronze_V2.png', N'750W chuẩn 80 Plus Bronze, fan 120mm HDB', 5, 64, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (151, N'Bàn phím cơ ATK68 (Magnetic Switch)', 2850000, 0, 15, N'images/products/Ban_phim_co_ATK68_Magnetic_Switch.png', N'Switch nam châm, hỗ trợ Rapid Trigger', 4, 42, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (152, N'Bàn phím cơ ATK75 Pro', 3150000, 0, 12, N'images/products/Ban_phim_co_ATK75_Pro.png', N'Gasket Mount, Led RGB, Hot-swap', 4, 42, 1, CAST(N'2026-07-04T21:18:47.680' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (153, N'Bàn phím Fuhlen Eraser', 850000, 0, 50, N'images/products/Ban_phim_Fuhlen_Eraser.png', N'Switch quang cơ, Led RGB, Chống nước', 4, 36, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (154, N'Chuột Fuhlen G90 (Black/Pink)', 350000, 0, 100, N'images/products/Chuot_Fuhlen_G90_BlackPink.png', N'Switch bất tử Magnet-Optical', 4, 36, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (155, N'Chuột Rapoo V20S RGB', 290000, 0, 80, N'images/products/Chuot_Rapoo_V20S_RGB.png', N'Cảm biến 3000 DPI, Led 16 triệu màu', 4, 31, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (156, N'Tai nghe Xiaomi Buds 5', 2150000, 0, 40, N'images/products/Tai_nghe_Xiaomi_Buds_5.png', N'Chống ồn 40dB, hỗ trợ Hi-Res Audio', 4, 47, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (157, N'Loa Tronsmart Bang SE', 1450000, 0, 20, N'images/products/Loa_Tronsmart_Bang_SE.png', N'Công suất 40W, Chống nước IPX6, Pin 24h', 4, 43, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (158, N'Loa Bluetooth Anker Soundcore Motion Boom', 2350000, 0, 15, N'images/products/Loa_Bluetooth_Anker_Soundcore_Motion_Boom.png', N'Âm thanh BassUp, driver Titan nguyên chất', 4, 38, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (159, N'Màn hình Philips 242E1GAJ', 3150000, 0, 20, N'images/products/Man_hinh_Philips_242E1GAJ.png', N'24 inch, VA, 144Hz, 1ms, Loa tích hợp', 5, 72, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (160, N'Màn hình Xiaomi Mi Curved Gaming Monitor 34', 8900000, 0, 10, N'images/products/Man_hinh_Xiaomi_Mi_Curved_Gaming_Monitor_34.png', N'34 inch, 2K, 144Hz, 1500R WQHD', 5, 82, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (161, N'Màn hình HP M27fw White', 4650000, 0, 15, N'images/products/Man_hinh_HP_M27fw_White.png', N'27 inch, IPS, 75Hz, Thiết kế siêu mỏng trắng bạc', 5, 83, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (162, N'Màn hình MSI Modern MD271P', 4250000, 0, 12, N'images/products/Man_hinh_MSI_Modern_MD271P.png', N'27 inch, FHD, 75Hz, Chân đế xoay đa năng', 5, 51, 1, CAST(N'2026-07-04T21:18:47.683' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (163, N'Vỏ Case Magic Aqua M', 950000, 0, 30, N'images/products/Vo_Case_Magic_Aqua_M.png', N'Mặt kính vô cực, hỗ trợ M-ATX', 5, 77, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (164, N'Vỏ Case Magic MIX-Tower', 1250000, 0, 20, N'images/products/Vo_Case_Magic_MIXTower.png', N'Tặng kèm 3 fan Led, thiết kế thoáng khí', 5, 77, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (165, N'Vỏ Case Adata XPG Invader', 1850000, 0, 15, N'images/products/Vo_Case_Adata_XPG_Invader.png', N'Thép SPCC cao cấp, lọc bụi nam châm', 5, 78, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (166, N'Vỏ Case Adata XPG Cruiser', 2950000, 0, 10, N'images/products/Vo_Case_Adata_XPG_Cruiser.png', N'Mặt trước kính cường lực, rộng rãi', 5, 78, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (167, N'Tản nhiệt khí Jonsbo CR-1000 Evo', 350000, 0, 50, N'images/products/Tan_nhiet_khi_Jonsbo_CR1000_Evo.png', N'4 ống đồng, Led Auto RGB', 5, 74, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (168, N'Tản nhiệt khí Jonsbo CR-1400 White', 420000, 0, 40, N'images/products/Tan_nhiet_khi_Jonsbo_CR1400_White.png', N'Nhỏ gọn cho mainboard ITX', 5, 74, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (169, N'Tản nhiệt khí Magic One M4', 320000, 0, 60, N'images/products/Tan_nhiet_khi_Magic_One_M4.png', N'Tương thích socket LGA 1700/AM5', 5, 77, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (170, N'Laptop Acer Swift Edge 16 OLED', 32500000, 0, 5, N'images/products/Laptop_Acer_Swift_Edge_16_OLED.png', N'Ryzen 7 7840U, 16GB RAM, 512GB SSD, Màn hình 3.2K OLED siêu nhẹ', 1, 6, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (171, N'Laptop Dell Latitude 5440', 21900000, 0, 10, N'images/products/Laptop_Dell_Latitude_5440.png', N'Core i5-1335U, 16GB RAM, 512GB SSD, Bền bỉ chuẩn quân đội', 1, 4, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (172, N'Laptop Lenovo IdeaPad Slim 5 14IAH8', 16490000, 0, 15, N'images/products/Laptop_Lenovo_IdeaPad_Slim_5_14IAH8.png', N'Core i5-12450H, 16GB RAM, 512GB SSD, Vỏ nhôm nguyên khối', 1, 3, 1, CAST(N'2026-07-04T21:18:47.687' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (173, N'Laptop Acer Nitro V 15 ANV15-51', 21490000, 0, 8, N'images/products/Laptop_Acer_Nitro_V_15_ANV1551.png', N'Core i5-13420H, RTX 2050 4GB, 16GB RAM, 512GB SSD', 1, 6, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (174, N'Máy tính bộ Dell Vostro 3020 SFF', 13200000, 0, 7, N'images/products/May_tinh_bo_Dell_Vostro_3020_SFF-1.png', N'Core i5-13400, 8GB RAM, 512GB SSD, thiết kế nhỏ gọn tiết kiệm diện tích', 3, 23, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (175, N'PC Lenovo ThinkCentre M70q Gen 4', 14500000, 0, 5, N'images/products/PC_Lenovo_ThinkCentre_M70q_Gen_4.png', N'Core i5-13400T, 16GB RAM, 256GB SSD, Tiny Form Factor', 3, 25, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (176, N'VGA Inno3D RTX 3050 Twin X2', 5850000, 0, 15, N'images/products/VGA_Inno3D_RTX_3050_Twin_X2.png', N'8GB GDDR6, Nhỏ gọn, hiệu năng tốt cho game eSport', 5, 75, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (177, N'VGA PNY GeForce GTX 1650 Single Fan', 3950000, 0, 20, N'images/products/VGA_PNY_GeForce_GTX_1650_Single_Fan.png', N'4GB GDDR6, không cần nguồn phụ, phù hợp nâng cấp máy cũ', 5, 59, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (178, N'VGA Leadtek NVIDIA RTX A2000', 14900000, 0, 3, N'images/products/VGA_Leadtek_NVIDIA_RTX_A2000.png', N'6GB GDDR6, Card đồ họa chuyên dụng cho thiết kế CAD/BIM', 5, 79, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (179, N'VGA Leadtek Quadro T1000', 6500000, 0, 6, N'images/products/VGA_Leadtek_Quadro_T1000.png', N'4GB GDDR6, cấu hình thấp (Low Profile) cho máy bộ', 5, 79, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (180, N'Bàn phím Fuhlen L411', 250000, 0, 100, N'images/products/Ban_phim_Fuhlen_L411.png', N'Bàn phím huyền thoại, độ bền cực cao cho văn phòng/net', 4, 36, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (181, N'Bàn phím không dây Rapoo E9050G', 850000, 0, 24, N'images/products/Ban_phim_khong_day_Rapoo_E9050G.png', N'Thiết kế siêu mỏng, kết nối Bluetooth & 2.4GHz đa thiết bị', 4, 31, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (182, N'Bàn phím cơ Rapoo V500 Pro Yellow Blue', 790000, 0, 30, N'images/products/Ban_phim_co_Rapoo_V500_Pro_Yellow_Blue.png', N'Switch cơ độc quyền Rapoo, Led RGB, thiết kế chống tràn nước', 4, 31, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (183, N'Chuột Fuhlen G90 Pro', 450000, 0, 50, N'images/products/Chuot_Fuhlen_G90_Pro.png', N'Cảm biến Pixart PWM3325, Switch quang học Magnet-Optical', 4, 36, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (184, N'Chuột Rapoo M20 Plus Wireless', 150000, 0, 120, N'images/products/Chuot_Rapoo_M20_Plus_Wireless.png', N'Kết nối không dây 2.4GHz ổn định, pin lên đến 9 tháng', 4, 31, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (185, N'Tai nghe Bluetooth Baseus Bowie EZ10', 350000, 0, 60, N'images/products/Tai_nghe_Bluetooth_Baseus_Bowie_EZ10.png', N'Bluetooth 5.3, sạc nhanh, độ trễ thấp 0.06s', 4, 39, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (186, N'Tai nghe Gaming Havit H2002D', 650000, 0, 40, N'images/products/Tai_nghe_Gaming_Havit_H2002D.png', N'Driver 53mm, âm thanh giả lập 7.1, đệm tai thoáng khí', 4, 44, 1, CAST(N'2026-07-04T21:18:47.690' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (187, N'Tai nghe Havit TW967', 290000, 0, 80, N'images/products/Tai_nghe_Havit_TW967.png', N'Tai nghe TWS giá rẻ, bass mạnh, thiết kế thể thao', 4, 44, 1, CAST(N'2026-07-04T21:18:47.693' AS DateTime))
INSERT [dbo].[Products] ([product_id], [product_name], [price], [discount_percent], [quantity], [image_url], [description], [category_id], [brand_id], [status_prod], [created_at]) VALUES (188, N'Loa Bluetooth Tronsmart Trip', 450000, 0, 35, N'images/products/Loa_Bluetooth_Tronsmart_Trip.png', N'Công suất 10W, Chống nước IPX7, công nghệ SoundPulse', 4, 43, 1, CAST(N'2026-07-04T21:18:47.693' AS DateTime))
SET IDENTITY_INSERT [dbo].[Products] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Sliders] ON

INSERT [dbo].[Sliders] ([slider_id], [title], [image_url], [status_slider]) VALUES (1, N'sale 04-04', N'images/sliders/sale 04-04.png', 1)
INSERT [dbo].[Sliders] ([slider_id], [title], [image_url], [status_slider]) VALUES (2, N'sale 15-05', N'images/sliders/sale 15-04.png', 1)
INSERT [dbo].[Sliders] ([slider_id], [title], [image_url], [status_slider]) VALUES (3, N'sale 30-04', N'images/sliders/sale 30-04.png', 1)
SET IDENTITY_INSERT [dbo].[Sliders] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET IDENTITY_INSERT [dbo].[Users] ON

INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (1, N'demo_admin', N'$argon2id$v=19$m=19456,t=2,p=1$zjJuAnPWoXaaygae6kQhuQ$Tgj38PqZ+0SHemx2RkI4EtiTteq6Mb2k2n31Ncp1+zQ', N'Demo Administrator', N'demo_admin@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 1, 1, CAST(N'2026-07-04T02:07:40.190' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (2, N'demo_customer', N'$argon2id$v=19$m=19456,t=2,p=1$I+CrbAYIT4B0smWD3PRjAw$hLPnb4DrQcd1eGUPKjIoYapBCow3F1TPG2XqKDuL3yA', N'Demo Customer', N'demo_customer@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-07-04T02:07:40.193' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (3, N'demo_staff_03', N'$argon2id$v=19$m=19456,t=2,p=1$riETe6ob/KhDDVznLvQbpg$ED1kstV8BRwX4DebTu9oTU2WvNePtSAbCZPpbs3zdZs', N'Demo Staff 03', N'demo_staff_03@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 2, 1, CAST(N'2026-07-04T02:07:40.193' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (4, N'demo_customer_04', N'$argon2id$v=19$m=19456,t=2,p=1$gWEuuCNj2nXLwkRfg5bR/w$ca1Pa7ZTEUvlD8vFNRX4jSDlL7qHm3zhcO6nMu49th8', N'Demo Customer 04', N'demo_customer_04@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-07-11T23:56:43.210' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (5, N'demo_customer_05', N'$argon2id$v=19$m=19456,t=2,p=1$FksIynmUQHmqjimYf/jpew$iFtH/yEk5gdHw36WONE08iUY6o7clu9ECPhrQIZEBgo', N'Demo Customer 05', N'demo_customer_05@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-07-12T00:11:36.820' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (6, N'demo_customer_06', N'$argon2id$v=19$m=19456,t=2,p=1$pF8Vm7qzeTXB8kx3S240xw$ad0AobAD/URJgvOMQzwgwLgWW/0yqSnP34yjPNpPGGc', N'Demo Customer 06', N'demo_customer_06@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (7, N'demo_customer_07', N'$argon2id$v=19$m=19456,t=2,p=1$TbJcbRhBJxyfUo7uCnr8ng$x4UxdKnwi9IX3v/FiT6F3t3zk1RD9yRGfv0DN9RqUrk', N'Demo Customer 07', N'demo_customer_07@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (8, N'demo_staff_08', N'$argon2id$v=19$m=19456,t=2,p=1$oS9F8Mxa1Txuk0puE5EuLw$cmqPLh69e86lqBLLTJ3XjpVUF3vM3EdAapY27ZqEol4', N'Demo Staff 08', N'demo_staff_08@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 2, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (9, N'demo_customer_09', N'$argon2id$v=19$m=19456,t=2,p=1$glIuBtqJGCoXjmj11DDM1Q$4+41wawFCxsKlFHb+MH+KgwoJHPZBYadwtNRadpCsyE', N'Demo Customer 09', N'demo_customer_09@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (10, N'demo_customer_10', N'$argon2id$v=19$m=19456,t=2,p=1$/LZUG04nrmn+hxuEXXXz+w$0/C6maOaFHjbmNJbbHCeEAHBzewyUS2vp+5J4FhtP/k', N'Demo Customer 10', N'demo_customer_10@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (11, N'demo_customer_11', N'$argon2id$v=19$m=19456,t=2,p=1$erKFn6PYLgIh91tGv50Oew$J6NHiZ2ArPwyAV5znBXXWTn1lJXhVAX1AlwflrHeb0M', N'Demo Customer 11', N'demo_customer_11@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (12, N'demo_customer_12', N'$argon2id$v=19$m=19456,t=2,p=1$C5fM7LdnK9OkyNcQORM/sw$kz6CGYG0qI+SYfyvjrmtqhBD/D4qXYBQTXSHe08xmyg', N'Demo Customer 12', N'demo_customer_12@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (13, N'demo_customer_13', N'$argon2id$v=19$m=19456,t=2,p=1$fClRveAddVxgvkfUzLA2qw$dCWnlNTvYaVmazQqCec3b+0G3EU40xH0TLP4VdpJy58', N'Demo Customer 13', N'demo_customer_13@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (14, N'demo_staff_14', N'$argon2id$v=19$m=19456,t=2,p=1$4O2KvcGR0DwnhVPgH7Q8bg$klfyohyIXqAxTqY0wwvRJB+FXBQPVrtWprUNqPDcprM', N'Demo Staff 14', N'demo_staff_14@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 2, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
INSERT [dbo].[Users] ([user_id], [username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr], [created_at]) VALUES (15, N'demo_customer_15', N'$argon2id$v=19$m=19456,t=2,p=1$nDQ3C6Pw210FRaa+AXv44A$vRZHSdhMT2CENiRCIgVUAwl2FNL/7Uwd32zLuB3zJTY', N'Demo Customer 15', N'demo_customer_15@example.invalid', NULL, N'Dữ liệu demo - không phải địa chỉ thật', 0, 1, CAST(N'2026-08-11T21:21:56.060' AS DateTime))
SET IDENTITY_INSERT [dbo].[Users] OFF
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET ANSI_PADDING ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Index [UQ_Attributes_Name_Category]    Script Date: 12-Aug-26 5:43:32 PM ******/
ALTER TABLE [dbo].[Attributes] ADD  CONSTRAINT [UQ_Attributes_Name_Category] UNIQUE NONCLUSTERED
(
	[attribute_name] ASC,
	[category_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET ANSI_PADDING ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Index [UQ_Brands_Name_Category]    Script Date: 12-Aug-26 5:43:32 PM ******/
ALTER TABLE [dbo].[Brands] ADD  CONSTRAINT [UQ_Brands_Name_Category] UNIQUE NONCLUSTERED
(
	[brand_name] ASC,
	[category_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Index [UQ__Feedback__7A6B2B8D259B13C0]    Script Date: 12-Aug-26 5:43:32 PM ******/
ALTER TABLE [dbo].[FeedbackReplies] ADD UNIQUE NONCLUSTERED
(
	[feedback_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET ANSI_PADDING ON
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/****** Object:  Index [UQ__Users__F3DBC5723BC1B4CD]    Script Date: 12-Aug-26 5:43:32 PM ******/
ALTER TABLE [dbo].[Users] ADD UNIQUE NONCLUSTERED
(
	[username] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Brands] ADD  DEFAULT ((1)) FOR [status_brand]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback] ADD  DEFAULT ((0)) FOR [is_purchased]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback] ADD  DEFAULT ((0)) FOR [edit_count]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback] ADD  CONSTRAINT [DF_Feedback_Status]  DEFAULT ((1)) FOR [status_fb]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback] ADD  DEFAULT (getdate()) FOR [created_at]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback] ADD  DEFAULT ((0)) FOR [likes]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback] ADD  DEFAULT ((0)) FOR [dislikes]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackReactions] ADD  DEFAULT (getdate()) FOR [created_at]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackReplies] ADD  DEFAULT (getdate()) FOR [created_at]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Products] ADD  DEFAULT ((0)) FOR [price]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Products] ADD  DEFAULT ((0)) FOR [discount_percent]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Products] ADD  DEFAULT ((0)) FOR [quantity]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Products] ADD  DEFAULT ((1)) FOR [status_prod]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Products] ADD  DEFAULT (getdate()) FOR [created_at]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT (getdate()) FOR [created_at]
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Attributes]  WITH CHECK ADD FOREIGN KEY([category_id])
REFERENCES [dbo].[Categories] ([category_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Brands]  WITH CHECK ADD FOREIGN KEY([category_id])
REFERENCES [dbo].[Categories] ([category_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Cart]  WITH CHECK ADD FOREIGN KEY([product_id])
REFERENCES [dbo].[Products] ([product_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Cart]  WITH CHECK ADD FOREIGN KEY([user_id])
REFERENCES [dbo].[Users] ([user_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback]  WITH CHECK ADD FOREIGN KEY([product_id])
REFERENCES [dbo].[Products] ([product_id])
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback]  WITH CHECK ADD FOREIGN KEY([user_id])
REFERENCES [dbo].[Users] ([user_id])
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackMedia]  WITH CHECK ADD FOREIGN KEY([feedback_id])
REFERENCES [dbo].[Feedback] ([feedback_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackReactions]  WITH CHECK ADD FOREIGN KEY([feedback_id])
REFERENCES [dbo].[Feedback] ([feedback_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackReactions]  WITH CHECK ADD FOREIGN KEY([user_id])
REFERENCES [dbo].[Users] ([user_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackReplies]  WITH CHECK ADD FOREIGN KEY([admin_id])
REFERENCES [dbo].[Users] ([user_id])
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackReplies]  WITH CHECK ADD FOREIGN KEY([feedback_id])
REFERENCES [dbo].[Feedback] ([feedback_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[OrderDetails]  WITH CHECK ADD FOREIGN KEY([order_id])
REFERENCES [dbo].[Orders] ([order_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[OrderDetails]  WITH CHECK ADD FOREIGN KEY([product_id])
REFERENCES [dbo].[Products] ([product_id])
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD FOREIGN KEY([user_id])
REFERENCES [dbo].[Users] ([user_id])
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[ProductAttributes]  WITH CHECK ADD FOREIGN KEY([product_id])
REFERENCES [dbo].[Products] ([product_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[ProductImages]  WITH CHECK ADD FOREIGN KEY([product_id])
REFERENCES [dbo].[Products] ([product_id])
ON DELETE CASCADE
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD FOREIGN KEY([category_id])
REFERENCES [dbo].[Categories] ([category_id])
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[Feedback]  WITH CHECK ADD CHECK  (([rating]>=(1) AND [rating]<=(5)))
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
ALTER TABLE [dbo].[FeedbackMedia]  WITH CHECK ADD CHECK  (([media_type]='video' OR [media_type]='image'))
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/* ============================================================================
   R3 AI SCHEMA — fresh database baseline
   K5 canonical events: PRODUCT_VIEW, ADD_TO_CART, PURCHASE.
   Auxiliary telemetry is stored separately and does not change K5 prefix.
   ============================================================================ */
SET ANSI_NULLS ON;
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
SET QUOTED_IDENTIFIER ON;
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE dbo.CustomerBehaviorSession (
    session_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorSession PRIMARY KEY,
    session_key NVARCHAR(80) NOT NULL,
    user_id INT NULL,
    started_at DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorSession_started_at DEFAULT SYSUTCDATETIME(),
    last_activity_at DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorSession_last_activity_at DEFAULT SYSUTCDATETIME(),
    ended_at DATETIME2(3) NULL,
    is_closed BIT NOT NULL CONSTRAINT DF_CustomerBehaviorSession_is_closed DEFAULT (0),
    created_at DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorSession_created_at DEFAULT SYSUTCDATETIME(),
    visitor_key NVARCHAR(36) NULL,
    sessionization_version SMALLINT NOT NULL CONSTRAINT DF_CustomerBehaviorSession_SessionizationVersion DEFAULT (1),
    first_model_event_at DATETIME2(3) NULL,
    last_model_event_at DATETIME2(3) NULL,
    prediction_revision BIGINT NOT NULL CONSTRAINT DF_CustomerBehaviorSession_PredictionRevision DEFAULT (0),
    CONSTRAINT UQ_CustomerBehaviorSession_session_key UNIQUE (session_key),
    CONSTRAINT FK_CustomerBehaviorSession_Users FOREIGN KEY (user_id) REFERENCES dbo.Users(user_id) ON DELETE SET NULL,
    CONSTRAINT CK_CustomerBehaviorSession_time CHECK (ended_at IS NULL OR ended_at >= started_at)
);
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE dbo.CustomerBehaviorEvent (
    event_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorEvent PRIMARY KEY,
    session_id BIGINT NOT NULL,
    event_type VARCHAR(40) NOT NULL,
    product_id INT NULL,
    order_id INT NULL,
    quantity INT NULL,
    cart_value DECIMAL(18,2) NULL,
    event_time DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorEvent_event_time DEFAULT SYSUTCDATETIME(),
    event_data NVARCHAR(MAX) NULL,
    idempotency_key NVARCHAR(100) NULL,
    /* Do not FK telemetry product/order IDs: product deletion is a supported admin operation.
       Canonical K5 event history is tied to its session only. */
    CONSTRAINT FK_CustomerBehaviorEvent_Session FOREIGN KEY (session_id)
        REFERENCES dbo.CustomerBehaviorSession(session_id) ON DELETE CASCADE,
    CONSTRAINT CK_CustomerBehaviorEvent_cart_value CHECK (cart_value IS NULL OR cart_value >= 0),
    CONSTRAINT CK_CustomerBehaviorEvent_quantity CHECK (quantity IS NULL OR quantity >= 0),
    CONSTRAINT CK_CustomerBehaviorEvent_type CHECK (event_type IN ('PRODUCT_VIEW','ADD_TO_CART','REMOVE_FROM_CART','CART_VIEW','CHECKOUT_START','PURCHASE'))
);
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE dbo.CustomerBehaviorPrediction (
    prediction_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorPrediction PRIMARY KEY,
    session_id BIGINT NOT NULL,
    predicted_label VARCHAR(40) NOT NULL,
    score_browsing FLOAT NULL,
    score_cart_no_purchase FLOAT NULL,
    score_purchase FLOAT NULL,
    model_version VARCHAR(100) NOT NULL,
    feature_snapshot NVARCHAR(MAX) NULL,
    predicted_at DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorPrediction_predicted_at DEFAULT SYSUTCDATETIME(),
    source_revision BIGINT NOT NULL CONSTRAINT DF_CustomerBehaviorPrediction_SourceRevision DEFAULT (0),
    CONSTRAINT FK_CustomerBehaviorPrediction_Session FOREIGN KEY (session_id) REFERENCES dbo.CustomerBehaviorSession(session_id) ON DELETE CASCADE,
    CONSTRAINT CK_CustomerBehaviorPrediction_label CHECK (predicted_label IN ('BROWSING','CART_NO_PURCHASE','PURCHASE'))
);
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE dbo.CustomerBehaviorAuxEvent (
    aux_event_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerBehaviorAuxEvent PRIMARY KEY,
    visitor_key NVARCHAR(36) NOT NULL,
    user_id INT NULL,
    related_session_id BIGINT NULL,
    event_time DATETIME2(3) NOT NULL CONSTRAINT DF_CustomerBehaviorAuxEvent_EventTime DEFAULT SYSUTCDATETIME(),
    event_type VARCHAR(40) NOT NULL,
    product_id INT NULL,
    order_id INT NULL,
    quantity INT NULL,
    cart_value DECIMAL(18,2) NULL,
    event_data NVARCHAR(MAX) NULL,
    idempotency_key NVARCHAR(100) NULL,
    CONSTRAINT FK_CustomerBehaviorAuxEvent_Users FOREIGN KEY (user_id) REFERENCES dbo.Users(user_id),
    CONSTRAINT FK_CustomerBehaviorAuxEvent_Session FOREIGN KEY (related_session_id) REFERENCES dbo.CustomerBehaviorSession(session_id) ON DELETE SET NULL,
    CONSTRAINT CK_CustomerBehaviorAuxEvent_Type CHECK (event_type IN ('REMOVE_FROM_CART','CART_VIEW','CHECKOUT_START')),
    CONSTRAINT CK_CustomerBehaviorAuxEvent_quantity CHECK (quantity IS NULL OR quantity >= 0),
    CONSTRAINT CK_CustomerBehaviorAuxEvent_cart_value CHECK (cart_value IS NULL OR cart_value >= 0)
);
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
CREATE TABLE dbo.FeedbackAnalysis (
    feedback_id INT NOT NULL CONSTRAINT PK_FeedbackAnalysis PRIMARY KEY,
    predicted_label VARCHAR(10) NOT NULL,
    decision_margin FLOAT NULL,
    final_label VARCHAR(10) NULL,
    model_version VARCHAR(50) NOT NULL,
    inference_source VARCHAR(20) NOT NULL CONSTRAINT DF_FeedbackAnalysis_InferenceSource DEFAULT ('IN_JVM'),
    analyzed_at DATETIME2 NOT NULL CONSTRAINT DF_FeedbackAnalysis_AnalyzedAt DEFAULT SYSDATETIME(),
    needs_attention BIT NOT NULL CONSTRAINT DF_FeedbackAnalysis_NeedsAttention DEFAULT (0),
    CONSTRAINT FK_FeedbackAnalysis_Feedback FOREIGN KEY (feedback_id) REFERENCES dbo.Feedback(feedback_id) ON DELETE CASCADE,
    CONSTRAINT CK_FeedbackAnalysis_PredictedLabel CHECK (predicted_label IN ('POSITIVE','NEUTRAL','NEGATIVE')),
    CONSTRAINT CK_FeedbackAnalysis_FinalLabel CHECK (final_label IS NULL OR final_label IN ('POSITIVE','NEUTRAL','NEGATIVE')),
    CONSTRAINT CK_FeedbackAnalysis_InferenceSource CHECK (inference_source IN ('PYTHON_API','IN_JVM'))
);
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/* Runtime indexes: avoid any fake behavior rows in the initial DB. */
CREATE INDEX IX_CustomerBehaviorSession_user_activity ON dbo.CustomerBehaviorSession(user_id, last_activity_at);
CREATE INDEX IX_CustomerBehaviorSession_VisitorKey_StartedAt ON dbo.CustomerBehaviorSession(visitor_key, started_at, session_id) INCLUDE (user_id);
CREATE INDEX IX_CustomerBehaviorSession_Visitor_LastModelEvent ON dbo.CustomerBehaviorSession(visitor_key, sessionization_version, last_model_event_at DESC, session_id DESC) INCLUDE (is_closed, first_model_event_at, user_id);
CREATE UNIQUE INDEX UX_CustomerBehaviorSession_OneOpenK5PerVisitor ON dbo.CustomerBehaviorSession(visitor_key) WHERE sessionization_version = 2 AND is_closed = 0 AND visitor_key IS NOT NULL;
CREATE INDEX IX_CustomerBehaviorEvent_SessionTime ON dbo.CustomerBehaviorEvent(session_id, event_time, event_id) INCLUDE (event_type, product_id, order_id);
CREATE INDEX IX_CustomerBehaviorEvent_type_time ON dbo.CustomerBehaviorEvent(event_type, event_time);
CREATE UNIQUE INDEX UX_CustomerBehaviorEvent_IdempotencyKey ON dbo.CustomerBehaviorEvent(idempotency_key) WHERE idempotency_key IS NOT NULL;
CREATE INDEX IX_CustomerBehaviorPrediction_session_time ON dbo.CustomerBehaviorPrediction(session_id, predicted_at DESC, prediction_id DESC);
CREATE INDEX IX_CustomerBehaviorPrediction_SessionRevision ON dbo.CustomerBehaviorPrediction(session_id, source_revision DESC, predicted_at DESC, prediction_id DESC) INCLUDE (predicted_label, model_version);
CREATE UNIQUE INDEX UX_CustomerBehaviorAuxEvent_IdempotencyKey ON dbo.CustomerBehaviorAuxEvent(idempotency_key) WHERE idempotency_key IS NOT NULL;
CREATE INDEX IX_CustomerBehaviorAuxEvent_RelatedSessionTime ON dbo.CustomerBehaviorAuxEvent(related_session_id, event_time, aux_event_id) INCLUDE (event_type, product_id, order_id);
CREATE INDEX IX_FeedbackAnalysis_LabelAttention ON dbo.FeedbackAnalysis(predicted_label, needs_attention);
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
PRINT N'R3 AI schema section completed; final assertions are still pending.';
GO
IF DB_NAME() <> N'Technomous_DB_R3_FINAL'
   OR OBJECT_ID(N'tempdb..#R3PasswordFreshInstallGuard') IS NULL
   OR @@TRANCOUNT <> 1
   OR XACT_STATE() <> 1
   OR NOT EXISTS (SELECT 1 FROM #R3PasswordFreshInstallGuard WHERE run_token = CONVERT(NVARCHAR(36), SESSION_CONTEXT(N'R3PasswordFreshInstallToken')) AND target_database = N'Technomous_DB_R3_FINAL')
    THROW 52020, 'Safety stop: a previous batch failed or the approved fresh-install session is missing.', 1;
GO
/* Final assertions. PASS is printed only after every required check succeeds. */
IF dbo.fu_KhongDau(N'Đặng Thị Ánh') <> N'Dang Thi Anh'
    THROW 52018, 'fu_KhongDau semantic verification failed.', 1;
IF OBJECT_ID(N'dbo.fu_KhongDau', N'FN') IS NULL
   OR OBJECT_ID(N'dbo.PasswordResetTokens', N'U') IS NULL
   OR OBJECT_ID(N'dbo.CustomerBehaviorSession', N'U') IS NULL
   OR OBJECT_ID(N'dbo.CustomerBehaviorEvent', N'U') IS NULL
   OR OBJECT_ID(N'dbo.CustomerBehaviorPrediction', N'U') IS NULL
   OR OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent', N'U') IS NULL
   OR OBJECT_ID(N'dbo.FeedbackAnalysis', N'U') IS NULL
   OR COL_LENGTH(N'dbo.CustomerBehaviorSession', N'visitor_key') IS NULL
   OR COL_LENGTH(N'dbo.CustomerBehaviorEvent', N'idempotency_key') IS NULL
   OR COL_LENGTH(N'dbo.CustomerBehaviorPrediction', N'source_revision') IS NULL
   OR COL_LENGTH(N'dbo.FeedbackAnalysis', N'inference_source') IS NULL
BEGIN
    THROW 52002, 'R3 database schema verification failed. The transaction will be rolled back.', 1;
END;

IF (SELECT COUNT_BIG(*) FROM dbo.Users) <> 15
    THROW 52003, 'Demo account seed verification failed: expected 15 demo users.', 1;

DECLARE @hashPrefix VARCHAR(64) = '$argon2id$v=19$m=19456,t=2,p=1$';
IF EXISTS (SELECT 1 FROM dbo.Users WHERE [password] NOT LIKE @hashPrefix + '%')
    THROW 52004, 'Demo account seed verification failed: a user is not encoded with the current Argon2id policy.', 1;
IF EXISTS (SELECT 1 FROM dbo.Users WHERE LEN([password]) <> 97)
    THROW 52005, 'Demo account seed verification failed: an Argon2id PHC value has an unexpected length.', 1;
IF EXISTS
(
    SELECT 1 FROM dbo.Users
    WHERE CHARINDEX('$', [password], LEN(@hashPrefix) + 1) - LEN(@hashPrefix) - 1 <> 22
       OR LEN([password]) - CHARINDEX('$', [password], LEN(@hashPrefix) + 1) <> 43
)
    THROW 52006, 'Demo account seed verification failed: an Argon2id salt/hash field has an invalid shape.', 1;
IF (SELECT COUNT(DISTINCT SUBSTRING([password], LEN(@hashPrefix) + 1, 22)) FROM dbo.Users) <> 15
    THROW 52007, 'Demo account seed verification failed: the 15 demo users must have independent salts.', 1;
IF COL_LENGTH(N'dbo.Users', N'password') <> 255
    THROW 52008, 'Password schema verification failed: Users.password must be VARCHAR(255).', 1;
IF COL_LENGTH(N'dbo.PasswordResetTokens', N'token_hash') <> 32
    THROW 52009, 'Password reset schema verification failed: token_hash must be VARBINARY(32).', 1;

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE user_id = 1 AND username = 'demo_admin' AND role_id = 1 AND status_usr = 1)
    THROW 52010, 'Demo administrator account is missing or inactive.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE user_id = 2 AND username = 'demo_customer' AND role_id = 0 AND status_usr = 1)
    THROW 52011, 'Demo customer account is missing or inactive.', 1;

/* Demo role contract: one Admin (1), three Managers (2), eleven Customers (0). */
IF (SELECT COUNT_BIG(*) FROM dbo.Users WHERE role_id = 1) <> 1
   OR NOT EXISTS (SELECT 1 FROM dbo.Users WHERE user_id = 1 AND username = 'demo_admin' AND role_id = 1)
   OR (SELECT COUNT_BIG(*) FROM dbo.Users WHERE role_id = 2) <> 3
   OR EXISTS (SELECT 1 FROM dbo.Users WHERE username IN ('demo_staff_03','demo_staff_08','demo_staff_14') AND role_id <> 2)
   OR (SELECT COUNT_BIG(*) FROM dbo.Users WHERE role_id = 0) <> 11
    THROW 52024, 'Demo account role assignment verification failed.', 1;

IF (SELECT COUNT_BIG(*) FROM dbo.Products) <> 188
   OR (SELECT COUNT_BIG(*) FROM dbo.Feedback) <> 196
   OR (SELECT COUNT_BIG(*) FROM dbo.ProductImages) <> 672
   OR (SELECT COUNT_BIG(*) FROM dbo.Attributes) <> 31
   OR (SELECT COUNT_BIG(*) FROM dbo.Brands) <> 84
   OR (SELECT COUNT_BIG(*) FROM dbo.Categories) <> 5
   OR (SELECT COUNT_BIG(*) FROM dbo.Cart) <> 7
   OR (SELECT COUNT_BIG(*) FROM dbo.Orders) <> 3
   OR (SELECT COUNT_BIG(*) FROM dbo.OrderDetails) <> 5
    THROW 52012, 'R3 seed count verification failed. The transaction will be rolled back.', 1;

IF (SELECT COUNT_BIG(*) FROM dbo.CustomerBehaviorSession) <> 0
   OR (SELECT COUNT_BIG(*) FROM dbo.CustomerBehaviorEvent) <> 0
   OR (SELECT COUNT_BIG(*) FROM dbo.CustomerBehaviorPrediction) <> 0
   OR (SELECT COUNT_BIG(*) FROM dbo.CustomerBehaviorAuxEvent) <> 0
   OR (SELECT COUNT_BIG(*) FROM dbo.FeedbackAnalysis) <> 0
   OR (SELECT COUNT_BIG(*) FROM dbo.PasswordResetTokens) <> 0
    THROW 52013, 'Fresh-install AI/password-reset tables must start empty.', 1;

DECLARE @expectedIndexCount INT = 15;
DECLARE @actualIndexCount INT;
SELECT @actualIndexCount = COUNT(*)
FROM sys.indexes
WHERE object_id IN (
    OBJECT_ID(N'dbo.PasswordResetTokens'),
    OBJECT_ID(N'dbo.CustomerBehaviorSession'),
    OBJECT_ID(N'dbo.CustomerBehaviorEvent'),
    OBJECT_ID(N'dbo.CustomerBehaviorPrediction'),
    OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent'),
    OBJECT_ID(N'dbo.FeedbackAnalysis')
)
AND name IN (
    N'UX_PasswordResetTokens_TokenHash',
    N'IX_PasswordResetTokens_User_CreatedAt',
    N'UX_PasswordResetTokens_OneActivePerUser',
    N'IX_CustomerBehaviorSession_user_activity',
    N'IX_CustomerBehaviorSession_VisitorKey_StartedAt',
    N'IX_CustomerBehaviorSession_Visitor_LastModelEvent',
    N'UX_CustomerBehaviorSession_OneOpenK5PerVisitor',
    N'IX_CustomerBehaviorEvent_SessionTime',
    N'IX_CustomerBehaviorEvent_type_time',
    N'UX_CustomerBehaviorEvent_IdempotencyKey',
    N'IX_CustomerBehaviorPrediction_session_time',
    N'IX_CustomerBehaviorPrediction_SessionRevision',
    N'UX_CustomerBehaviorAuxEvent_IdempotencyKey',
    N'IX_CustomerBehaviorAuxEvent_RelatedSessionTime',
    N'IX_FeedbackAnalysis_LabelAttention'
);
IF @actualIndexCount <> @expectedIndexCount
    THROW 52014, 'R3/password indexes are incomplete. The transaction will be rolled back.', 1;

IF (SELECT COUNT_BIG(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo') AND name IN (
    N'Attributes',N'Brands',N'Cart',N'Categories',N'Feedback',N'FeedbackMedia',
    N'FeedbackReactions',N'FeedbackReplies',N'OrderDetails',N'Orders',N'ProductAttributes',
    N'ProductImages',N'Products',N'Sliders',N'Users',N'PasswordResetTokens',
    N'CustomerBehaviorSession',N'CustomerBehaviorEvent',N'CustomerBehaviorPrediction',
    N'CustomerBehaviorAuxEvent',N'FeedbackAnalysis'
)) <> 21
    THROW 52015, 'One or more required R3 tables are missing. The transaction will be rolled back.', 1;


/* Referential actions: K5-compatible session/event behavior, avoiding SQL Server multiple cascade paths. */
DECLARE @requiredDeleteActions TABLE (constraint_name SYSNAME NOT NULL, action_desc NVARCHAR(60) NOT NULL);
INSERT INTO @requiredDeleteActions(constraint_name, action_desc) VALUES
    (N'FK_CustomerBehaviorSession_Users', N'SET_NULL'),
    (N'FK_CustomerBehaviorEvent_Session', N'CASCADE'),
    (N'FK_CustomerBehaviorPrediction_Session', N'CASCADE'),
    (N'FK_CustomerBehaviorAuxEvent_Users', N'NO_ACTION'),
    (N'FK_CustomerBehaviorAuxEvent_Session', N'SET_NULL'),
    (N'FK_FeedbackAnalysis_Feedback', N'CASCADE'),
    (N'FK_PasswordResetTokens_Users', N'CASCADE');
IF EXISTS (
    SELECT 1
    FROM @requiredDeleteActions r
    LEFT JOIN sys.foreign_keys fk
        ON fk.name COLLATE DATABASE_DEFAULT = r.constraint_name COLLATE DATABASE_DEFAULT
    WHERE fk.object_id IS NULL
       OR fk.delete_referential_action_desc COLLATE DATABASE_DEFAULT
          <> r.action_desc COLLATE DATABASE_DEFAULT
)
    THROW 52019, 'R3 foreign-key delete-action contract verification failed.', 1;
IF EXISTS (
    SELECT 1 FROM sys.foreign_keys
    WHERE parent_object_id = OBJECT_ID(N'dbo.CustomerBehaviorEvent')
      AND referenced_object_id IN (OBJECT_ID(N'dbo.Products'), OBJECT_ID(N'dbo.Orders'))
)
    THROW 52023, 'Behavior event telemetry must not block product/order maintenance.', 1;

IF DB_NAME() <> N'Technomous_DB_R3_FINAL' OR @@TRANCOUNT <> 1 OR XACT_STATE() <> 1
    THROW 52016, 'Final verification is not running in the guarded QA transaction.', 1;
GO
IF @@TRANCOUNT <> 1 OR XACT_STATE() <> 1
BEGIN
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    ;THROW 52025, 'R3_FINAL_COMMIT_GUARD_ACTIVE: Fresh install transaction is not committable. A previous SQL batch failed; review Messages. Do not rerun until the cause is resolved.', 1;
END;
COMMIT TRANSACTION;
PRINT N'PASSWORD SECURITY: 15/15 Argon2id PHC hashes, 15 independent salts, demo Admin/Customer, VARCHAR(255), and reset-token schema verified.';
PRINT N'R3 FINAL FRESH INSTALL PASS: base seed counts, R3 AI schema, password reset schema, and 15 required indexes verified.';
DROP TABLE #R3PasswordFreshInstallGuard;
EXEC sys.sp_set_session_context @key = N'R3PasswordFreshInstallToken', @value = NULL;
GO
