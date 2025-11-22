/*
Deployment script for EventDB
This script adds EventType column to Events table safely.
*/

GO
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

:setvar DatabaseName "EventDB"
:setvar DefaultFilePrefix "EventDB"
:setvar DefaultDataPath "C:\Users\penbeaa\AppData\Local\Microsoft\Microsoft SQL Server Local DB\Instances\MSSQLLocalDB\"
:setvar DefaultLogPath "C:\Users\penbeaa\AppData\Local\Microsoft\Microsoft SQL Server Local DB\Instances\MSSQLLocalDB\"
GO

:on error exit
GO

:setvar __IsSqlCmdEnabled "True"
GO
IF N'$(__IsSqlCmdEnabled)' NOT LIKE N'True'
BEGIN
    PRINT N'SQLCMD mode must be enabled to successfully execute this script.';
    SET NOEXEC ON;
END
GO

USE [$(DatabaseName)];
GO

IF (SELECT OBJECT_ID('tempdb..#tmpErrors')) IS NOT NULL DROP TABLE #tmpErrors
GO
CREATE TABLE #tmpErrors (Error int)
GO

SET XACT_ABORT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED
GO

BEGIN TRANSACTION
GO

PRINT N'Altering Table [dbo].[Events] to add EventType...';
GO

BEGIN TRY
    -- Add EventType safely with DEFAULT for existing rows
    ALTER TABLE [dbo].[Events]
        ADD [EventType] VARCHAR(50) NOT NULL
            CONSTRAINT DF_Events_EventType DEFAULT 'Workshop';

    PRINT N'Column [EventType] added successfully.';
    COMMIT TRANSACTION
END TRY
BEGIN CATCH
    PRINT N'Error encountered: ' + ERROR_MESSAGE();
    ROLLBACK TRANSACTION
    INSERT INTO #tmpErrors (Error) VALUES (1);
END CATCH
GO

IF EXISTS (SELECT * FROM #tmpErrors)
    PRINT N'The transacted portion of the database update failed.';
ELSE
    PRINT N'The transacted portion of the database update succeeded.';
GO

IF (SELECT OBJECT_ID('tempdb..#tmpErrors')) IS NOT NULL DROP TABLE #tmpErrors
GO

PRINT N'Update complete.';
GO
