-- Source view: [trans].[Dim_StockMoveTime]
-- Extracted from trans-Views.sql (BisonProcessDWH_PFS)
-- Dialect: T-SQL (SQL Server)

CREATE VIEW [trans].[Dim_StockMoveTime]  AS select distinct convert(time, p.PRDACCMOVDATETIME) as TimMov_TimeMove from BPA.MATPRDACC p
